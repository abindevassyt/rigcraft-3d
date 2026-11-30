class AppConfig {
  const AppConfig._();

  static const String appName = 'RigCraft 3D';

  /// Override via `--dart-define=API_BASE_URL=https://api.rigcraft3d.com/api/v1`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
