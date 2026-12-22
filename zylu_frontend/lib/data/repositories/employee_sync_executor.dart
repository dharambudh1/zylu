import '../../core/network/api_error.dart';
import '../../core/network/network_mode.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../datasources/local_employee_dao.dart';
import '../datasources/remote_employee_datasource.dart';
import 'employee_merge_service.dart';
import 'employee_sync_scheduler.dart';
import 'employee_sync_state_helper.dart';

/// Executes a single queued employee mutation against the Laravel API with
/// smart error classification (401 pause, 409 merge, 422 stop, 429/5xx backoff).
class EmployeeSyncExecutor {
  const EmployeeSyncExecutor({
    required this.dao,
    required this.remote,
    required this.helper,
    required this.scheduler,
    required this.mergeService,
    required this.onSessionExpired,
    required this.onEmit,
  });

  final LocalEmployeeDao dao;
  final RemoteEmployeeDataSource remote;
  final EmployeeSyncStateHelper helper;
  final EmployeeSyncScheduler scheduler;
  final EmployeeMergeService mergeService;
  final void Function() onSessionExpired;
  final void Function() onEmit;

  Future<Employee?> runSync({
    required String id,
    required bool force,
    required NetworkMode networkMode,
    required Future<bool> Function() checkRealConnectivity,
    required Future<Employee?> Function(String id) retryCall,
  }) async {
    final existing = await dao.getById(id);
    if (existing == null ||
        existing.pendingOperation == PendingOperation.none) {
      return existing;
    }
    if (!force &&
        existing.nextRetryAt != null &&
        DateTime.now().toUtc().isBefore(existing.nextRetryAt!)) {
      return existing;
    }
    if (!scheduler.acquire(id)) return existing;
    scheduler.cancel(id);
    final syncing = existing.copyWith(syncStatus: SyncStatus.syncing);
    await dao.upsert(syncing);
    onEmit();
    try {
      final online = await helper.canTransmit(
        mode: networkMode,
        checkReal: checkRealConnectivity,
      );
      if (!online) {
        throw ApiException(
          kind: ApiErrorKind.retryable,
          message: networkMode == NetworkMode.flaky
              ? 'Simulated flaky network failure'
              : 'Device is offline',
        );
      }
      final result = await dispatchOperation(syncing);
      if (await hasNewerMutation(existing)) return await dao.getById(id);
      if (syncing.pendingOperation == PendingOperation.forceDelete) {
        await dao.deleteHard(id);
        onEmit();
        return null;
      }
      final synced = helper.toSynced(result!);
      await dao.upsert(synced);
      onEmit();
      return synced;
    } on ApiException catch (error) {
      if (await hasNewerMutation(existing)) return dao.getById(id);
      return handleApiError(
        existing: existing,
        error: error,
        retryCall: retryCall,
      );
    } finally {
      scheduler.release(id);
    }
  }

  Future<bool> hasNewerMutation(Employee snapshot) async {
    final latest = await dao.getById(snapshot.id);
    if (latest == null) return true;
    return latest.updatedAt != snapshot.updatedAt ||
        latest.pendingOperation != snapshot.pendingOperation ||
        latest.isDeleted != snapshot.isDeleted;
  }

  Future<Employee?> dispatchOperation(Employee syncing) async =>
      switch (syncing.pendingOperation) {
        PendingOperation.create => remote.create(syncing),
        PendingOperation.update => remote.update(syncing),
        PendingOperation.softDelete => remote.softDelete(syncing.id),
        PendingOperation.restore => remote.restore(syncing.id),
        PendingOperation.forceDelete => () async {
          await remote.forceDelete(syncing.id);
          return null;
        }(),
        PendingOperation.none => syncing,
      };

  Future<Employee?> handleApiError({
    required Employee existing,
    required ApiException error,
    required Future<Employee?> Function(String id) retryCall,
  }) async {
    if (error.kind == ApiErrorKind.unauthorized) {
      onSessionExpired();
      await dao.upsert(
        existing.copyWith(
          syncStatus: SyncStatus.pending,
          lastError: error.message,
        ),
      );
      onEmit();
      return dao.getById(existing.id);
    }
    if (error.kind == ApiErrorKind.conflict) {
      final serverRecord = await remote.fetchById(existing.id);
      await mergeService.mergeRemote(
        remoteItems: <Employee>[serverRecord],
        dao: dao,
      );
      onEmit();
      return dao.getById(existing.id);
    }
    if (error.kind == ApiErrorKind.validation) {
      final needsAttention = existing.copyWith(
        syncStatus: SyncStatus.needsAttention,
        clearNextRetryAt: true,
        lastError: error.message,
        validationErrors: error.fieldErrors,
      );
      await dao.upsert(needsAttention);
      onEmit();
      return needsAttention;
    }
    if (error.isRetryable) {
      return helper.recordRetryableFailure(
        dao: dao,
        scheduler: scheduler,
        existing: existing,
        message: error.message,
        emit: onEmit,
        retryCall: retryCall,
        retryAfter: error.retryAfter,
      );
    }
    final nonRetryable = existing.copyWith(
      syncStatus: SyncStatus.failed,
      clearNextRetryAt: true,
      lastError: error.message,
    );
    await dao.upsert(nonRetryable);
    onEmit();
    return nonRetryable;
  }
}
