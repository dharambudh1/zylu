import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zylu_frontend/data/datasources/local_database.dart';
import 'package:zylu_frontend/data/datasources/local_employee_dao.dart';
import 'package:zylu_frontend/data/models/employee_model.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/domain/entities/employee_filter.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('maps API JSON and runs full SQLite CRUD, search, filter, sort, pagination, and stats', () async {
    final localDb = await LocalDatabase.openFromFactory(
      databaseFactoryFfi,
      inMemoryDatabasePath,
    );
    addTearDown(localDb.close);

    final dao = LocalEmployeeDao(localDb);
    final asOf = DateTime.utc(2026, 12, 22);

    final legend = buildTestEmployee(
      id: '1',
      firstName: 'Aarav',
      lastName: 'Legend',
      joiningDate: DateTime.utc(2013),
      workMode: WorkMode.remote,
      asOf: asOf,
    );
    final veteran = buildTestEmployee(
      id: '2',
      code: 'ZYL-0002',
      firstName: 'Priya',
      lastName: 'Veteran',
      department: 'Product',
      joiningDate: DateTime.utc(2020),
      syncStatus: SyncStatus.pending,
      pendingOperation: PendingOperation.update,
      asOf: asOf,
    );
    final exactFive = buildTestEmployee(
      id: '3',
      code: 'ZYL-0003',
      firstName: 'Vikram',
      lastName: 'Exact',
      department: 'Design',
      joiningDate: DateTime.utc(2021, 12, 22),
      asOf: asOf,
    );
    final trashed = buildTestEmployee(
      id: '4',
      code: 'ZYL-0004',
      firstName: 'Deleted',
      lastName: 'User',
      department: 'Finance',
      deletedAt: asOf,
      asOf: asOf,
    );

    // Roundtrip API JSON
    final parsed = EmployeeModel.fromApiJson(
      buildEmployeeJson(legend),
      asOf: asOf,
    );
    expect(parsed.fullName, 'Aarav Legend');
    expect(parsed.isHighlighted, isTrue);
    expect(parsed.tenure.tier, TenureTier.legend);
    expect(EmployeeModel.toApiPayload(parsed)['employee_code'], 'ZYL-0001');

    await dao.upsertAll(<dynamic>[legend, veteran, exactFive, trashed].cast());
    expect((await dao.getById('1', asOf: asOf))?.employeeCode, 'ZYL-0001');
    expect(await dao.getById('missing'), isNull);
    expect(await dao.getPendingCount(), 1);
    expect((await dao.getPending(asOf: asOf)).single.id, '2');

    // Filters & search
    expect(
      (await dao.query(
        const EmployeeFilter(search: 'aarav'),
        asOf: asOf,
      )).total,
      1,
    );
    expect(
      (await dao.query(
        const EmployeeFilter(highlighted: true),
        asOf: asOf,
      )).total,
      2,
    );
    expect(
      (await dao.query(
        const EmployeeFilter(highlighted: false),
        asOf: asOf,
      )).total,
      1,
    );
    expect(
      (await dao.query(
        const EmployeeFilter(trashed: TrashedMode.only),
        asOf: asOf,
      )).total,
      1,
    );
    expect(
      (await dao.query(
        const EmployeeFilter(tier: TenureTier.legend),
        asOf: asOf,
      )).total,
      1,
    );
    expect(
      (await dao.query(
        const EmployeeFilter(
          status: EmploymentStatus.active,
          type: EmploymentType.fullTime,
          workMode: WorkMode.remote,
          department: 'engineering',
          sortBy: EmployeeSortField.firstName,
          ascending: true,
          perPage: 1,
        ),
        asOf: asOf,
      )).items.single.id,
      '1',
    );

    // Stats
    final stats = await dao.getStats(asOf: asOf);
    expect(stats.total, 3);
    expect(stats.active, 3);
    expect(stats.highlighted, 2);
    expect(stats.trashed, 1);
    expect(stats.legendCount, 1);
    expect(stats.veteranCount, 1);
    expect(stats.departments, <String>['Design', 'Engineering', 'Product']);

    await dao.deleteHard('4');
    expect(await dao.getById('4'), isNull);
  });
}
