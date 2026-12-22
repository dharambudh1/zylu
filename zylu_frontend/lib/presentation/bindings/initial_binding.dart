import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/retry_policy.dart';
import '../../core/security/secure_token_store.dart';
import '../../data/datasources/local_database.dart';
import '../../data/datasources/local_employee_dao.dart';
import '../../data/datasources/local_session_store.dart';
import '../../data/datasources/remote_auth_datasource.dart';
import '../../data/datasources/remote_employee_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/employee_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/employee_usecases.dart';
import '../controllers/auth_controller.dart';
import '../controllers/directory_controller.dart';
import '../controllers/locale_controller.dart';
import '../controllers/sync_controller.dart';
import '../controllers/theme_controller.dart';

/// Bootstraps all persistent dependencies into GetX DI before `runApp`.
Future<void> initAppDependencies({
  required SharedPreferences prefs,
  required LocalDatabase localDb,
  TokenStore? tokenStoreOverride,
  ConnectivityService? connectivityOverride,
}) async {
  final tokenStore =
      tokenStoreOverride ?? const SecureTokenStore(FlutterSecureStorage());
  final sessionStore = LocalSessionStore(prefs);
  final connectivity = connectivityOverride ?? ConnectivityService();
  final dao = LocalEmployeeDao(localDb);

  late final EmployeeRepositoryImpl employeeRepo;
  final apiClient = ApiClient(
    tokenStore: tokenStore,
    onUnauthorized: () {
      final hasUser =
          Get.isRegistered<AuthController>() &&
          Get.find<AuthController>().currentUser.value != null;
      if (hasUser && Get.isRegistered<SyncController>()) {
        Get.find<SyncController>().sessionExpired.value = true;
      }
    },
  );
  final remoteAuth = RemoteAuthDataSource(apiClient);
  // Silently wake Render free-tier instance while the app initializes.
  if (connectivityOverride == null) {
    unawaited(apiClient.warmUp());
  }
  final remoteEmployee = RemoteEmployeeDataSource(apiClient);
  final authRepo = AuthRepositoryImpl(
    remote: remoteAuth,
    tokenStore: tokenStore,
    sessionStore: sessionStore,
  );
  employeeRepo = EmployeeRepositoryImpl(
    dao: dao,
    remote: remoteEmployee,
    sessionStore: sessionStore,
    retryPolicy: RetryPolicy(),
    checkRealConnectivity: connectivity.hasConnection,
  );

  Get.put<AuthRepository>(authRepo, permanent: true);
  Get.put<EmployeeRepository>(employeeRepo, permanent: true);
  Get.put<EmployeeRepositoryImpl>(employeeRepo, permanent: true);
  Get.put<ThemeController>(ThemeController(sessionStore), permanent: true);
  Get.put<LocaleController>(LocaleController(sessionStore), permanent: true);
  Get.put<AuthController>(
    AuthController(
      restoreSession: RestoreSessionUseCase(authRepo),
      login: LoginUseCase(authRepo),
      logout: LogoutUseCase(authRepo),
      employeeRepository: employeeRepo,
    ),
    permanent: true,
  );
  Get.put<SyncController>(
    SyncController(repository: employeeRepo, connectivityService: connectivity),
    permanent: true,
  );
  Get.put<DirectoryController>(
    DirectoryController(
      repository: employeeRepo,
      listEmployees: ListEmployeesUseCase(employeeRepo),
      getStats: GetEmployeeStatsUseCase(employeeRepo),
      softDelete: SoftDeleteEmployeeUseCase(employeeRepo),
      restore: RestoreEmployeeUseCase(employeeRepo),
      forceDelete: ForceDeleteEmployeeUseCase(employeeRepo),
    ),
    permanent: true,
  );
}
