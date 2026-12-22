import '../entities/employee.dart';

enum MergeDecision { keepLocal, acceptRemote }

/// Pure-Dart Last-Write-Wins (LWW) + tombstone tie-break conflict resolver.
class EmployeeConflictResolver {
  const EmployeeConflictResolver();

  MergeDecision resolve({required Employee local, required Employee remote}) {
    final localTime = (local.clientUpdatedAt ?? local.updatedAt).toUtc();
    final remoteTime = (remote.clientUpdatedAt ?? remote.updatedAt).toUtc();

    if (!local.needsSync) {
      return remoteTime.isAfter(localTime)
          ? MergeDecision.acceptRemote
          : MergeDecision.keepLocal;
    }

    if (remoteTime.isAfter(localTime)) {
      return MergeDecision.acceptRemote;
    }
    if (localTime.isAfter(remoteTime)) {
      return MergeDecision.keepLocal;
    }

    // Exact timestamp tie: delete tombstone wins to avoid ghost resurrection.
    if (remote.isDeleted && !local.isDeleted) {
      return MergeDecision.acceptRemote;
    }
    return MergeDecision.keepLocal;
  }
}
