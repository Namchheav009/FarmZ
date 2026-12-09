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
      defaultValue: 'DEMO',
    );
    const baseUrl = String.fromEnvironment('MOBILE_API_BASE_URL');
    if (mode.toUpperCase() == 'LIVE' && baseUrl.isNotEmpty) {
      return AppConfig(mode: AppMode.live, baseUrl: baseUrl);
    }
    return demo;
  }

  static AppConfig live({String? baseUrl}) => AppConfig(
    mode: AppMode.live,
    baseUrl:
        baseUrl ??
        const String.fromEnvironment(
          'MOBILE_API_BASE_URL',
          defaultValue: 'http://localhost:8080/api/v1',
        ),
  );
}
