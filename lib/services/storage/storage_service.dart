import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../shared/models/scan_history.dart';
import '../../shared/models/user_settings.dart';
import '../../shared/models/trusted_domain.dart';

class StorageService {
  static late Box _historyBox;
  static late Box _settingsBox;
  static late Box _trustedBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    _historyBox = await Hive.openBox(AppConstants.scanHistoryBox);
    _settingsBox = await Hive.openBox(AppConstants.userSettingsBox);
    _trustedBox = await Hive.openBox(AppConstants.trustedDomainsBox);
  }

  // --- Scan History Operations ---
  static List<ScanHistoryItem> getScanHistory() {
    final List<ScanHistoryItem> list = [];
    for (var i = 0; i < _historyBox.length; i++) {
      final raw = _historyBox.getAt(i);
      if (raw != null) {
        try {
          final Map<String, dynamic> jsonMap = jsonDecode(raw as String);
          list.add(ScanHistoryItem.fromJson(jsonMap));
        } catch (_) {}
      }
    }
    // Sort descending by timestamp
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  static Future<void> saveScanItem(ScanHistoryItem item) async {
    await _historyBox.put(item.id, jsonEncode(item.toJson()));
  }

  static Future<void> deleteScanItem(String id) async {
    await _historyBox.delete(id);
  }

  static Future<void> clearHistory() async {
    await _historyBox.clear();
  }

  // --- User Settings Operations ---
  static UserSettings getUserSettings() {
    final raw = _settingsBox.get('user_settings');
    if (raw != null) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(raw as String);
        return UserSettings.fromJson(jsonMap);
      } catch (_) {}
    }
    return const UserSettings();
  }

  static Future<void> saveUserSettings(UserSettings settings) async {
    await _settingsBox.put('user_settings', jsonEncode(settings.toJson()));
  }

  // --- Trusted Domains Operations ---
  static List<TrustedDomain> getTrustedDomains() {
    final List<TrustedDomain> list = [];
    for (var i = 0; i < _trustedBox.length; i++) {
      final raw = _trustedBox.getAt(i);
      if (raw != null) {
        try {
          final Map<String, dynamic> jsonMap = jsonDecode(raw as String);
          list.add(TrustedDomain.fromJson(jsonMap));
        } catch (_) {}
      }
    }
    return list;
  }

  static Future<void> addTrustedDomain(TrustedDomain domain) async {
    await _trustedBox.put(domain.id, jsonEncode(domain.toJson()));
  }

  static Future<void> removeTrustedDomain(String id) async {
    await _trustedBox.delete(id);
  }

  static bool isDomainTrusted(String domain) {
    final trustedList = getTrustedDomains();
    final lowerDomain = domain.toLowerCase().trim();
    return trustedList.any((t) => t.domain.toLowerCase().trim() == lowerDomain);
  }
}
