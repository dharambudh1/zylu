import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zylu_frontend/core/l10n/app_translations.dart';
import 'package:zylu_frontend/core/network/connectivity_service.dart';
import 'package:zylu_frontend/core/sync/background_sync_coordinator.dart';
import 'package:zylu_frontend/core/theme/app_theme.dart';
import 'package:zylu_frontend/data/datasources/local_database.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/presentation/bindings/initial_binding.dart';
import 'package:zylu_frontend/presentation/controllers/directory_controller.dart';
import 'package:zylu_frontend/presentation/controllers/locale_controller.dart';
import 'package:zylu_frontend/presentation/controllers/theme_controller.dart';
import 'package:zylu_frontend/presentation/screens/directory_screen.dart';
import 'package:zylu_frontend/presentation/screens/employee_detail_screen.dart';
import 'package:zylu_frontend/presentation/screens/login_screen.dart';
import 'package:zylu_frontend/presentation/screens/settings_screen.dart';
import 'package:zylu_frontend/presentation/widgets/enum_labels.dart';
import 'package:zylu_frontend/presentation/widgets/sync_status_badge.dart';
import 'package:zylu_frontend/presentation/widgets/tenure_trophy_badge.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  tearDown(Get.reset);

  test('BackgroundSyncCoordinator throttles resume flushes', () async {
    var calls = 0;
    var now = DateTime.utc(2026, 12, 22, 10);
    final coordinator = BackgroundSyncCoordinator(
      onResumeFlush: () async => calls++,
      minInterval: const Duration(seconds: 10),
      clock: () => now,
    );
    coordinator.didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(calls, 0);
    coordinator.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(calls, 1);
    now = now.add(const Duration(seconds: 5));
    coordinator.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(calls, 1);
    now = now.add(const Duration(seconds: 15));
    coordinator.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(calls, 2);
  });

  test(
    'EnumLabels covers all enum values and ConnectivityService handles errors',
    () {
      for (final s in EmploymentStatus.values) {
        expect(EnumLabels.status(s), isNotEmpty);
      }
      for (final t in EmploymentType.values) {
        expect(EnumLabels.type(t), isNotEmpty);
      }
      for (final m in WorkMode.values) {
        expect(EnumLabels.workMode(m), isNotEmpty);
      }
      final svc = ConnectivityService();
      expect(svc.onConnectivityChanged(), isA<Stream<bool>>());
    },
  );

  testWidgets(
    'renders Login, Directory, Detail, Settings, and all badges cleanly',
    (tester) async {
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      final db = (await tester.runAsync(
        () => LocalDatabase.openFromFactory(
          databaseFactoryFfi,
          inMemoryDatabasePath,
        ),
      ))!;
      addTearDown(() async {
        Get.reset();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.runAsync(db.close);
      });

      await tester.runAsync(
        () => initAppDependencies(
          prefs: prefs,
          localDb: db,
          tokenStoreOverride: InMemoryTokenStore(),
          connectivityOverride: _FakeConnectivity(),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );

      final emp = buildTestEmployee(
        joiningDate: DateTime.utc(2019),
        notes: 'Key architect',
      );
      Get.find<DirectoryController>().employees.assignAll(
        <dynamic>[emp].cast(),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          translations: AppTranslations(),
          locale: const Locale('en', 'IN'),
          home: const LoginScreen(),
        ),
      );
      expect(find.text('Zylu'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light(),
          translations: AppTranslations(),
          locale: const Locale('en', 'IN'),
          home: const DirectoryScreen(),
        ),
      );
      await tester.pump();
      expect(find.text('Employees'), findsOneWidget);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.dark(),
          translations: AppTranslations(),
          locale: const Locale('en', 'IN'),
          home: EmployeeDetailScreen(employee: emp),
        ),
      );
      await tester.pump();
      expect(find.text('Asha Menon'), findsOneWidget);
      expect(find.text('Key architect'), findsOneWidget);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light(),
          translations: AppTranslations(),
          locale: const Locale('en', 'IN'),
          home: const SettingsScreen(),
        ),
      );
      await tester.pump();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('हिन्दी'), findsOneWidget);
      expect(find.text('తెలుగు'), findsOneWidget);
      expect(find.text('தமிழ்'), findsOneWidget);
      expect(find.text('ಕನ್ನಡ'), findsOneWidget);

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'IN'),
          home: Scaffold(
            body: Wrap(
              children: <Widget>[
                ...TenureTier.values.map((t) => TenureTrophyBadge(tier: t)),
                ...SyncStatus.values.map(
                  (s) => SyncStatusBadge(
                    status: s,
                    nextRetryAt: DateTime.now().toUtc().add(
                      const Duration(seconds: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Synced'), findsOneWidget);
      expect(Get.find<ThemeController>().themeMode.value, ThemeMode.system);
      expect(Get.find<LocaleController>().localeCode.value, 'en_IN');
    },
  );
}

class _FakeConnectivity extends ConnectivityService {
  @override
  Future<bool> hasConnection() async => false;

  @override
  Stream<bool> onConnectivityChanged() => const Stream<bool>.empty();
}
