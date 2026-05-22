/// Compile-time + runtime config.
///
/// Override at run time via `flutter run --dart-define=API_BASE_URL=...`.
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // 10.0.2.2 hits the host machine from the Android emulator.
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const appName = 'Gitako';
  static const appVersion = '0.1.0';
}
