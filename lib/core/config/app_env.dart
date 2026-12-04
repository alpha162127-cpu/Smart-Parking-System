/// Environment configuration injected at build/run time via `--dart-define`.
///
/// Secrets and API keys must never be hardcoded here.
class AppEnv {
  const AppEnv._();

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  static const String currencySymbol = String.fromEnvironment(
    'CURRENCY_SYMBOL',
    defaultValue: '₹',
  );

  static const bool enableDesktopPreviewFrame = bool.fromEnvironment(
    'ENABLE_PREVIEW_FRAME',
    defaultValue: true,
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
