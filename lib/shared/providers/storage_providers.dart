import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/storage/storage_service.dart';
import '../models/scan_history.dart';
import '../models/user_settings.dart';
import '../models/trusted_domain.dart';

// Settings Notifier & Provider
class SettingsNotifier extends StateNotifier<UserSettings> {
  SettingsNotifier() : super(StorageService.getUserSettings());

  Future<void> updateSettings(UserSettings newSettings) async {
    state = newSettings;
    await StorageService.saveUserSettings(newSettings);
  }

  Future<void> toggleProtection(bool enabled) async {
    final updated = state.copyWith(protectionEnabled: enabled);
    await updateSettings(updated);
  }

  Future<void> setThemeMode(String mode) async {
    final updated = state.copyWith(themeMode: mode);
    await updateSettings(updated);
  }

  Future<void> toggleNotifications(bool enabled) async {
    final updated = state.copyWith(notificationsEnabled: enabled);
    await updateSettings(updated);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, UserSettings>((ref) {
  return SettingsNotifier();
});

// Scan History Notifier & Provider
class HistoryNotifier extends StateNotifier<List<ScanHistoryItem>> {
  HistoryNotifier() : super(StorageService.getScanHistory());

  void refresh() {
    state = StorageService.getScanHistory();
  }

  Future<void> addItem(ScanHistoryItem item) async {
    await StorageService.saveScanItem(item);
    refresh();
  }

  Future<void> deleteItem(String id) async {
    await StorageService.deleteScanItem(id);
    refresh();
  }

  Future<void> clearAll() async {
    await StorageService.clearHistory();
    refresh();
  }
}

final historyProvider = StateNotifierProvider<HistoryNotifier, List<ScanHistoryItem>>((ref) {
  return HistoryNotifier();
});

// Trusted Domains Notifier & Provider
class TrustedDomainsNotifier extends StateNotifier<List<TrustedDomain>> {
  TrustedDomainsNotifier() : super(StorageService.getTrustedDomains());

  void refresh() {
    state = StorageService.getTrustedDomains();
  }

  Future<void> addDomain(String domainName) async {
    final trimmed = domainName.toLowerCase().trim();
    if (trimmed.isEmpty) return;

    final newDomain = TrustedDomain(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      domain: trimmed,
      createdAt: DateTime.now(),
    );

    await StorageService.addTrustedDomain(newDomain);
    refresh();
  }

  Future<void> removeDomain(String id) async {
    await StorageService.removeTrustedDomain(id);
    refresh();
  }
}

final trustedDomainsProvider = StateNotifierProvider<TrustedDomainsNotifier, List<TrustedDomain>>((ref) {
  return TrustedDomainsNotifier();
});
