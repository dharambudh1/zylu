import 'dart:async';
import 'dart:math';

import '../../core/cache/ttl_cache.dart';
import '../../core/network/network_mode.dart';
import '../../core/network/retry_policy.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/entities/employee_filter.dart';
import '../../domain/entities/employee_stats.dart';
import '../../domain/entities/paginated_result.dart';
import '../../domain/repositories/employee_repository.dart';
import '../../domain/services/employee_tenure_calculator.dart';
import '../datasources/local_employee_dao.dart';
import '../datasources/local_session_store.dart';
import '../datasources/remote_employee_datasource.dart';
import 'employee_merge_service.dart';
import 'employee_pull_helper.dart';
import 'employee_sync_executor.dart';
import 'employee_sync_scheduler.dart';
import 'employee_sync_state_helper.dart';

/// Offline-first employee repository with SQLite cache, TTL stats & sync.
class EmployeeRepositoryImpl implements EmployeeRepository {
  EmployeeRepositoryImpl({
    required this._dao,
    required this._remote,
    required this._sessionStore,
    required RetryPolicy retryPolicy,
    required this._checkRealConnectivity,
    NetworkMode initialNetworkMode = NetworkMode.auto,
    Random? random,
  }) : _networkMode = initialNetworkMode,
       _helper = EmployeeSyncStateHelper(
         retryPolicy: retryPolicy,
         random: random,
       ) {
    _executor = EmployeeSyncExecutor(
      dao: _dao,
      remote: _remote,
      helper: _helper,
      scheduler: _scheduler,
      mergeService: _mergeService,
      onSessionExpired: () => _sessionExpired = true,
      onEmit: _emit,
    );
    _pullHelper = EmployeePullHelper(
      dao: _dao,
      remote: _remote,
      sessionStore: _sessionStore,
      mergeService: _mergeService,
    );
  }

  final LocalEmployeeDao _dao;
  final RemoteEmployeeDataSource _remote;
  final LocalSessionStore _sessionStore;
  final Future<bool> Function() _checkRealConnectivity;
  final EmployeeSyncStateHelper _helper;
  final EmployeeSyncScheduler _scheduler = EmployeeSyncScheduler();
  final EmployeeMergeService _mergeService = const EmployeeMergeService();
  final EmployeeTenureCalculator _tenureCalc = const EmployeeTenureCalculator();
  final TtlCache<EmployeeStats> _statsCache = TtlCache<EmployeeStats>(
    defaultTtl: const Duration(seconds: 30),
  );
  final StreamController<int> _changes = StreamController<int>.broadcast();
  late final EmployeeSyncExecutor _executor;
  late final EmployeePullHelper _pullHelper;

  NetworkMode _networkMode;
  bool _sessionExpired = false;
  int _revision = 0;

  NetworkMode get networkMode => _networkMode;
  void setNetworkMode(NetworkMode mode) => _networkMode = mode;

  @override
  Stream<int> watchChanges() => _changes.stream;
  @override
  Future<bool> get isSessionExpired async => _sessionExpired;
  @override
  void clearSessionExpiredFlag() => _sessionExpired = false;
  void _emit() {
    _statsCache.clear();
    if (!_changes.isClosed) _changes.add(++_revision);
  }

  @override
  Future<PaginatedResult<Employee>> listEmployees(EmployeeFilter filter) =>
      _dao.query(filter);
  @override
  Future<Employee?> getEmployeeById(String id) => _dao.getById(id);
  @override
  Future<EmployeeStats> getStats() =>
      _statsCache.getOrLoad('stats', _dao.getStats);
  @override
  Future<int> getPendingSyncCount() => _dao.getPendingCount();

  @override
  Future<Employee> createEmployee(Employee employee) =>
      _upsertLocal(employee, PendingOperation.create);
  @override
  Future<Employee> updateEmployee(Employee employee) => _upsertLocal(
    employee,
    employee.pendingOperation == PendingOperation.create
        ? PendingOperation.create
        : PendingOperation.update,
  );
  Future<Employee> _upsertLocal(Employee e, PendingOperation op) async {
    final tenure = _tenureCalc.calculate(
      joiningDate: e.joiningDate,
      status: e.employmentStatus,
      relievingDate: e.relievingDate,
    );
    final pending = _helper.toPending(e.copyWith(tenure: tenure), op);
    await _dao.upsert(pending);
    _emit();
    unawaited(syncEmployee(pending.id, force: true));
    return pending;
  }

  @override
  Future<Employee> softDeleteEmployee(String id) =>
      _mutateStatus(id, DateTime.now().toUtc(), PendingOperation.softDelete);
  @override
  Future<Employee> restoreEmployee(String id) =>
      _mutateStatus(id, null, PendingOperation.restore);
  Future<Employee> _mutateStatus(
    String id,
    DateTime? deletedAt,
    PendingOperation op,
  ) async {
    final existing = await _dao.getById(id);
    if (existing == null) throw StateError('Employee $id not found');
    final updated = _helper.toPending(
      existing.copyWith(
        deletedAt: deletedAt,
        clearDeletedAt: deletedAt == null,
      ),
      op,
    );
    await _dao.upsert(updated);
    _emit();
    unawaited(syncEmployee(id, force: true));
    return updated;
  }

  @override
  Future<void> forceDeleteEmployee(String id) async {
    final existing = await _dao.getById(id);
    if (existing == null) return;
    if (existing.pendingOperation == PendingOperation.create) {
      await _dao.deleteHard(id);
      _emit();
      return;
    }
    await _dao.upsert(
      _helper.toPending(existing, PendingOperation.forceDelete),
    );
    _emit();
    unawaited(syncEmployee(id, force: true));
  }

  @override
  Future<Employee?> syncEmployee(String id, {bool force = false}) =>
      _executor.runSync(
        id: id,
        force: force,
        networkMode: _networkMode,
        checkRealConnectivity: _checkRealConnectivity,
        retryCall: (empId) => syncEmployee(empId),
      );
  @override
  Future<int> syncPending({bool force = false}) async {
    final pending = await _dao.getPending();
    var synced = 0;
    for (final emp in pending) {
      final res = await syncEmployee(emp.id, force: force);
      if (res == null || res.syncStatus == SyncStatus.synced) synced++;
    }
    return synced;
  }

  @override
  Future<int> pullAndMerge() async {
    final online = await _helper.canTransmit(
      mode: _networkMode,
      checkReal: _checkRealConnectivity,
    );
    if (!online) return 0;
    final changed = await _pullHelper.pullAndMerge();
    if (changed > 0) _emit();
    return changed;
  }

  void dispose() {
    _scheduler.dispose();
    unawaited(_changes.close());
  }
}
