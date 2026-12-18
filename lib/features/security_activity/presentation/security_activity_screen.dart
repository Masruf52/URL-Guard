import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../shared/providers/storage_providers.dart';

class SecurityActivityScreen extends ConsumerWidget {
  const SecurityActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);

    final total = history.length;
    final safeCount = history.where((h) => h.report.status == 'SAFE').length;
    final suspiciousCount = history.where((h) => h.report.status == 'SUSPICIOUS').length;
    final dangerousCount = history.where((h) => h.report.status == 'DANGEROUS').length;

    final safeRatio = total > 0 ? safeCount / total : 0.0;
    final suspiciousRatio = total > 0 ? suspiciousCount / total : 0.0;
    final dangerousRatio = total > 0 ? dangerousCount / total : 0.0;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Security Activity Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Threat Distribution Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 12),

            // Distribution Card
            CustomCard(
              child: Column(
                children: [
                  _DistributionRow(
                    label: 'Safe Links Verified',
                    count: safeCount,
                    ratio: safeRatio,
                    color: AppColors.safeGreen,
                  ),
                  const SizedBox(height: 16),
                  _DistributionRow(
                    label: 'Suspicious Links Flagged',
                    count: suspiciousCount,
                    ratio: suspiciousRatio,
                    color: AppColors.warningOrange,
                  ),
                  const SizedBox(height: 16),
                  _DistributionRow(
                    label: 'Dangerous Malicious Blocked',
                    count: dangerousCount,
                    ratio: dangerousRatio,
                    color: AppColors.dangerRed,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Top Detected Threat Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 12),

            CustomCard(
              child: Column(
                children: const [
                  _ThreatCategoryTile(
                    title: 'Phishing Credential Traps',
                    subtitle: 'Fake login pages & typosquatting attempts',
                    icon: Icons.phishing_rounded,
                    color: AppColors.warningOrange,
                  ),
                  Divider(color: AppColors.cardBorder),
                  _ThreatCategoryTile(
                    title: 'Malware Payloads',
                    subtitle: 'Executable file downloads & malicious scripts',
                    icon: Icons.bug_report_rounded,
                    color: AppColors.dangerRed,
                  ),
                  Divider(color: AppColors.cardBorder),
                  _ThreatCategoryTile(
                    title: 'Raw IP Address Host URLs',
                    subtitle: 'Unregistered host IP address targets',
                    icon: Icons.dns_rounded,
                    color: AppColors.dangerRed,
                  ),
                  Divider(color: AppColors.cardBorder),
                  _ThreatCategoryTile(
                    title: 'Homograph Domain Spoofing',
                    subtitle: 'Lookalike character Punycode brand traps',
                    icon: Icons.gpp_maybe_rounded,
                    color: AppColors.accentCyan,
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

class _DistributionRow extends StatelessWidget {
  final String label;
  final int count;
  final double ratio;
  final Color color;

  const _DistributionRow({
    required this.label,
    required this.count,
    required this.ratio,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.primaryText, fontSize: 13, fontWeight: FontWeight.bold)),
            Text('$count (${(ratio * 100).toStringAsFixed(0)}%)', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        LinearPercentIndicator(
          lineHeight: 8.0,
          percent: ratio.clamp(0.0, 1.0),
          backgroundColor: AppColors.inputBackground,
          progressColor: color,
          barRadius: const Radius.circular(4),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

class _ThreatCategoryTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _ThreatCategoryTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryText)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
