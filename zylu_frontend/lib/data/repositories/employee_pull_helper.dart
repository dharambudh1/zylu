import '../../domain/entities/employee_filter.dart';
import '../datasources/local_employee_dao.dart';
import '../datasources/local_session_store.dart';
import '../datasources/remote_employee_datasource.dart';
import 'employee_merge_service.dart';

/// Executes paginated delta pulls from Laravel and merges via LWW resolver.
class EmployeePullHelper {
  const EmployeePullHelper({
    required this.dao,
    required this.remote,
    required this.sessionStore,
    required this.mergeService,
  });

  final LocalEmployeeDao dao;
  final RemoteEmployeeDataSource remote;
  final LocalSessionStore sessionStore;
  final EmployeeMergeService mergeService;

  Future<int> pullAndMerge() async {
    final localStats = await dao.getStats();
    final isLocalEmpty = localStats.total == 0 && localStats.trashed == 0;
    // Never let a stale delta cursor hide records when local storage is empty
    // (e.g. fresh install, logout/login, or ephemeral server DB reset).
    final since = isLocalEmpty ? null : sessionStore.readLastPulledAt();
    var changed = await _pullPages(since);
    if (changed == 0 && since != null && isLocalEmpty) {
      changed = await _pullPages(null);
    }
    await sessionStore.saveLastPulledAt(
      DateTime.now().toUtc().toIso8601String(),
    );
    return changed;
  }

  Future<int> _pullPages(String? updatedSince) async {
    var page = 1;
    var changed = 0;
    var hasMore = true;
    while (hasMore) {
      final res = await remote.listEmployees(
        EmployeeFilter(
          trashed: TrashedMode.withTrashed,
          page: page,
          perPage: 100,
        ),
        updatedSince: updatedSince,
      );
      changed += await mergeService.mergeRemote(
        remoteItems: res.items,
        dao: dao,
      );
      hasMore = res.hasMore;
      page++;
    }
    return changed;
  }
}
