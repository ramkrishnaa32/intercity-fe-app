/// API configuration.
///
/// Override at build/run time with `--dart-define=API_BASE_URL=...`.
///
/// Defaults assume the backend is on localhost:8000 (Flutter web + macOS
/// can both reach that). For Android emulator use `http://10.0.2.2:8000`.
/// For a physical device on the same LAN, use the dev machine's IP.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
