import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../shared/providers/storage_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Settings & Privacy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Security & Protection',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Real-Time Link Protection', style: TextStyle(color: AppColors.primaryText, fontSize: 14)),
                    subtitle: const Text('Scan links automatically when shared into URLGuard', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                    value: settings.protectionEnabled,
                    activeThumbColor: AppColors.safeGreen,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).toggleProtection(val);
                    },
                  ),
                  const Divider(color: AppColors.cardBorder, height: 1),
                  SwitchListTile(
                    title: const Text('Security Alerts & Notifications', style: TextStyle(color: AppColors.primaryText, fontSize: 14)),
                    subtitle: const Text('Show immediate notification alerts for high risk links', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                    value: settings.notificationsEnabled,
                    activeThumbColor: AppColors.safeGreen,
                    onChanged: (val) {
                      ref.read(settingsProvider.notifier).toggleNotifications(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Appearance',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('Cyber Dark Theme (Recommended)', style: TextStyle(color: AppColors.primaryText, fontSize: 14)),
                    value: 'dark',
                    groupValue: settings.themeMode,
                    activeColor: AppColors.accentCyan,
                    onChanged: (val) {
                      if (val != null) ref.read(settingsProvider.notifier).setThemeMode(val);
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Light Theme', style: TextStyle(color: AppColors.primaryText, fontSize: 14)),
                    value: 'light',
                    groupValue: settings.themeMode,
                    activeColor: AppColors.accentCyan,
                    onChanged: (val) {
                      if (val != null) ref.read(settingsProvider.notifier).setThemeMode(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Privacy & Storage',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: AppColors.dangerRed),
                    title: const Text('Clear Local Scan History', style: TextStyle(color: AppColors.primaryText, fontSize: 14)),
                    subtitle: const Text('Wipe all stored link inspection history from device', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                    onTap: () {
                      ref.read(historyProvider.notifier).clearAll();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Local scan history cleared successfully.')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'About URLGuard',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    AppConstants.appName,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                  ),
                  SizedBox(height: 4),
                  Text('Version ${AppConstants.appVersion}', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                  SizedBox(height: 12),
                  Text(
                    'URLGuard is an intelligent URL security application designed to protect mobile users against phishing, malware, disguised domains, and online web threats.',
                    style: TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
