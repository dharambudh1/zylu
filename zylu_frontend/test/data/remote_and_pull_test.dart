import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zylu_frontend/core/network/api_client.dart';
import 'package:zylu_frontend/core/network/api_error.dart';
import 'package:zylu_frontend/data/datasources/local_database.dart';
import 'package:zylu_frontend/data/datasources/local_employee_dao.dart';
import 'package:zylu_frontend/data/datasources/local_session_store.dart';
import 'package:zylu_frontend/data/datasources/remote_auth_datasource.dart';
import 'package:zylu_frontend/data/datasources/remote_employee_datasource.dart';
import 'package:zylu_frontend/data/models/auth_user_model.dart';
import 'package:zylu_frontend/data/models/employee_stats_model.dart';
import 'package:zylu_frontend/data/repositories/auth_repository_impl.dart';
import 'package:zylu_frontend/data/repositories/employee_merge_service.dart';
import 'package:zylu_frontend/data/repositories/employee_pull_helper.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/domain/entities/employee_filter.dart';
import 'package:zylu_frontend/domain/entities/paginated_result.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'RemoteAuthDataSource and AuthRepositoryImpl login, restore, and logout',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final sessionStore = LocalSessionStore(prefs);
      final tokenStore = InMemoryTokenStore();

      final dio = Dio(BaseOptions(baseUrl: 'http://test.local/api/v1'))
        ..httpClientAdapter = FakeHttpClientAdapter((req) async {
          if (req.path.endsWith('/auth/login')) {
            return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
              'token': 'tok-123',
              'user': <String, dynamic>{
                'id': '1',
                'name': 'Admin',
                'email': 'admin@zylu.local',
              },
            });
          }
          return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
            'message': 'ok',
          });
        });

      final repo = AuthRepositoryImpl(
        remote: RemoteAuthDataSource(
          ApiClient(tokenStore: tokenStore, dio: dio),
        ),
        tokenStore: tokenStore,
        sessionStore: sessionStore,
      );

      expect(await repo.restoreSession(), isNull);
      final user = await repo.login(email: 'admin@zylu.local', password: 'pw');
      expect(user.email, 'admin@zylu.local');
      expect(await repo.hasStoredToken(), isTrue);
      expect((await repo.restoreSession())?.name, 'Admin');
      await repo.logout();
      expect(await repo.hasStoredToken(), isFalse);
      expect(sessionStore.readUser(), isNull);

      final decoded = AuthUserModel.fromJson(const <String, dynamic>{
        'id': 9,
        'name': 'Test',
        'email': 't@zylu.local',
      });
      expect(decoded.toJson()['id'], '9');
    },
  );

  test(
    'EmployeePullHelper delta-pulls paginated records and stats model parses',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final sessionStore = LocalSessionStore(prefs);
      final db = await LocalDatabase.openFromFactory(
        databaseFactoryFfi,
        inMemoryDatabasePath,
      );
      addTearDown(db.close);
      final dao = LocalEmployeeDao(db);

      final e1 = buildTestEmployee(id: 'p1', firstName: 'PageOne');
      final e2 = buildTestEmployee(id: 'p2', firstName: 'PageTwo');

      final dio = Dio(BaseOptions(baseUrl: 'http://test.local/api/v1'))
        ..httpClientAdapter = FakeHttpClientAdapter((req) async {
          if (req.path.endsWith('/employees/stats')) {
            return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
              'data': <String, dynamic>{
                'total': 2,
                'active': 2,
                'highlighted': 1,
                'trashed': 0,
                'tiers': <String, dynamic>{
                  'veteran': 1,
                  'pillar': 0,
                  'legend': 0,
                },
                'departments': <String>['Engineering'],
              },
            });
          }
          final page = req.queryParameters['page'];
          return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
            'data': <dynamic>[buildEmployeeJson(page == 1 ? e1 : e2)],
            'meta': <String, dynamic>{
              'current_page': page,
              'last_page': 2,
              'per_page': 100,
              'total': 2,
            },
          });
        });

      final remote = RemoteEmployeeDataSource(
        ApiClient(tokenStore: InMemoryTokenStore(), dio: dio),
      );
      final pull = EmployeePullHelper(
        dao: dao,
        remote: remote,
        sessionStore: sessionStore,
        mergeService: const EmployeeMergeService(),
      );

      final changed = await pull.pullAndMerge();
      expect(changed, 2);
      expect(sessionStore.readLastPulledAt(), isNotNull);

      final stats = await remote.fetchStats();
      expect(stats.total, 2);
      expect(stats.veteranCount, 1);
      expect(EmployeeStatsModel.fromJson(const <String, dynamic>{}).total, 0);

      const res = PaginatedResult<String>(
        items: <String>['a'],
        currentPage: 1,
        lastPage: 2,
        perPage: 1,
        total: 2,
      );
      expect(res.hasMore, isTrue);

      const f = EmployeeFilter(
        status: EmploymentStatus.active,
        type: EmploymentType.fullTime,
        workMode: WorkMode.hybrid,
        department: 'Eng',
        highlighted: true,
        tier: TenureTier.veteran,
      );
      expect(f.activeFilterCount, 6);
      expect(
        f
            .copyWith(
              clearStatus: true,
              clearType: true,
              clearWorkMode: true,
              clearDepartment: true,
              clearHighlighted: true,
              clearTier: true,
            )
            .activeFilterCount,
        0,
      );

      expect(
        () => ApiException.fromStatusCode(statusCode: 500, message: 'err'),
        returnsNormally,
      );
    },
  );
}
