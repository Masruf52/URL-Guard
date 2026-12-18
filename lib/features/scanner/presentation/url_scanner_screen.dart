import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/url_utils.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/cyber_button.dart';
import '../../../core/widgets/glowing_shield.dart';
import '../../../shared/models/scan_history.dart';
import '../../../shared/providers/storage_providers.dart';
import '../../../services/url_analysis/security_engine.dart';
import 'scan_result_screen.dart';

class UrlScannerScreen extends ConsumerStatefulWidget {
  final String? initialUrl;
  const UrlScannerScreen({super.key, this.initialUrl});

  @override
  ConsumerState<UrlScannerScreen> createState() => _UrlScannerScreenState();
}

class _UrlScannerScreenState extends ConsumerState<UrlScannerScreen> {
  late TextEditingController _urlController;
  bool _isScanning = false;
  String _scanningStageText = 'Initializing URL Scanner...';
  double _scanProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialUrl ?? '');

    if (widget.initialUrl != null && widget.initialUrl!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runScanProcess();
      });
    }
  }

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

  Future<void> _runScanProcess() async {
    final input = _urlController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter or paste a valid URL.')),
      );
      return;
    }

    if (!UrlUtils.isValidUrl(input)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid URL format. Please check syntax.')),
      );
      return;
    }

    setState(() {
      _isScanning = true;
      _scanProgress = 0.1;
      _scanningStageText = 'Normalizing URL & validating syntax...';
    });

    // Simulate multi-stage visual scan feedback
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _scanProgress = 0.35;
      _scanningStageText = 'Checking 10 Local Heuristic Rule Engines...';
    });

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _scanProgress = 0.70;
      _scanningStageText = 'Querying Google Web Risk & VirusTotal APIs...';
    });

    final engine = SecurityEngine();
    final report = await engine.performScan(input);

    if (!mounted) return;
    setState(() {
      _scanProgress = 1.0;
      _scanningStageText = 'Generating Comprehensive Threat Report...';
    });

    await Future.delayed(const Duration(milliseconds: 200));

    // Save scan to history box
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
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('URL Security Scanner'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isScanning) ...[
              const SizedBox(height: 30),
              Center(
                child: Column(
                  children: [
                    const GlowingShield(size: 130, animate: true),
                    const SizedBox(height: 24),
                    Text(
                      _scanningStageText,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentCyan,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: _scanProgress,
                      backgroundColor: AppColors.cardBackground,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentCyan),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ] else ...[
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter Website Link',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        hintText: 'https://example-site.com/login',
                        prefixIcon: const Icon(Icons.link_rounded, color: AppColors.secondaryText),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_urlController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear_rounded, color: AppColors.mutedText),
                                onPressed: () {
                                  setState(() => _urlController.clear());
                                },
                              ),
                            IconButton(
                              icon: const Icon(Icons.content_paste_rounded, color: AppColors.accentCyan),
                              onPressed: _pasteFromClipboard,
                              tooltip: 'Paste URL',
                            ),
                          ],
                        ),
                      ),
                      onChanged: (val) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    CyberButton(
                      text: 'ANALYZE & SCAN LINK',
                      icon: Icons.shield_rounded,
                      onPressed: _runScanProcess,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Supported Detection Information Box
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppColors.accentBlue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Automated Detection Modules',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    _FeatureBullet(text: 'Phishing credential trap & typosquatting detection'),
                    _FeatureBullet(text: 'Malware & dangerous file payload extensions (.exe, .apk)'),
                    _FeatureBullet(text: 'Suspicious top-level domains & excessive subdomain depth'),
                    _FeatureBullet(text: 'HTTPS encryption & SSL certificate verification'),
                    _FeatureBullet(text: 'Raw IP address host inspection'),
                    _FeatureBullet(text: 'Homograph Punycode character spoofing checks'),
                    _FeatureBullet(text: 'Google Web Risk & VirusTotal Threat Intelligence APIs'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  final String text;
  const _FeatureBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.safeGreen, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}
