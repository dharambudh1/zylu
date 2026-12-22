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
    var changed = 0;
    for (final remote in remoteItems) {
      final local = await dao.getById(remote.id);
      if (local == null) {
        await dao.upsert(_markSynced(remote));
        changed++;
        continue;
      }

      if (resolver.resolve(local: local, remote: remote) ==
          MergeDecision.acceptRemote) {
        await dao.upsert(_markSynced(remote));
        changed++;
      }
    }
    return changed;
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
