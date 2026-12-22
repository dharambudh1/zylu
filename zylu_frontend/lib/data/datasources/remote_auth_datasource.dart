import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/auth_user_model.dart';

/// Auth login response pairing Sanctum bearer token with user metadata.
typedef LoginResponse = ({String token, AuthUserModel user});

class RemoteAuthDataSource {
  const RemoteAuthDataSource(this._client);

  final ApiClient _client;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.raw.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: <String, dynamic>{'email': email.trim(), 'password': password},
      );
      final body = response.data!;
      final token = body['token']! as String;
      final user = AuthUserModel.fromJson(
        body['user']! as Map<String, dynamic>,
      );
      return (token: token, user: user);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<void> logout() async {
    try {
      await _client.raw.post<void>(ApiEndpoints.logout);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }
}
