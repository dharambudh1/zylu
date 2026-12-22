/// Shared numeric and behavioral constants across the app.
class AppConstants {
  AppConstants._();

  static const int defaultPageSize = 15;
  static const int maxPageSize = 100;
  static const int debounceMs = 350;
  static const int maxRetryAttempts = 5;
  static const Duration retryBaseDelay = Duration(seconds: 1);
  static const Duration retryMaxDelay = Duration(seconds: 30);
  static const double retryJitterFactor = 0.25;
  static const Duration syncResumeCooldown = Duration(seconds: 15);
  static const int dbVersion = 1;
  static const String dbFileName = 'zylu_employees.db';

  // Reviewer convenience hints for the seeded local backend account.
  static const String demoEmailHint = 'admin@zylu.local';
  static const String demoPasswordHint = 'Password@123';
}
