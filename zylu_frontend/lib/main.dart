import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/l10n/app_translations.dart';
import 'core/sync/background_sync_coordinator.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_database.dart';
import 'domain/entities/employee.dart';
import 'domain/repositories/employee_repository.dart';
import 'domain/usecases/employee_usecases.dart';
import 'presentation/bindings/initial_binding.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/locale_controller.dart';
import 'presentation/controllers/sync_controller.dart';
import 'presentation/controllers/theme_controller.dart';
import 'presentation/routes/app_routes.dart';
import 'presentation/screens/directory_screen.dart';
import 'presentation/screens/employee_detail_screen.dart';
import 'presentation/screens/employee_form_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final prefs = await SharedPreferences.getInstance();
  final localDb = await LocalDatabase.open();
  await initAppDependencies(prefs: prefs, localDb: localDb);
  final hasSession = await Get.find<AuthController>().bootstrapSession();
  final syncCoordinator = BackgroundSyncCoordinator(
    minInterval: const Duration(seconds: 2),
    onResumeFlush: () async {
      if (Get.find<AuthController>().currentUser.value == null) return;
      await Get.find<SyncController>().syncNow();
    },
  )..attach();
  if (hasSession) {
    unawaited(Get.find<SyncController>().syncNow());
  }
  runApp(
    ZyluApp(
      initialRoute: hasSession ? AppRoutes.directory : AppRoutes.login,
      coordinator: syncCoordinator,
    ),
  );
}

class ZyluApp extends StatelessWidget {
  const ZyluApp({required this.initialRoute, this.coordinator, super.key});

  final String initialRoute;
  final BackgroundSyncCoordinator? coordinator;

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final localeCtrl = Get.find<LocaleController>();
    final repo = Get.find<EmployeeRepository>();

    return Obx(
      () => GetMaterialApp(
        title: 'Zylu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeCtrl.themeMode.value,
        translations: AppTranslations(),
        locale: localeCtrl.currentLocale,
        fallbackLocale: AppTranslations.supported.first.locale,
        defaultTransition: defaultTargetPlatform == TargetPlatform.iOS
            ? Transition.cupertino
            : Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 260),
        builder: (context, child) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        ),
        initialRoute: initialRoute,
        getPages: <GetPage<dynamic>>[
          GetPage<void>(name: AppRoutes.login, page: () => const LoginScreen()),
          GetPage<void>(
            name: AppRoutes.directory,
            page: () => const DirectoryScreen(),
          ),
          GetPage<void>(
            name: AppRoutes.detail,
            page: () =>
                EmployeeDetailScreen(employee: Get.arguments as Employee),
          ),
          GetPage<void>(
            name: AppRoutes.form,
            page: () => EmployeeFormScreen(
              existing: Get.arguments as Employee?,
              saveEmployee: SaveEmployeeUseCase(repo),
            ),
          ),
          GetPage<void>(
            name: AppRoutes.settings,
            page: () => const SettingsScreen(),
          ),
        ],
      ),
    );
  }
}
