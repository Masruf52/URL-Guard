import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/url_utils.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/cyber_button.dart';
import '../../../shared/providers/storage_providers.dart';
import '../../../shared/models/scan_history.dart';
import '../../scanner/presentation/scan_result_screen.dart';
import '../../qr_scanner/presentation/qr_scanner_screen.dart';
import '../../security_activity/presentation/security_activity_screen.dart';
import '../../trusted_domains/presentation/trusted_domains_screen.dart';
import '../../../services/url_analysis/security_engine.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final TextEditingController _urlController = TextEditingController();
  bool _isScanning = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null && data.text!.isNotEmpty) {
      setState(() {
        _urlController.text = data.text!.trim();
      });
    }
  }

  Future<void> _handleQuickScan() async {
    final input = _urlController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter or paste a valid URL to scan.')),
      );
      return;
    }

    if (!UrlUtils.isValidUrl(input)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid URL format. Please enter a valid website link.')),
      );
      return;
    }

    setState(() => _isScanning = true);

    final engine = SecurityEngine();
    final report = await engine.performScan(input);

    // Save to history
    final historyItem = ScanHistoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      report: report,
      timestamp: DateTime.now(),
    );
    await ref.read(historyProvider.notifier).addItem(historyItem);

    if (mounted) {
      setState(() => _isScanning = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ScanResultScreen(report: report),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final history = ref.watch(historyProvider);

    final totalScanned = history.length;
    final threatsDetected = history.where((h) => h.report.status == 'DANGEROUS' || h.report.status == 'SUSPICIOUS').length;
    final safeCount = history.where((h) => h.report.status == 'SAFE').length;
    final lastScan = history.isNotEmpty ? history.first : null;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.shield_rounded, color: AppColors.accentCyan, size: 24),
            const SizedBox(width: 8),
            Text(
              AppConstants.appName,
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined, color: AppColors.accentCyan),
            tooltip: 'Security Analytics',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SecurityActivityScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.verified_outlined, color: AppColors.safeGreen),
            tooltip: 'Trusted Domains',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const TrustedDomainsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Protection Status Banner Card
            CustomCard(
              backgroundColor: settings.protectionEnabled ? AppColors.cardBackground : AppColors.secondaryBackground,
              borderColor: settings.protectionEnabled ? AppColors.safeGreen.withOpacity(0.4) : AppColors.cardBorder,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: settings.protectionEnabled ? AppColors.safeGreenGlow : AppColors.unknownGrayGlow,
                    ),
                    child: Icon(
                      settings.protectionEnabled ? Icons.verified_user_rounded : Icons.shield_outlined,
                      color: settings.protectionEnabled ? AppColors.safeGreen : AppColors.unknownGray,
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              settings.protectionEnabled ? 'Protection Active' : 'Protection Disabled',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const Spacer(),
                            Switch(
                              value: settings.protectionEnabled,
                              activeThumbColor: AppColors.safeGreen,
                              onChanged: (val) {
                                ref.read(settingsProvider.notifier).toggleProtection(val);
                              },
                            ),
                          ],
                        ),
                        Text(
                          settings.protectionEnabled
                              ? 'URLGuard is monitoring links and preventing phishing attempts.'
                              : 'Enable link protection for real-time security scanning.',
                          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                        if (lastScan != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Last scan: ${lastScan.report.normalizedUrl}',
                            style: const TextStyle(fontSize: 11, color: AppColors.accentCyan),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Quick Scanner Card
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.radar_rounded, color: AppColors.accentCyan, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Quick Link Scanner',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.accentBlue, size: 22),
                        tooltip: 'Scan QR Code',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const QrScannerScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlController,
                    decoration: InputDecoration(
                      hintText: 'Paste or type URL (e.g. https://example.com)',
                      prefixIcon: const Icon(Icons.link_rounded, color: AppColors.secondaryText),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.content_paste_rounded, color: AppColors.accentCyan),
                        onPressed: _pasteFromClipboard,
                        tooltip: 'Paste from clipboard',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  CyberButton(
                    text: 'SCAN LINK NOW',
                    icon: Icons.shield_outlined,
                    isLoading: _isScanning,
                    onPressed: _handleQuickScan,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Stats Overview Cards
            const Text(
              'Security Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Total Scanned',
                    value: '$totalScanned',
                    icon: Icons.search_rounded,
                    color: AppColors.accentCyan,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Threats Blocked',
                    value: '$threatsDetected',
                    icon: Icons.block_rounded,
                    color: AppColors.dangerRed,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: 'Safe Links',
                    value: '$safeCount',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.safeGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Activity Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Scan History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                ),
                if (history.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      // Navigate to Scanner tab via MainShell
                    },
                    child: const Text('View All', style: TextStyle(color: AppColors.accentCyan)),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            if (history.isEmpty)
              CustomCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: const [
                        Icon(Icons.history_rounded, size: 48, color: AppColors.mutedText),
                        SizedBox(height: 12),
                        Text(
                          'No recent scans yet',
                          style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Scan a web link above or share links into URLGuard.',
                          style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: history.length > 5 ? 5 : history.length,
                itemBuilder: (context, index) {
                  final item = history[index];
                  final report = item.report;

                  SecurityStatusType statusType = SecurityStatusType.safe;
                  if (report.status == 'SUSPICIOUS') statusType = SecurityStatusType.suspicious;
                  if (report.status == 'DANGEROUS') statusType = SecurityStatusType.dangerous;
                  if (report.status == 'UNKNOWN') statusType = SecurityStatusType.unknown;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: CustomCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ScanResultScreen(report: report),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  report.normalizedUrl,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppColors.primaryText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Risk Score: ${report.riskScore}/100 • ${report.providerInfo}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          StatusBadge(status: statusType, compact: true),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
