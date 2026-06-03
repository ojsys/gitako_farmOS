import 'dart:io' show Platform;

/// Compile-time + runtime config.
///
/// Base URL resolution order:
///   1. `--dart-define=API_BASE_URL=...` (always wins — use for a physical
///      device or staging/prod, e.g. `http://192.168.1.20:8000`).
///   2. A platform-aware default for local dev against the Docker backend:
///        - Android emulator → http://10.0.2.2:8000  (the emulator's alias for
///          the host machine; localhost there is the emulator itself)
///        - iOS simulator / macOS → http://localhost:8000  (shares the host network)
///
/// Find your Mac's LAN IP for a physical device with: `ipconfig getifaddr en0`.
class AppConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    return 'http://localhost:8000'; // iOS simulator, macOS, etc.
  }

  static const appName = 'Gitako';
  static const appVersion = '0.1.0';
}
