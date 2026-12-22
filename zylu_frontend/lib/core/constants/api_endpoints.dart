/// Versioned REST endpoint paths relative to [AppConfig.apiBaseUrl].
class ApiEndpoints {
  ApiEndpoints._();

  static const String health = '/health';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  static const String employees = '/employees';
  static const String employeeStats = '/employees/stats';

  static String employeeById(String id) => '/employees/$id';
  static String restoreEmployee(String id) => '/employees/$id/restore';
  static String forceDeleteEmployee(String id) => '/employees/$id/force';
}
