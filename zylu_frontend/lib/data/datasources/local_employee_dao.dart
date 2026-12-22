import 'package:sqflite/sqflite.dart';

import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/entities/employee_filter.dart';
import '../../domain/entities/employee_stats.dart';
import '../../domain/entities/paginated_result.dart';
import '../models/employee_model.dart';
import 'local_database.dart';

/// SQLite DAO mirroring backend search, filter, sort, pagination, and stats.
class LocalEmployeeDao {
  const LocalEmployeeDao(this._localDb);

  final LocalDatabase _localDb;
  Database get _db => _localDb.db;

  Future<void> upsert(Employee employee) => _db.insert(
    'employees_cache',
    EmployeeModel.toDbRow(employee),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<void> upsertAll(List<Employee> employees) async {
    final batch = _db.batch();
    for (final e in employees) {
      batch.insert(
        'employees_cache',
        EmployeeModel.toDbRow(e),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<Employee?> getById(String id, {DateTime? asOf}) async {
    final rows = await _db.query(
      'employees_cache',
      where: 'id = ?',
      whereArgs: <Object>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return EmployeeModel.fromDbRow(rows.first, asOf: asOf);
  }

  Future<void> deleteHard(String id) =>
      _db.delete('employees_cache', where: 'id = ?', whereArgs: <Object>[id]);

  Future<List<Employee>> getPending({DateTime? asOf}) async {
    final rows = await _db.query(
      'employees_cache',
      where: 'sync_status != ?',
      whereArgs: <Object>[SyncStatus.synced.apiValue],
      orderBy: 'updated_at ASC',
    );
    return rows.map((r) => EmployeeModel.fromDbRow(r, asOf: asOf)).toList();
  }

  Future<int> getPendingCount() async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM employees_cache WHERE sync_status != ?',
      <Object>[SyncStatus.synced.apiValue],
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }

  Future<PaginatedResult<Employee>> query(
    EmployeeFilter filter, {
    DateTime? asOf,
  }) async {
    final rows = await _db.query('employees_cache');
    var items = rows
        .map((r) => EmployeeModel.fromDbRow(r, asOf: asOf))
        .where((e) => e.pendingOperation != PendingOperation.forceDelete)
        .where((e) => _matchesFilter(e, filter))
        .toList();

    items.sort((a, b) => _compare(a, b, filter.sortBy, filter.ascending));
    final total = items.length;
    final perPage = filter.perPage.clamp(1, 100);
    final lastPage = total == 0 ? 1 : ((total + perPage - 1) ~/ perPage);
    final page = filter.page.clamp(1, lastPage);
    final start = (page - 1) * perPage;
    items = start >= total
        ? <Employee>[]
        : items.sublist(start, (start + perPage).clamp(0, total));

    return PaginatedResult<Employee>(
      items: items,
      currentPage: page,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
    );
  }

  Future<EmployeeStats> getStats({DateTime? asOf}) async {
    final rows = await _db.query('employees_cache');
    final all = rows
        .map((r) => EmployeeModel.fromDbRow(r, asOf: asOf))
        .where((e) => e.pendingOperation != PendingOperation.forceDelete)
        .toList();
    final live = all.where((e) => !e.isDeleted).toList();
    final depts = live.map((e) => e.department).toSet().toList()..sort();

    return EmployeeStats(
      total: live.length,
      active: live
          .where((e) => e.employmentStatus == EmploymentStatus.active)
          .length,
      highlighted: live.where((e) => e.isHighlighted).length,
      trashed: all.where((e) => e.isDeleted).length,
      veteranCount: live
          .where((e) => e.tenure.tier == TenureTier.veteran)
          .length,
      pillarCount: live.where((e) => e.tenure.tier == TenureTier.pillar).length,
      legendCount: live.where((e) => e.tenure.tier == TenureTier.legend).length,
      departments: depts,
    );
  }

  static bool _matchesFilter(Employee e, EmployeeFilter f) {
    if (f.trashed == TrashedMode.none && e.isDeleted) return false;
    if (f.trashed == TrashedMode.only && !e.isDeleted) return false;
    if (f.status != null && e.employmentStatus != f.status) return false;
    if (f.type != null && e.employmentType != f.type) return false;
    if (f.workMode != null && e.workMode != f.workMode) return false;
    if (f.department != null &&
        f.department!.isNotEmpty &&
        e.department.toLowerCase() != f.department!.toLowerCase()) {
      return false;
    }
    if (f.highlighted != null && e.isHighlighted != f.highlighted) return false;
    if (f.tier != null && e.tenure.tier != f.tier) return false;
    final q = f.search.trim().toLowerCase();
    if (q.isNotEmpty) {
      final hay = [
        e.firstName,
        e.lastName,
        e.fullName,
        e.email,
        e.employeeCode,
        e.designation,
        e.department,
        e.workLocation ?? '',
      ].join(' ').toLowerCase();
      if (!hay.contains(q)) return false;
    }
    return true;
  }

  static int _compare(
    Employee a,
    Employee b,
    EmployeeSortField field,
    bool ascending,
  ) {
    final cmp = switch (field) {
      EmployeeSortField.joiningDate => a.joiningDate.compareTo(b.joiningDate),
      EmployeeSortField.firstName => a.firstName.toLowerCase().compareTo(
        b.firstName.toLowerCase(),
      ),
      EmployeeSortField.lastName => a.lastName.toLowerCase().compareTo(
        b.lastName.toLowerCase(),
      ),
      EmployeeSortField.employeeCode => a.employeeCode.toLowerCase().compareTo(
        b.employeeCode.toLowerCase(),
      ),
      EmployeeSortField.department => a.department.toLowerCase().compareTo(
        b.department.toLowerCase(),
      ),
      EmployeeSortField.totalExperienceMonths =>
        a.totalExperienceMonths.compareTo(b.totalExperienceMonths),
      EmployeeSortField.createdAt => a.createdAt.compareTo(b.createdAt),
      EmployeeSortField.updatedAt => a.updatedAt.compareTo(b.updatedAt),
    };
    return ascending ? cmp : -cmp;
  }
}
