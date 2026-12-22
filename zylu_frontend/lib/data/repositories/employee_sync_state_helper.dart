import 'dart:math';

import '../../core/network/network_mode.dart';
import '../../core/network/retry_policy.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../datasources/local_employee_dao.dart';
import 'employee_sync_scheduler.dart';

/// Helper encapsulating connectivity simulation and retry state transitions.
class EmployeeSyncStateHelper {
  EmployeeSyncStateHelper({required this.retryPolicy, Random? random})
    : _random = random ?? Random();

  final RetryPolicy retryPolicy;
  final Random _random;

  Future<bool> canTransmit({
    required NetworkMode mode,
    required Future<bool> Function() checkReal,
  }) async {
    switch (mode) {
      case NetworkMode.online:
      case NetworkMode.auto:
        // Do not silently block API calls when connectivity_plus reports `none`
        // (common on emulators, iOS Simulator, VPNs, or Wi-Fi transitions).
        // If truly offline, Dio fails fast and the retry queue handles it.
        return true;
      case NetworkMode.offline:
        return false;
      case NetworkMode.flaky:
        return _random.nextBool();
    }
  }

  Employee toPending(Employee employee, PendingOperation operation) {
    final now = DateTime.now().toUtc();
    return employee.copyWith(
      clientUpdatedAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.pending,
      pendingOperation: operation,
      retryCount: 0,
      clearNextRetryAt: true,
      clearLastError: true,
      validationErrors: const <String, String>{},
    );
  }

  Employee toSynced(Employee remote) => remote.copyWith(
    syncStatus: SyncStatus.synced,
    pendingOperation: PendingOperation.none,
    retryCount: 0,
    clearNextRetryAt: true,
    clearLastError: true,
    validationErrors: const <String, String>{},
  );

  Future<Employee> recordRetryableFailure({
    required LocalEmployeeDao dao,
    required EmployeeSyncScheduler scheduler,
    required Employee existing,
    required String message,
    required void Function() emit,
    required Future<Employee?> Function(String id) retryCall,
    Duration? retryAfter,
  }) async {
    final nextAttempts = existing.retryCount + 1;
    final canSchedule = retryPolicy.shouldRetry(nextAttempts);
    final delay = retryPolicy.delayForAttempt(
      existing.retryCount,
      retryAfter: retryAfter,
    );
    final nextRetryAt = canSchedule ? DateTime.now().toUtc().add(delay) : null;

    final failed = existing.copyWith(
      syncStatus: SyncStatus.failed,
      retryCount: nextAttempts,
      nextRetryAt: nextRetryAt,
      clearNextRetryAt: !canSchedule,
      lastError: message,
    );
    await dao.upsert(failed);
    emit();

    if (canSchedule) {
      scheduler.schedule(
        employeeId: existing.id,
        delay: delay,
        onRetry: () {
          retryCall(existing.id);
        },
      );
    }
    return failed;
  }
}
