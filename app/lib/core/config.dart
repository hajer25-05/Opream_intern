/// App-wide configuration.
///
/// Override the backend at build/run time:
///   flutter run --dart-define=API_BASE_URL=https://my-host.example.com
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://shredder-oak-lair.ngrok-free.dev',
  );

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
