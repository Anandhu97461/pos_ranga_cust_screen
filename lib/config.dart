/// Application-wide constants for the POS Customer Display Agent.
class AppConfig {
  AppConfig._();

  /// The port the local HTTP API server listens on.
  static const int serverPort = 4589;

  /// Application name used for logging and registry entries.
  static const String appName = 'PosCustomerDisplayAgent';

  /// Application version reported via /ping.
  static const String appVersion = '1.0.0';

  /// Health-check interval in seconds.
  static const int healthCheckIntervalSeconds = 5;

  /// Default customer display URL (used as fallback if no URL is provided).
  static const String defaultCustomerUrl =
      'https://relaxplzz.in/POS-RANGA/relaxplzz/pos/customer-screen';
}
