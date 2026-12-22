import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/datasources/local_session_store.dart';

/// Persists and switches between System, Light, and Dark themes.
class ThemeController extends GetxController {
  ThemeController(this._store, {void Function(ThemeMode)? applyTheme})
    : _applyTheme = applyTheme ?? Get.changeThemeMode;

  final LocalSessionStore _store;
  final void Function(ThemeMode) _applyTheme;
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    themeMode.value = _decode(_store.readThemeMode());
  }

  Future<void> setMode(ThemeMode mode) async {
    themeMode.value = mode;
    _applyTheme(mode);
    await _store.saveThemeMode(mode.name);
  }

  static ThemeMode _decode(String? raw) => ThemeMode.values.firstWhere(
    (m) => m.name == raw,
    orElse: () => ThemeMode.system,
  );
}
