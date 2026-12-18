class ThreatDetail {
  final String category; // 'Phishing', 'Malware', 'IP Domain', 'Homograph', 'Shortener', etc.
  final String severity; // 'LOW', 'MODERATE', 'HIGH', 'CRITICAL'
  final String title;
  final String explanation;

  const ThreatDetail({
    required this.category,
    required this.severity,
    required this.title,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
        'category': category,
        'severity': severity,
        'title': title,
        'explanation': explanation,
      };

  factory ThreatDetail.fromJson(Map<String, dynamic> json) => ThreatDetail(
        category: json['category'] as String,
        severity: json['severity'] as String,
        title: json['title'] as String,
        explanation: json['explanation'] as String,
      );
}
