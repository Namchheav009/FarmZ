import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';
import '../../core/auth/token_storage.dart';

class AuthRepository {
  AuthRepository(this.client, this.tokens);
  final ApiClient client;
  final TokenStorage tokens;
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await client.dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    await tokens.save(
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
    );
    return data;
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String role,
  ) async {
    final response = await client.dio.post(
      '/auth/register',
      data: {'email': email, 'password': password, 'role': role},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> logout() async {
    final refresh = await tokens.refreshToken();
    if (refresh != null) {
      try {
        await client.dio.post('/auth/logout', data: {'refreshToken': refresh});
      } on DioException {
        /* local token cleanup still completes logout */
      }
    }
    await tokens.clear();
  }
}
