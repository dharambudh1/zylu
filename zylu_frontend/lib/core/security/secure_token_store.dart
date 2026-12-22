import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

/// Abstraction over secure bearer-token storage for easy unit testing.
abstract class TokenStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clearToken();
}

/// Keychain / Android Keystore-backed token storage using
/// `flutter_secure_storage`.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: StorageKeys.authToken);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: StorageKeys.authToken, value: token);

  @override
  Future<void> clearToken() => _storage.delete(key: StorageKeys.authToken);
}
