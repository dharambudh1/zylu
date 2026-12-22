import 'dart:async';

import 'package:get/get.dart';

import '../../core/network/api_error.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/employee_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../routes/app_routes.dart';
import 'sync_controller.dart';

/// Manages Sanctum authentication and offline-safe session lifecycle.
class AuthController extends GetxController {
  AuthController({
    required this._restoreSession,
    required this._login,
    required this._logout,
    required EmployeeRepository employeeRepository,
  }) : _employeeRepo = employeeRepository;

  final RestoreSessionUseCase _restoreSession;
  final LoginUseCase _login;
  final LogoutUseCase _logout;
  final EmployeeRepository _employeeRepo;

  final Rxn<AuthUser> currentUser = Rxn<AuthUser>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<bool> bootstrapSession() async {
    final restored = await _restoreSession();
    currentUser.value = restored;
    return restored != null;
  }

  Future<bool> signIn({
    required String email,
    required String password,
    bool navigate = true,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final user = await _login(email: email, password: password);
      currentUser.value = user;
      _employeeRepo.clearSessionExpiredFlag();
      if (Get.isRegistered<SyncController>()) {
        final sync = Get.find<SyncController>();
        sync.sessionExpired.value = false;
        sync.lastSyncError.value = '';
      }
      if (navigate) {
        // Do NOT await Get.offAllNamed — its Future only completes when the
        // destination route is popped, which previously blocked post-login sync.
        unawaited(Get.offAllNamed<void>(AppRoutes.directory));
        if (Get.isRegistered<SyncController>()) {
          unawaited(Get.find<SyncController>().syncNow(force: true));
        } else {
          try {
            await _employeeRepo.syncPending();
            await _employeeRepo.pullAndMerge();
          } catch (_) {
            // Offline-first: cached SQLite data still renders immediately.
          }
        }
      }
      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut({bool navigate = true}) async {
    await _logout();
    _employeeRepo.clearSessionExpiredFlag();
    if (Get.isRegistered<SyncController>()) {
      final sync = Get.find<SyncController>();
      sync.sessionExpired.value = false;
      sync.lastSyncError.value = '';
    }
    currentUser.value = null;
    if (navigate) {
      unawaited(Get.offAllNamed<void>(AppRoutes.login));
    }
  }
}
