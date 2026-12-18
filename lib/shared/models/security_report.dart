import 'check_result.dart';
import 'threat_detail.dart';

class SecurityReport {
  final String originalUrl;
  final String normalizedUrl;
  final String finalUrl;
  final int riskScore; // 0 to 100
  final String status; // 'SAFE', 'SUSPICIOUS', 'DANGEROUS', 'UNKNOWN'
  final List<CheckResult> checks;
  final List<ThreatDetail> threats;
  final DateTime scannedAt;
  final String providerInfo;
  final bool isTrustedDomain;

  const SecurityReport({
    required this.originalUrl,
    required this.normalizedUrl,
    required this.finalUrl,
    required this.riskScore,
    required this.status,
    required this.checks,
    required this.threats,
    required this.scannedAt,
    required this.providerInfo,
    this.isTrustedDomain = false,
  });

  Map<String, dynamic> toJson() => {
        'originalUrl': originalUrl,
        'normalizedUrl': normalizedUrl,
        'finalUrl': finalUrl,
        'riskScore': riskScore,
        'status': status,
        'checks': checks.map((c) => c.toJson()).toList(),
        'threats': threats.map((t) => t.toJson()).toList(),
        'scannedAt': scannedAt.toIso8601String(),
        'providerInfo': providerInfo,
        'isTrustedDomain': isTrustedDomain,
      };

  factory SecurityReport.fromJson(Map<String, dynamic> json) => SecurityReport(
        originalUrl: json['originalUrl'] as String,
        normalizedUrl: json['normalizedUrl'] as String,
        finalUrl: json['finalUrl'] as String? ?? json['normalizedUrl'] as String,
        riskScore: json['riskScore'] as int? ?? 0,
        status: json['status'] as String? ?? 'UNKNOWN',
        checks: (json['checks'] as List<dynamic>?)
                ?.map((c) => CheckResult.fromJson(c as Map<String, dynamic>))
                .toList() ??
            [],
        threats: (json['threats'] as List<dynamic>?)
                ?.map((t) => ThreatDetail.fromJson(t as Map<String, dynamic>))
                .toList() ??
            [],
        scannedAt: DateTime.tryParse(json['scannedAt'] as String? ?? '') ?? DateTime.now(),
        providerInfo: json['providerInfo'] as String? ?? 'Local Engine',
        isTrustedDomain: json['isTrustedDomain'] as bool? ?? false,
      );
}
