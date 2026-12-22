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
    final since = sessionStore.readLastPulledAt();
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
        updatedSince: since,
      );
      changed += await mergeService.mergeRemote(
        remoteItems: res.items,
        dao: dao,
      );
      hasMore = res.hasMore;
      page++;
    }
    await sessionStore.saveLastPulledAt(
      DateTime.now().toUtc().toIso8601String(),
    );
    return changed;
  }
}
