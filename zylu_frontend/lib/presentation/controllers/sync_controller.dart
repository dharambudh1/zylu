import 'dart:async';

import 'package:get/get.dart';

import '../../core/network/api_error.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/network_mode.dart';
import '../../data/repositories/employee_repository_impl.dart';
import 'auth_controller.dart';

/// Tracks connectivity, network simulation mode, sync queue count, and expiry.
class SyncController extends GetxController {
  SyncController({
    required EmployeeRepositoryImpl repository,
    required ConnectivityService connectivityService,
    this.autoSyncInterval = const Duration(seconds: 30),
    this.enableAutoSync = true,
  }) : _repo = repository,
       _connectivity = connectivityService;

  final EmployeeRepositoryImpl _repo;
  final ConnectivityService _connectivity;
  final Duration autoSyncInterval;
  final bool enableAutoSync;

  final Rx<NetworkMode> networkMode = NetworkMode.auto.obs;
  final RxBool isOnline = true.obs;
  final RxBool isSyncing = false.obs;
  final RxBool sessionExpired = false.obs;
  final RxInt pendingCount = 0.obs;
  final RxString lastSyncError = ''.obs;

  StreamSubscription<bool>? _netSub;
  StreamSubscription<int>? _repoSub;
  Timer? _autoSyncTimer;
  Future<void>? _inFlight;
  bool _pendingForcedSync = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(refreshStatus());
    _netSub = _connectivity.onConnectivityChanged().listen((online) {
      isOnline.value = online;
      final hasUser =
          !Get.isRegistered<AuthController>() ||
          Get.find<AuthController>().currentUser.value != null;
      if (hasUser &&
          online &&
          !sessionExpired.value &&
          networkMode.value == NetworkMode.auto) {
        unawaited(syncNow());
      }
    });
    _repoSub = _repo.watchChanges().listen((_) => unawaited(refreshStatus()));
    if (enableAutoSync) {
      _autoSyncTimer = Timer.periodic(autoSyncInterval, (_) {
        final hasUser =
            !Get.isRegistered<AuthController>() ||
            Get.find<AuthController>().currentUser.value != null;
        if (hasUser &&
            !sessionExpired.value &&
            !isSyncing.value &&
            networkMode.value != NetworkMode.offline) {
          unawaited(syncNow());
        }
      });
    }
  }

  Future<void> refreshStatus() async {
    pendingCount.value = await _repo.getPendingSyncCount();
    sessionExpired.value = await _repo.isSessionExpired;
    if (networkMode.value == NetworkMode.auto) {
      isOnline.value = await _connectivity.hasConnection();
    } else {
      isOnline.value = networkMode.value != NetworkMode.offline;
    }
  }

  Future<void> setNetworkMode(NetworkMode mode) async {
    networkMode.value = mode;
    _repo.setNetworkMode(mode);
    await refreshStatus();
    if (mode == NetworkMode.online || mode == NetworkMode.auto) {
      await syncNow(force: true);
    }
  }

  Future<void> syncNow({bool force = false}) {
    final hasUser =
        !Get.isRegistered<AuthController>() ||
        Get.find<AuthController>().currentUser.value != null;
    if (!hasUser) return Future<void>.value();
    final running = _inFlight;
    if (running != null) {
      if (force) _pendingForcedSync = true;
      return running;
    }
    final future = _runSyncLoop(force: force);
    _inFlight = future;
    return future;
  }

  Future<void> _runSyncLoop({required bool force}) async {
    var shouldForce = force;
    isSyncing.value = true;
    try {
      do {
        _pendingForcedSync = false;
        try {
          await _repo.syncPending(force: shouldForce);
          await _repo.pullAndMerge();
          lastSyncError.value = '';
          if (networkMode.value != NetworkMode.offline) {
            isOnline.value = true;
          }
        } on ApiException catch (error) {
          lastSyncError.value = error.message;
        } catch (error) {
          lastSyncError.value = error.toString();
        }
        shouldForce = true;
      } while (_pendingForcedSync);
    } finally {
      _inFlight = null;
      isSyncing.value = false;
      await refreshStatus();
    }
  }

  Future<void> retrySingle(String employeeId) async {
    final hasUser =
        !Get.isRegistered<AuthController>() ||
        Get.find<AuthController>().currentUser.value != null;
    if (!hasUser) return;
    isSyncing.value = true;
    try {
      await _repo.syncEmployee(employeeId, force: true);
      lastSyncError.value = '';
    } on ApiException catch (error) {
      lastSyncError.value = error.message;
    } catch (error) {
      lastSyncError.value = error.toString();
    } finally {
      isSyncing.value = false;
      await refreshStatus();
    }
  }

  @override
  void onClose() {
    _autoSyncTimer?.cancel();
    unawaited(_netSub?.cancel());
    unawaited(_repoSub?.cancel());
    super.onClose();
  }
}
