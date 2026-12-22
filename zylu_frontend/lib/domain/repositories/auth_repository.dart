import '../entities/auth_user.dart';

/// Authentication contract implemented by `AuthRepositoryImpl`.
abstract class AuthRepository {
  Future<AuthUser?> restoreSession();
  Future<AuthUser> login({required String email, required String password});
  Future<void> logout();
  Future<bool> hasStoredToken();
}
