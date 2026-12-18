class AppConstants {
  AppConstants._();

  static const String appName = 'URLGuard';
  static const String appTagline = 'Browse Smart. Stay Protected.';
  static const String appVersion = '1.0.0';

  // Default Backend API endpoint (Node.js Express Server)
  static const String defaultBackendUrl = 'http://10.0.2.2:3000/api/v1'; // Android emulator localhost
  static const String liveBackendUrl = 'https://urlguard-api.example.com/api/v1';

  // Risk Score Thresholds
  static const int lowRiskMax = 24;
  static const int moderateRiskMax = 49;
  static const int highRiskMax = 74;
  static const int criticalRiskMax = 100;

  // Local Storage Box Keys
  static const String scanHistoryBox = 'scan_history_box';
  static const String userSettingsBox = 'user_settings_box';
  static const String trustedDomainsBox = 'trusted_domains_box';
}
