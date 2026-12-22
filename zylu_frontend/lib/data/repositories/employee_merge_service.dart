import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/services/employee_conflict_resolver.dart';
import '../datasources/local_employee_dao.dart';

/// Merges remote snapshots into local SQLite using LWW + tombstone resolution.
class EmployeeMergeService {
  const EmployeeMergeService({
    this.resolver = const EmployeeConflictResolver(),
  });

  final EmployeeConflictResolver resolver;

  Future<int> mergeRemote({
    required List<Employee> remoteItems,
    required LocalEmployeeDao dao,
  }) async {
    final toUpsert = <Employee>[];
    for (final remote in remoteItems) {
      final local = await dao.getById(remote.id);
      if (local == null ||
          resolver.resolve(local: local, remote: remote) ==
              MergeDecision.acceptRemote) {
        toUpsert.add(_markSynced(remote));
      }
    }
    if (toUpsert.isNotEmpty) {
      await dao.upsertAll(toUpsert);
    }
    return toUpsert.length;
  }

  Employee _markSynced(Employee remote) => remote.copyWith(
    syncStatus: SyncStatus.synced,
    pendingOperation: PendingOperation.none,
    retryCount: 0,
    clearNextRetryAt: true,
    clearLastError: true,
    validationErrors: const <String, String>{},
  );
}
