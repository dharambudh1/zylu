/// Classification of API and network failures to drive smart retry behavior.
enum ApiErrorKind {
  /// Transient network / timeout / 408 / 429 / 5xx — safe to backoff & retry.
  retryable,

  /// HTTP 401 — pause queue without discarding local mutations.
  unauthorized,

  /// HTTP 409 — stale conflict; trigger LWW pull-and-merge.
  conflict,

  /// HTTP 422 — server validation error; do NOT loop retries.
  validation,

  /// HTTP 400 / 403 / 404 or unexpected client error.
  nonRetryable,
}

/// Structured exception thrown by remote datasources.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.retryAfter,
    this.fieldErrors = const <String, String>{},
  });

  final ApiErrorKind kind;
  final String message;
  final int? statusCode;
  final Duration? retryAfter;
  final Map<String, String> fieldErrors;

  bool get isRetryable => kind == ApiErrorKind.retryable;

  static ApiException fromStatusCode({
    required int? statusCode,
    required String message,
    String? retryAfterHeader,
    Map<String, String> fieldErrors = const <String, String>{},
  }) {
    final retryAfterSeconds = retryAfterHeader == null
        ? null
        : int.tryParse(retryAfterHeader.trim());
    final retryAfter = retryAfterSeconds != null && retryAfterSeconds > 0
        ? Duration(seconds: retryAfterSeconds)
        : null;

    if (statusCode == null ||
        statusCode == 408 ||
        statusCode == 429 ||
        statusCode >= 500) {
      return ApiException(
        kind: ApiErrorKind.retryable,
        message: message,
        statusCode: statusCode,
        retryAfter: retryAfter,
      );
    }
    if (statusCode == 401) {
      return ApiException(
        kind: ApiErrorKind.unauthorized,
        message: message,
        statusCode: statusCode,
      );
    }
    if (statusCode == 409) {
      return ApiException(
        kind: ApiErrorKind.conflict,
        message: message,
        statusCode: statusCode,
      );
    }
    if (statusCode == 422) {
      return ApiException(
        kind: ApiErrorKind.validation,
        message: message,
        statusCode: statusCode,
        fieldErrors: fieldErrors,
      );
    }
    return ApiException(
      kind: ApiErrorKind.nonRetryable,
      message: message,
      statusCode: statusCode,
    );
  }

  @override
  String toString() => 'ApiException($kind, $statusCode): $message';
}
