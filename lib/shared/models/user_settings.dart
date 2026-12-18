class UserSettings {
  final bool protectionEnabled;
  final bool notificationsEnabled;
  final String themeMode; // 'system', 'dark', 'light'
  final bool scanHistoryEnabled;
  final bool autoScanClipboard;
  final String preferredBackendUrl;

  const UserSettings({
    this.protectionEnabled = true,
    this.notificationsEnabled = true,
    this.themeMode = 'dark',
    this.scanHistoryEnabled = true,
    this.autoScanClipboard = false,
    this.preferredBackendUrl = 'http://10.0.2.2:3000/api/v1',
  });

  UserSettings copyWith({
    bool? protectionEnabled,
    bool? notificationsEnabled,
    String? themeMode,
    bool? scanHistoryEnabled,
    bool? autoScanClipboard,
    String? preferredBackendUrl,
  }) {
    return UserSettings(
      protectionEnabled: protectionEnabled ?? this.protectionEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      themeMode: themeMode ?? this.themeMode,
      scanHistoryEnabled: scanHistoryEnabled ?? this.scanHistoryEnabled,
      autoScanClipboard: autoScanClipboard ?? this.autoScanClipboard,
      preferredBackendUrl: preferredBackendUrl ?? this.preferredBackendUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'protectionEnabled': protectionEnabled,
        'notificationsEnabled': notificationsEnabled,
        'themeMode': themeMode,
        'scanHistoryEnabled': scanHistoryEnabled,
        'autoScanClipboard': autoScanClipboard,
        'preferredBackendUrl': preferredBackendUrl,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
        protectionEnabled: json['protectionEnabled'] as bool? ?? true,
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        themeMode: json['themeMode'] as String? ?? 'dark',
        scanHistoryEnabled: json['scanHistoryEnabled'] as bool? ?? true,
        autoScanClipboard: json['autoScanClipboard'] as bool? ?? false,
        preferredBackendUrl: json['preferredBackendUrl'] as String? ?? 'http://10.0.2.2:3000/api/v1',
      );
}
