import '../../core/security/secure_token_store.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_session_store.dart';
import '../datasources/remote_auth_datasource.dart';

/// Sanctum auth repository with offline-safe session restoration.
///
/// Logout clears ONLY the bearer token and cached user profile; pending
/// offline employee mutations remain intact in SQLite to prevent data loss.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._remote,
    required this._tokenStore,
    required this._sessionStore,
  });

  final RemoteAuthDataSource _remote;
  final TokenStore _tokenStore;
  final LocalSessionStore _sessionStore;

  @override
  Future<bool> hasStoredToken() async {
    final token = await _tokenStore.readToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final hasToken = await hasStoredToken();
    if (!hasToken) return null;
    return _sessionStore.readUser();
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final result = await _remote.login(email: email, password: password);
    await _tokenStore.writeToken(result.token);
    await _sessionStore.saveUser(result.user);
    return result.user;
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Allow offline logout while still revoking local credentials.
    }
    await _tokenStore.clearToken();
    await _sessionStore.clearUser();
  }
}
