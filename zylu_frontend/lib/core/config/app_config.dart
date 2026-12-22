/// Environment-driven runtime configuration for Zylu Employee Management.
class AppConfig {
  AppConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _envSslPin = String.fromEnvironment('SSL_PIN_SHA256');
  static const String defaultBaseUrl =
      'https://zylu-backend.onrender.com/api/v1';
  static const String appName = 'Zylu';

  /// Base API URL defaulting to the live HTTPS Render deployment.
  /// Override with `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` for local dev.
  static String get apiBaseUrl =>
      _envBaseUrl.isNotEmpty ? _envBaseUrl : defaultBaseUrl;

  /// Optional SHA-256 certificate fingerprint for TLS pinning in production.
  static String get sslPinSha256 => _envSslPin;

  // Generous timeouts to absorb Render free-tier cold starts (50s+).
  static const Duration connectTimeout = Duration(seconds: 75);
  static const Duration receiveTimeout = Duration(seconds: 90);
  static const Duration sendTimeout = Duration(seconds: 60);
}
