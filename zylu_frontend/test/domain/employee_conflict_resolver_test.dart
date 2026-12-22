import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/domain/services/employee_conflict_resolver.dart';

import '../helpers/test_fixtures.dart';

void main() {
  const resolver = EmployeeConflictResolver();
  final t1 = DateTime.utc(2026, 12, 22, 10);
  final t2 = DateTime.utc(2026, 12, 22, 10, 5);

  test('resolves LWW when synced and when both sides have edits', () {
    final syncedLocal = buildTestEmployee(updatedAt: t1);
    final newerRemote = buildTestEmployee(updatedAt: t2);
    expect(
      resolver.resolve(local: syncedLocal, remote: newerRemote),
      MergeDecision.acceptRemote,
    );
    expect(
      resolver.resolve(local: newerRemote, remote: syncedLocal),
      MergeDecision.keepLocal,
    );

    final dirtyNewer = buildTestEmployee(
      updatedAt: t2,
      syncStatus: SyncStatus.pending,
    );
    final dirtyOlder = buildTestEmployee(
      updatedAt: t1,
      syncStatus: SyncStatus.pending,
    );
    expect(
      resolver.resolve(
        local: dirtyNewer,
        remote: newerRemote.copyWith(updatedAt: t1, clientUpdatedAt: t1),
      ),
      MergeDecision.keepLocal,
    );
    expect(
      resolver.resolve(local: dirtyOlder, remote: newerRemote),
      MergeDecision.acceptRemote,
    );

    final tiedLive = buildTestEmployee(
      updatedAt: t1,
      syncStatus: SyncStatus.pending,
    );
    final tiedTombstone = buildTestEmployee(updatedAt: t1, deletedAt: t1);
    expect(
      resolver.resolve(local: tiedLive, remote: tiedTombstone),
      MergeDecision.acceptRemote,
    );
    expect(
      resolver.resolve(local: tiedLive, remote: syncedLocal),
      MergeDecision.keepLocal,
    );
  });
}
