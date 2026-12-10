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
    await _saveMobileSession(data);
    return data;
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String role, {
    required String fullName,
    String? dateOfBirth,
    String? sex,
  }) async {
    final response = await client.dio.post(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        'role': role,
        'fullName': fullName,
        'dateOfBirth': ?dateOfBirth,
        'sex': ?sex,
      },
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    await _saveMobileSession(data);
    return data;
  }

  Future<void> _saveMobileSession(Map<String, dynamic> data) async {
    final role = data['role'];
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    if ((role != 'FARMER' && role != 'BUYER') ||
        access is! String ||
        access.isEmpty ||
        refresh is! String ||
        refresh.isEmpty) {
      throw const FormatException(
        'A valid farmer or buyer session is required.',
      );
    }
    await tokens.save(access: access, refresh: refresh);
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
