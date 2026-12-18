import 'security_report.dart';

class ScanHistoryItem {
  final String id;
  final SecurityReport report;
  final DateTime timestamp;

  const ScanHistoryItem({
    required this.id,
    required this.report,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'report': report.toJson(),
        'timestamp': timestamp.toIso8601String(),
      };

  factory ScanHistoryItem.fromJson(Map<String, dynamic> json) => ScanHistoryItem(
        id: json['id'] as String,
        report: SecurityReport.fromJson(json['report'] as Map<String, dynamic>),
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      );
}
