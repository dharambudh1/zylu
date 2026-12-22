import 'dart:async';

import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/entities/employee_filter.dart';
import '../../domain/entities/employee_stats.dart';
import '../../domain/repositories/employee_repository.dart';
import '../../domain/usecases/employee_usecases.dart';
import 'auth_controller.dart';
import 'sync_controller.dart';

/// Drives the employee directory with debounced search, filters, sorting,
/// pagination, trash toggle, KPI stats, and reactive offline-first updates.
class DirectoryController extends GetxController {
  DirectoryController({
    required EmployeeRepository repository,
    required this._listEmployees,
    required this._getStats,
    required this._softDelete,
    required this._restore,
    required this._forceDelete,
  }) : _repo = repository;

  final EmployeeRepository _repo;
  final ListEmployeesUseCase _listEmployees;
  final GetEmployeeStatsUseCase _getStats;
  final SoftDeleteEmployeeUseCase _softDelete;
  final RestoreEmployeeUseCase _restore;
  final ForceDeleteEmployeeUseCase _forceDelete;

  final RxList<Employee> employees = <Employee>[].obs;
  final Rx<EmployeeStats> stats = EmployeeStats.empty.obs;
  final Rx<EmployeeFilter> filter = const EmployeeFilter().obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasMore = false.obs;
  final RxInt totalMatching = 0.obs;

  Worker? _debounceWorker;
  StreamSubscription<int>? _repoSub;

  @override
  void onInit() {
    super.onInit();
    _debounceWorker = debounce<String>(
      searchQuery,
      (q) => applyFilter(filter.value.copyWith(search: q, page: 1)),
      time: const Duration(milliseconds: AppConstants.debounceMs),
    );
    _repoSub = _repo.watchChanges().listen((_) => unawaited(reload()));
    unawaited(initialLoad());
  }

  Future<void> initialLoad() async {
    await reload();
    final hasUser =
        !Get.isRegistered<AuthController>() ||
        Get.find<AuthController>().currentUser.value != null;
    if (!hasUser) return;
    if (Get.isRegistered<SyncController>()) {
      await Get.find<SyncController>().syncNow();
      await reload();
      return;
    }
    try {
      await _repo.pullAndMerge();
      await reload();
    } catch (_) {
      // Offline startup stays cleanly on local SQLite cache.
    }
  }

  Future<void> reload({bool resetPage = false}) async {
    final current = resetPage ? filter.value.copyWith(page: 1) : filter.value;
    if (resetPage) filter.value = current;
    isLoading.value = true;
    try {
      final result = await _listEmployees(
        current.copyWith(page: 1, perPage: current.page * current.perPage),
      );
      employees.assignAll(result.items);
      totalMatching.value = result.total;
      final fullPages = (result.total + current.perPage - 1) ~/ current.perPage;
      hasMore.value = current.page < (fullPages == 0 ? 1 : fullPages);
      stats.value = await _getStats();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> applyFilter(EmployeeFilter next) async {
    filter.value = next.copyWith(page: 1);
    await reload();
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoading.value) return;
    filter.value = filter.value.copyWith(page: filter.value.page + 1);
    await reload();
  }

  void setQuickTab(String tab) {
    final base = filter.value.copyWith(
      clearHighlighted: true,
      clearStatus: true,
      clearTier: true,
      trashed: TrashedMode.none,
      page: 1,
    );
    final updated = switch (tab) {
      '5plus' => base.copyWith(highlighted: true),
      'active' => base.copyWith(status: EmploymentStatus.active),
      'trash' => base.copyWith(trashed: TrashedMode.only),
      _ => base,
    };
    unawaited(applyFilter(updated));
  }

  String get activeQuickTab {
    final f = filter.value;
    if (f.trashed == TrashedMode.only) return 'trash';
    if (f.highlighted == true) return '5plus';
    if (f.status == EmploymentStatus.active) return 'active';
    return 'all';
  }

  Future<void> resetFilters() async {
    searchQuery.value = '';
    await applyFilter(const EmployeeFilter());
  }

  Future<void> moveToTrash(String id) async {
    await _softDelete(id);
    await reload();
  }

  Future<void> restoreFromTrash(String id) async {
    await _restore(id);
    await reload();
  }

  Future<void> deletePermanently(String id) async {
    await _forceDelete(id);
    await reload();
  }

  @override
  void onClose() {
    _debounceWorker?.dispose();
    unawaited(_repoSub?.cancel());
    super.onClose();
  }
}
