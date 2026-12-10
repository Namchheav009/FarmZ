import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../auth/token_storage.dart';

class ApiClient {
  ApiClient({required this.config, TokenStorage? tokenStorage})
    : _tokens = tokenStorage ?? TokenStorage() {
    if (config.isDemo) return;
    _dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.accessToken();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode != 401 ||
              error.requestOptions.path.startsWith('/auth/') ||
              error.requestOptions.extra['farmzRetried'] == true) {
            return handler.next(error);
          }
          final refresh = await _tokens.refreshToken();
          if (refresh == null) return handler.next(error);
          try {
            final response = await Dio(BaseOptions(baseUrl: config.baseUrl))
                .post('/auth/refresh', data: {'refreshToken': refresh});
            await _tokens.save(
              access: response.data['accessToken'] as String,
              refresh: response.data['refreshToken'] as String,
            );
            final retry = await _dio.fetch(
              error.requestOptions.copyWith(
                extra: {...error.requestOptions.extra, 'farmzRetried': true},
                headers: {
                  ...error.requestOptions.headers,
                  'Authorization': 'Bearer ${response.data['accessToken']}',
                },
              ),
            );
            handler.resolve(retry);
          } catch (_) {
            await _tokens.clear();
            handler.next(error);
          }
        },
      ),
    );
  }
  final AppConfig config;
  final TokenStorage _tokens;
  late final Dio _dio;
  Dio get dio {
    if (config.isDemo) {
      throw StateError('DEMO mode does not use the live API client');
    }
    return _dio;
  }
}
