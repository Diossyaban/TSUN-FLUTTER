/// Build-time configuration.
abstract final class AppConfig {
  /// Thin JSON API base (§6.2, option B).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://tsunapp.talisman.co.id/api',
  );

  /// When true the app runs against an in-memory dataset that mirrors the
  /// tables documented in §7.1, so the UI is fully explorable before the PHP
  /// endpoints are deployed.
  ///
  /// Demo mode authenticates **per account**: the e-mail that logs in decides
  /// the identity, activities and attendance rows. Master data that only exists
  /// in the real tables (employee id, division, approval hierarchy) stays empty
  /// instead of being invented.
  ///
  /// Set `--dart-define=DEMO_MODE=false` to use the real API.
  static const bool demoMode = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: true,
  );

  /// Office geofence centre (§4.5).
  static const double officeLat = -6.227920089300436;
  static const double officeLng = 106.80623240543774;
  static const double geofenceMeters = 100;

  static const String appVersion = 'Version 1.0';
  static const String company = 'PT. Talisman Insurance Brokers';
  static const String copilotLink = 'https://short.talisman.co.id/TeRA';
}
