import '../api/scanner_api_client.dart';
import '../storage/storage_service.dart';
import '../../core/utils/url_utils.dart';
import '../../shared/models/security_report.dart';
import 'local_heuristic_engine.dart';

class SecurityEngine {
  final ScannerApiClient _apiClient;

  SecurityEngine({ScannerApiClient? apiClient})
      : _apiClient = apiClient ?? ScannerApiClient();

  Future<SecurityReport> performScan(String rawUrl) async {
    final normalized = UrlUtils.normalizeUrl(rawUrl);
    final domain = UrlUtils.extractDomain(normalized);
    final isTrusted = StorageService.isDomainTrusted(domain);

    // Attempt remote scan via Node.js Express Backend
    final remoteReport = await _apiClient.scanUrl(normalized);
    if (remoteReport != null) {
      if (isTrusted && remoteReport.riskScore < 60) {
        return SecurityReport(
          originalUrl: remoteReport.originalUrl,
          normalizedUrl: remoteReport.normalizedUrl,
          finalUrl: remoteReport.finalUrl,
          riskScore: (remoteReport.riskScore - 20).clamp(0, 100),
          status: remoteReport.status,
          checks: remoteReport.checks,
          threats: remoteReport.threats,
          scannedAt: remoteReport.scannedAt,
          providerInfo: '${remoteReport.providerInfo} [Trusted Domain]',
          isTrustedDomain: true,
        );
      }
      return remoteReport;
    }

    // Fallback to local 10-module heuristic detection engine
    return LocalHeuristicEngine.analyzeUrl(rawUrl, isTrusted: isTrusted);
  }
}
