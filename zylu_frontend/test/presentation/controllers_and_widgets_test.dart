import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zylu_frontend/core/l10n/app_translations.dart';
import 'package:zylu_frontend/core/network/network_mode.dart';
import 'package:zylu_frontend/data/datasources/local_database.dart';
import 'package:zylu_frontend/data/datasources/local_employee_dao.dart';
import 'package:zylu_frontend/data/datasources/local_session_store.dart';
import 'package:zylu_frontend/domain/entities/employee.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/domain/entities/employee_stats.dart';
import 'package:zylu_frontend/domain/repositories/employee_repository.dart';
import 'package:zylu_frontend/domain/usecases/employee_usecases.dart';
import 'package:zylu_frontend/presentation/controllers/employee_form_controller.dart';
import 'package:zylu_frontend/presentation/controllers/locale_controller.dart';
import 'package:zylu_frontend/presentation/controllers/theme_controller.dart';
import 'package:zylu_frontend/presentation/widgets/employee_card.dart';
import 'package:zylu_frontend/presentation/widgets/kpi_strip.dart';
import 'package:zylu_frontend/presentation/widgets/network_simulator_bar.dart';
import 'package:zylu_frontend/presentation/widgets/tenure_trophy_badge.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  tearDown(Get.reset);

  test('ThemeController and LocaleController persist selections', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = LocalSessionStore(prefs);
    ThemeMode? appliedTheme;
    Locale? appliedLocale;
    final themeCtrl = ThemeController(
      store,
      applyTheme: (m) => appliedTheme = m,
    )..onInit();
    final localeCtrl = LocaleController(
      store,
      applyLocale: (l) async => appliedLocale = l,
    )..onInit();

    await themeCtrl.setMode(ThemeMode.dark);
    expect(appliedTheme, ThemeMode.dark);
    expect(themeCtrl.themeMode.value, ThemeMode.dark);
    expect(store.readThemeMode(), 'dark');

    await localeCtrl.setLocale('hi_IN');
    expect(appliedLocale?.languageCode, 'hi');
    expect(localeCtrl.localeCode.value, 'hi_IN');
    expect(store.readLocaleCode(), 'hi_IN');
    expect(localeCtrl.currentLocale.languageCode, 'hi');
  });

  test(
    'EmployeeFormController validates required fields and cross-field rules',
    () async {
      final db = await LocalDatabase.openFromFactory(
        databaseFactoryFfi,
        inMemoryDatabasePath,
      );
      addTearDown(db.close);
      final dao = LocalEmployeeDao(db);

      final ctrl = EmployeeFormController(
        saveEmployee: SaveEmployeeUseCase(_UnusedRepo(dao)),
      )..onInit();
      addTearDown(ctrl.onClose);

      expect(ctrl.validate(), isFalse);
      expect(ctrl.fieldErrors['employee_code'], isNotNull);
      expect(ctrl.fieldErrors['email'], isNotNull);

      ctrl.codeCtrl.text = 'ZYL-7777';
      ctrl.firstNameCtrl.text = 'Kiran';
      ctrl.lastNameCtrl.text = 'Rao';
      ctrl.emailCtrl.text = 'kiran@zylu.local';
      ctrl.designationCtrl.text = 'Lead';
      ctrl.departmentCtrl.text = 'Engineering';
      ctrl.totalExpCtrl.text = '24';
      ctrl.relevantExpCtrl.text = '36';
      expect(ctrl.validate(), isFalse);
      expect(ctrl.fieldErrors['relevant_experience_months'], isNotNull);

      ctrl.relevantExpCtrl.text = '18';
      ctrl.joiningDate.value = DateTime.utc(2024, 5);
      ctrl.resignationDate.value = DateTime.utc(2024, 4);
      expect(ctrl.validate(), isFalse);
      expect(ctrl.fieldErrors['resignation_date'], isNotNull);

      ctrl.resignationDate.value = null;
      expect(ctrl.validate(), isTrue);
    },
  );

  testWidgets(
    'EmployeeCard highlights active >5y with trophy badge and renders KPI/Network bars',
    (tester) async {
      final veteran = buildTestEmployee(
        joiningDate: DateTime.utc(2019),
        syncStatus: SyncStatus.failed,
      );
      final exactFive = buildTestEmployee(
        id: 'exact',
        code: 'ZYL-0005',
        firstName: 'Vikram',
        joiningDate: DateTime.utc(2021, 12, 22),
      );

      NetworkMode selectedMode = NetworkMode.auto;
      var retryTapped = false;

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en', 'IN'),
          home: Scaffold(
            body: ListView(
              children: <Widget>[
                EmployeeCard(
                  employee: veteran,
                  onTap: () {},
                  onRetry: () => retryTapped = true,
                ),
                EmployeeCard(employee: exactFive, onTap: () {}),
                const TenureTrophyBadge(tier: TenureTier.legend),
                const TenureTrophyBadge(tier: TenureTier.pillar),
                const TenureTrophyBadge(tier: TenureTier.veteran),
                const KpiStrip(
                  stats: EmployeeStats(
                    total: 10,
                    active: 8,
                    highlighted: 3,
                    trashed: 1,
                    veteranCount: 1,
                    pillarCount: 1,
                    legendCount: 1,
                    departments: <String>['Engineering'],
                  ),
                  pendingSync: 2,
                ),
                NetworkSimulatorBar(
                  currentMode: selectedMode,
                  onSelect: (m) => selectedMode = m,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Asha Menon'), findsOneWidget);
      expect(find.text('Vikram Menon'), findsOneWidget);
      expect(find.text('Legend'), findsOneWidget);
      expect(find.text('Pillar'), findsOneWidget);
      expect(find.text('Veteran'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Retry'));
      expect(retryTapped, isTrue);

      await tester.tap(find.text('Offline'));
      expect(selectedMode, NetworkMode.offline);
    },
  );
}

class _UnusedRepo extends Fake implements EmployeeRepository {
  _UnusedRepo(this._dao);
  final LocalEmployeeDao _dao;

  @override
  Future<Employee> createEmployee(Employee employee) async {
    await _dao.upsert(employee);
    return employee;
  }
}
