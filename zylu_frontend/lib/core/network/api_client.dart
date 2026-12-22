import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../security/secure_token_store.dart';
import 'api_error.dart';

/// Configured Dio HTTP client with bearer-token injection and typed errors.
class ApiClient {
  ApiClient({
    required this._tokenStore,
    Dio? dio,
    String? baseUrl,
    this._onUnauthorized,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
               connectTimeout: AppConfig.connectTimeout,
               receiveTimeout: AppConfig.receiveTimeout,
               sendTimeout: AppConfig.sendTimeout,
               headers: const <String, Object>{
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStore.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            _onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStore _tokenStore;
  final void Function()? _onUnauthorized;
  final Dio _dio;

  Dio get raw => _dio;

  static ApiException mapDioError(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;
    final retryAfter = response?.headers.value('retry-after');

    var message = error.message ?? 'Network request failed';
    final fieldErrors = <String, String>{};

    if (data is Map<String, dynamic>) {
      final serverMessage = data['message'];
      if (serverMessage is String && serverMessage.isNotEmpty) {
        message = serverMessage;
      }
      final rawErrors = data['errors'];
      if (rawErrors is Map<String, dynamic>) {
        rawErrors.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            fieldErrors[key] = value.first.toString();
          } else if (value != null) {
            fieldErrors[key] = value.toString();
          }
        });
      }
    }

    return ApiException.fromStatusCode(
      statusCode: statusCode,
      message: message,
      retryAfterHeader: retryAfter,
      fieldErrors: fieldErrors,
    );
  }
}
