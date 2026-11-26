/// Compile-time values passed with `--dart-define` or
/// `--dart-define-from-file=config/config.<flavor>.json`.
abstract final class Env {
  static const flavor = String.fromEnvironment('FLAVOR');
  static const isDevelopment = flavor == 'development';

  static const api = ApiEnv._();
  static const logging = LoggingEnv._();
  static const analytics = AnalyticsEnv._();
  static const crashlytics = CrashlyticsEnv._();
}

final class ApiEnv {
  const ApiEnv._();

  String get url => const String.fromEnvironment('API_URL');
}

final class LoggingEnv {
  const LoggingEnv._();

  bool get enabled => const bool.fromEnvironment('ENABLE_LOGGING');
}

final class AnalyticsEnv {
  const AnalyticsEnv._();

  bool get enabled => const bool.fromEnvironment('ENABLE_ANALYTICS');
  String get apiKey => const String.fromEnvironment('ANALYTICS_API_KEY');
}

final class CrashlyticsEnv {
  const CrashlyticsEnv._();

  bool get enabled => const bool.fromEnvironment('ENABLE_CRASHLYTICS');
}
