import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/core/network/api_client.dart';
import 'package:zylu_frontend/core/network/api_error.dart';

import '../helpers/test_fixtures.dart';

void main() {
  test('classifies status codes and Retry-After header accurately', () {
    expect(
      ApiException.fromStatusCode(
        statusCode: null,
        message: 'timeout',
      ).isRetryable,
      isTrue,
    );
    expect(
      ApiException.fromStatusCode(statusCode: 503, message: 'down').isRetryable,
      isTrue,
    );
    final rateLimit = ApiException.fromStatusCode(
      statusCode: 429,
      message: 'slow',
      retryAfterHeader: '12',
    );
    expect(rateLimit.isRetryable, isTrue);
    expect(rateLimit.retryAfter, const Duration(seconds: 12));
    expect(
      ApiException.fromStatusCode(statusCode: 401, message: 'unauth').kind,
      ApiErrorKind.unauthorized,
    );
    expect(
      ApiException.fromStatusCode(statusCode: 409, message: 'conflict').kind,
      ApiErrorKind.conflict,
    );
    final validation = ApiException.fromStatusCode(
      statusCode: 422,
      message: 'invalid',
      fieldErrors: const <String, String>{'email': 'taken'},
    );
    expect(validation.kind, ApiErrorKind.validation);
    expect(validation.fieldErrors['email'], 'taken');
    expect(
      ApiException.fromStatusCode(statusCode: 404, message: 'missing').kind,
      ApiErrorKind.nonRetryable,
    );
    expect(validation.toString(), contains('422'));
  });

  test(
    'ApiClient injects bearer token and triggers onUnauthorized on 401',
    () async {
      var unauthorizedCalled = false;
      String? capturedAuth;
      final tokenStore = InMemoryTokenStore()..token = 'secret-token';
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local/api/v1'))
        ..httpClientAdapter = FakeHttpClientAdapter((options) async {
          capturedAuth = options.headers['Authorization'] as String?;
          return FakeHttpClientAdapter.jsonBody(
            <String, dynamic>{
              'message': 'Validation failed',
              'errors': <String, dynamic>{
                'email': <String>['Already taken'],
                'code': 'Bad code',
              },
            },
            statusCode: 401,
            headers: <String, List<String>>{
              'retry-after': <String>['5'],
            },
          );
        });

      final client = ApiClient(
        tokenStore: tokenStore,
        dio: dio,
        onUnauthorized: () => unauthorizedCalled = true,
      );

      try {
        await client.raw.get<Map<String, dynamic>>('/employees');
        fail('Expected DioException');
      } on DioException catch (error) {
        final mapped = ApiClient.mapDioError(error);
        expect(capturedAuth, 'Bearer secret-token');
        expect(unauthorizedCalled, isTrue);
        expect(mapped.kind, ApiErrorKind.unauthorized);
        expect(mapped.message, 'Validation failed');
      }
    },
  );
}
