import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/cyber_button.dart';
import '../../../shared/providers/storage_providers.dart';

class TrustedDomainsScreen extends ConsumerStatefulWidget {
  const TrustedDomainsScreen({super.key});

  @override
  ConsumerState<TrustedDomainsScreen> createState() => _TrustedDomainsScreenState();
}

class _TrustedDomainsScreenState extends ConsumerState<TrustedDomainsScreen> {
  final TextEditingController _domainController = TextEditingController();

  @override
  void dispose() {
    _domainController.dispose();
    super.dispose();
  }

  void _showAddDomainDialog() {
    _domainController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Add Trusted Domain', style: TextStyle(color: AppColors.primaryText)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter domain name (e.g. internal.mycompany.com)',
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _domainController,
              decoration: const InputDecoration(
                hintText: 'mycompany.com',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCEL', style: TextStyle(color: AppColors.secondaryText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCyan),
            onPressed: () {
              final text = _domainController.text.trim();
              if (text.isNotEmpty) {
                ref.read(trustedDomainsProvider.notifier).addDomain(text);
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('ADD DOMAIN', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trustedList = ref.watch(trustedDomainsProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('Trusted Websites Allowlist'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rule Disclaimer Notice Card
            CustomCard(
              borderColor: AppColors.safeGreen.withOpacity(0.5),
              backgroundColor: AppColors.safeGreenGlow,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.shield_rounded, color: AppColors.safeGreen, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Trusted status applies a risk score discount for minor heuristic warnings on internal sites. '
                      'Trusted status NEVER overrides verified malware or phishing threat intelligence matches.',
                      style: TextStyle(fontSize: 12, color: AppColors.primaryText, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trusted Domains (${trustedList.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.accentCyan, size: 26),
                  onPressed: _showAddDomainDialog,
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (trustedList.isEmpty)
              CustomCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: const [
                        Icon(Icons.verified_outlined, size: 48, color: AppColors.mutedText),
                        SizedBox(height: 12),
                        Text(
                          'No trusted domains added',
                          style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add trusted internal or company domains to bypass minor heuristic warnings.',
                          style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                          textAlign: TextAlign.center,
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
                itemCount: trustedList.length,
                itemBuilder: (context, index) {
                  final item = trustedList[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: CustomCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.safeGreen, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.domain,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.dangerRed, size: 20),
                            onPressed: () {
                              ref.read(trustedDomainsProvider.notifier).removeDomain(item.id);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            CyberButton(
              text: 'ADD NEW TRUSTED DOMAIN',
              icon: Icons.add_rounded,
              onPressed: _showAddDomainDialog,
            ),
          ],
        ),
      ),
    );
  }
}
