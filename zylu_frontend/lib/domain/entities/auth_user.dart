/// Authenticated user returned by Laravel Sanctum `/auth/*` endpoints.
class AuthUser {
  const AuthUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;
}
