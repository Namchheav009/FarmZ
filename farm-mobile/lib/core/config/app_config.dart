import 'package:flutter/foundation.dart';

enum AppMode { demo, live }

class AppConfig {
  const AppConfig({required this.mode, required this.baseUrl});
  final AppMode mode;
  final String baseUrl;
  bool get isDemo => mode == AppMode.demo;
  static const demo = AppConfig(mode: AppMode.demo, baseUrl: '');

  static AppConfig fromEnvironment() {
    const mode = String.fromEnvironment(
      'MOBILE_APP_MODE',
      defaultValue: 'LIVE',
    );
    return mode.toUpperCase() == 'DEMO' ? demo : live();
  }

  static AppConfig live({String? baseUrl}) {
    const configuredUrl = String.fromEnvironment('MOBILE_API_BASE_URL');
    final url = baseUrl ?? configuredUrl.trim();
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return AppConfig(
      mode: AppMode.live,
      baseUrl: url.isEmpty ? 'http://$host:8080/api/v1' : url,
    );
  }
}
