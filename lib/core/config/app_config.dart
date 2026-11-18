/// Build-time settings. The app always uses the backend API.
///
/// Default (Chrome / desktop, backend on the same computer):
///   flutter run -d chrome
/// Android emulator (10.0.2.2 = your computer's localhost):
///   flutter run --dart-define=API_URL=http://10.0.2.2:3000
/// Real phone or production (use your deployed HTTPS URL):
///   flutter run --dart-define=API_URL=https://your-api.example.com
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://app-dev-pink-zeta.vercel.app',
  );
}
