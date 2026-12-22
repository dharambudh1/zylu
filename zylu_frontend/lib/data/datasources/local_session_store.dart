import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/storage_keys.dart';
import '../models/auth_user_model.dart';

/// Persists non-secret session metadata and UI preferences in SharedPreferences.
class LocalSessionStore {
  const LocalSessionStore(this._prefs);

  final SharedPreferences _prefs;

  AuthUserModel? readUser() {
    final raw = _prefs.getString(StorageKeys.cachedUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthUserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(AuthUserModel user) =>
      _prefs.setString(StorageKeys.cachedUser, jsonEncode(user.toJson()));

  Future<void> clearUser() => _prefs.remove(StorageKeys.cachedUser);

  String? readThemeMode() => _prefs.getString(StorageKeys.themeMode);

  Future<void> saveThemeMode(String mode) =>
      _prefs.setString(StorageKeys.themeMode, mode);

  String? readLocaleCode() => _prefs.getString(StorageKeys.localeCode);

  Future<void> saveLocaleCode(String code) =>
      _prefs.setString(StorageKeys.localeCode, code);

  String? readLastPulledAt() => _prefs.getString(StorageKeys.lastPulledAt);

  Future<void> saveLastPulledAt(String iso) =>
      _prefs.setString(StorageKeys.lastPulledAt, iso);
}
