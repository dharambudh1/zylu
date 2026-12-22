import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zylu_frontend/core/constants/storage_keys.dart';
import 'package:zylu_frontend/core/network/api_client.dart';
import 'package:zylu_frontend/data/datasources/local_database.dart';
import 'package:zylu_frontend/data/datasources/local_employee_dao.dart';
import 'package:zylu_frontend/data/datasources/local_session_store.dart';
import 'package:zylu_frontend/data/datasources/remote_employee_datasource.dart';
import 'package:zylu_frontend/data/repositories/employee_merge_service.dart';
import 'package:zylu_frontend/data/repositories/employee_pull_helper.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('ignores stale last_pulled_at when local DB is empty', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.lastPulledAt: '2099-01-01T00:00:00.000Z',
    });
    final prefs = await SharedPreferences.getInstance();
    final sessionStore = LocalSessionStore(prefs);
    final db = await LocalDatabase.openFromFactory(
      databaseFactoryFfi,
      inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final dao = LocalEmployeeDao(db);

    String? capturedSince = 'unset';
    final emp = buildTestEmployee(id: 'fresh-1', firstName: 'Fresh');
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local/api/v1'))
      ..httpClientAdapter = FakeHttpClientAdapter((req) async {
        capturedSince = req.queryParameters['updated_since'] as String?;
        return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
          'data': <dynamic>[buildEmployeeJson(emp)],
          'meta': <String, dynamic>{
            'current_page': 1,
            'last_page': 1,
            'per_page': 100,
            'total': 1,
          },
        });
      });

    final pull = EmployeePullHelper(
      dao: dao,
      remote: RemoteEmployeeDataSource(
        ApiClient(tokenStore: InMemoryTokenStore(), dio: dio),
      ),
      sessionStore: sessionStore,
      mergeService: const EmployeeMergeService(),
    );

    final changed = await pull.pullAndMerge();
    expect(capturedSince, isNull);
    expect(changed, 1);
  });
}
