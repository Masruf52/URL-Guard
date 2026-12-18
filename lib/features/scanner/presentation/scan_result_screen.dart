import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/risk_score_gauge.dart';
import '../../../core/widgets/glowing_shield.dart';
import '../../../core/widgets/cyber_button.dart';
import '../../../shared/models/security_report.dart';

class ScanResultScreen extends StatelessWidget {
  final SecurityReport report;

  const ScanResultScreen({super.key, required this.report});

  SecurityStatusType get _statusType {
    if (report.status == 'SUSPICIOUS') return SecurityStatusType.suspicious;
    if (report.status == 'DANGEROUS') return SecurityStatusType.dangerous;
    if (report.status == 'UNKNOWN') return SecurityStatusType.unknown;
    return SecurityStatusType.safe;
  }

  Color get _statusColor {
    switch (_statusType) {
      case SecurityStatusType.safe:
        return AppColors.safeGreen;
      case SecurityStatusType.suspicious:
        return AppColors.warningOrange;
      case SecurityStatusType.dangerous:
        return AppColors.dangerRed;
      case SecurityStatusType.unknown:
        return AppColors.unknownGray;
    }
  }

  Future<void> _launchTargetUrl(BuildContext context) async {
    final uri = Uri.parse(report.normalizedUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch external web browser.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching link: $e')),
        );
      }
    }
  }

  void _showWarningDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: AppColors.dangerRed, size: 28),
            SizedBox(width: 8),
            Text('Security Warning', style: TextStyle(color: AppColors.primaryText)),
          ],
        ),
        content: Text(
          'This link has been flagged as ${report.status} with a risk score of ${report.riskScore}/100. '
          'Proceeding to this website may expose your device or credentials to risk.',
          style: const TextStyle(color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCEL (STAY SAFE)', style: TextStyle(color: AppColors.safeGreen)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () {
              Navigator.of(ctx).pop();
              _launchTargetUrl(context);
            },
            child: const Text('PROCEED ANYWAY', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Security Report'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Top Shield Banner & Status Title
            Center(
              child: Column(
                children: [
                  GlowingShield(
                    status: _statusType,
                    size: 110,
                    animate: _statusType != SecurityStatusType.safe,
                  ),
                  const SizedBox(height: 16),
                  StatusBadge(status: _statusType),
                  const SizedBox(height: 12),
                  Text(
                    report.normalizedUrl,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryText,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scanned at: ${report.scannedAt.toString().split('.')[0]}',
                    style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Risk Score Gauge & Summary Card
            CustomCard(
              borderColor: _statusColor.withOpacity(0.4),
              child: Row(
                children: [
                  RiskScoreGauge(score: report.riskScore, radius: 55),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.status == 'SAFE'
                              ? 'No Known Security Threats Detected'
                              : 'Potential Threats Identified',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _statusColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Provider: ${report.providerInfo}',
                          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                        if (report.isTrustedDomain) ...[
                          const SizedBox(height: 4),
                          const Text(
                            '✓ User Trusted Domain List Match',
                            style: TextStyle(fontSize: 11, color: AppColors.safeGreen, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            if (_statusType == SecurityStatusType.safe) ...[
              CyberButton(
                text: 'OPEN WEBSITE SAFELY',
                icon: Icons.open_in_browser_rounded,
                color: AppColors.safeGreen,
                onPressed: () => _launchTargetUrl(context),
              ),
            ] else ...[
              CyberButton(
                text: 'RETURN TO SAFETY',
                icon: Icons.arrow_back_rounded,
                color: AppColors.safeGreen,
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 12),
              CyberButton(
                text: 'PROCEED WITH CAUTION',
                isSecondary: true,
                onPressed: () => _showWarningDialog(context),
              ),
            ],
            const SizedBox(height: 24),

            // Threat Details Section (if any detected)
            if (report.threats.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Detected Risk Indicators (${report.threats.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                ),
              ),
              const SizedBox(height: 8),
              ...report.threats.map((t) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CustomCard(
                      borderColor: AppColors.dangerRed.withOpacity(0.5),
                      backgroundColor: AppColors.dangerRedGlow,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.dangerRed, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '[${t.severity}] ${t.title}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t.explanation,
                                  style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 16),
            ],

            // Individual Check Results Breakdown
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Security Check Details (${report.checks.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
              ),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: report.checks.length,
              itemBuilder: (context, index) {
                final check = report.checks[index];
                IconData checkIcon = Icons.check_circle_outline_rounded;
                Color checkColor = AppColors.safeGreen;

                if (check.status == 'warning') {
                  checkIcon = Icons.warning_amber_rounded;
                  checkColor = AppColors.warningOrange;
                } else if (check.status == 'danger') {
                  checkIcon = Icons.gpp_bad_rounded;
                  checkColor = AppColors.dangerRed;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CustomCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(checkIcon, color: checkColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                check.checkName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                check.description,
                                style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                              ),
                            ],
                          ),
                        ),
                        if (check.riskPoints > 0)
                          Text(
                            '+${check.riskPoints} pts',
                            style: TextStyle(
                              color: checkColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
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
