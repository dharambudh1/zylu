import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zylu_frontend/core/network/api_client.dart';
import 'package:zylu_frontend/core/network/network_mode.dart';
import 'package:zylu_frontend/core/network/retry_policy.dart';
import 'package:zylu_frontend/data/datasources/local_database.dart';
import 'package:zylu_frontend/data/datasources/local_employee_dao.dart';
import 'package:zylu_frontend/data/datasources/local_session_store.dart';
import 'package:zylu_frontend/data/datasources/remote_employee_datasource.dart';
import 'package:zylu_frontend/data/repositories/employee_repository_impl.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  Future<
    ({EmployeeRepositoryImpl repo, LocalEmployeeDao dao, LocalDatabase db})
  >
  makeRepo({
    required AdapterHandler handler,
    NetworkMode mode = NetworkMode.online,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = await LocalDatabase.openFromFactory(
      databaseFactoryFfi,
      inMemoryDatabasePath,
    );
    final dao = LocalEmployeeDao(db);
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local/api/v1'))
      ..httpClientAdapter = FakeHttpClientAdapter(handler);
    final apiClient = ApiClient(tokenStore: InMemoryTokenStore(), dio: dio);
    final repo = EmployeeRepositoryImpl(
      dao: dao,
      remote: RemoteEmployeeDataSource(apiClient),
      sessionStore: LocalSessionStore(prefs),
      retryPolicy: RetryPolicy(
        maxAttempts: 3,
        baseDelay: const Duration(milliseconds: 200),
        maxDelay: const Duration(milliseconds: 500),
        jitterFactor: 0,
      ),
      checkRealConnectivity: () async => true,
      initialNetworkMode: mode,
    );
    return (repo: repo, dao: dao, db: db);
  }

  test(
    'queues offline mutations, backs off on 503/429, and syncs on online',
    () async {
      final env = await makeRepo(
        mode: NetworkMode.offline,
        handler: (req) async =>
            FakeHttpClientAdapter.jsonBody(<String, dynamic>{
              'data': buildEmployeeJson(buildTestEmployee(id: 'off-1')),
            }, statusCode: 201),
      );
      addTearDown(() async {
        env.repo.dispose();
        await env.db.close();
      });

      final created = await env.repo.createEmployee(
        buildTestEmployee(id: 'off-1'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final queued = await env.repo.getEmployeeById(created.id);
      expect(queued?.syncStatus, SyncStatus.failed);
      expect(queued?.retryCount, greaterThanOrEqualTo(1));
      expect(await env.repo.getPendingSyncCount(), 1);

      env.repo.setNetworkMode(NetworkMode.online);
      final syncedCount = await env.repo.syncPending(force: true);
      expect(syncedCount, 1);
      expect(
        (await env.repo.getEmployeeById(created.id))?.syncStatus,
        SyncStatus.synced,
      );
    },
  );

  test('handles 422 validation stop, 401 auth pause, 409 conflict merge, and force delete', () async {
    var mode = '422';
    final serverNewer = buildTestEmployee(
      id: 'sync-1',
      designation: 'Server Principal',
      updatedAt: DateTime.utc(2026, 12, 22, 12),
    );

    final env = await makeRepo(
      handler: (req) async {
        if (mode == '422') {
          return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
            'message': 'Validation failed',
            'errors': <String, dynamic>{
              'email': <String>['Taken'],
            },
          }, statusCode: 422);
        }
        if (mode == '401') {
          return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
            'message': 'Unauthenticated',
          }, statusCode: 401);
        }
        if (mode == '409') {
          if (req.method == 'GET') {
            return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
              'data': buildEmployeeJson(serverNewer),
            });
          }
          return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
            'message': 'Conflict',
          }, statusCode: 409);
        }
        if (req.method == 'DELETE' && req.path.endsWith('/force')) {
          return FakeHttpClientAdapter.jsonBody(
            <String, dynamic>{},
            statusCode: 204,
          );
        }
        return FakeHttpClientAdapter.jsonBody(<String, dynamic>{
          'data': buildEmployeeJson(serverNewer),
        });
      },
    );
    addTearDown(() async {
      env.repo.dispose();
      await env.db.close();
    });

    await env.dao.upsert(
      buildTestEmployee(
        id: 'sync-1',
        syncStatus: SyncStatus.pending,
        pendingOperation: PendingOperation.update,
        updatedAt: DateTime.utc(2026, 12, 22, 11),
      ),
    );

    // 422 -> needsAttention (no retry loop)
    final vErr = await env.repo.syncEmployee('sync-1', force: true);
    expect(vErr?.syncStatus, SyncStatus.needsAttention);
    expect(vErr?.validationErrors['email'], 'Taken');

    // 401 -> pause without losing mutation
    mode = '401';
    final paused = await env.repo.syncEmployee('sync-1', force: true);
    expect(paused?.syncStatus, SyncStatus.pending);
    expect(await env.repo.isSessionExpired, isTrue);
    env.repo.clearSessionExpiredFlag();
    expect(await env.repo.isSessionExpired, isFalse);

    // 409 -> pulls server record & LWW merges
    mode = '409';
    final merged = await env.repo.syncEmployee('sync-1', force: true);
    expect(merged?.designation, 'Server Principal');
    expect(merged?.syncStatus, SyncStatus.synced);

    // Soft delete, restore, and force delete
    mode = 'ok';
    final trashed = await env.repo.softDeleteEmployee('sync-1');
    expect(trashed.isDeleted, isTrue);
    await env.repo.syncPending(force: true);
    await env.repo.restoreEmployee('sync-1');
    await env.repo.syncPending(force: true);
    await env.repo.forceDeleteEmployee('sync-1');
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await env.repo.syncPending(force: true);
    expect(await env.repo.getEmployeeById('sync-1'), isNull);
  });
}
