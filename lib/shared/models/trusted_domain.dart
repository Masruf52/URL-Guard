class TrustedDomain {
  final String id;
  final String domain;
  final DateTime createdAt;

  const TrustedDomain({
    required this.id,
    required this.domain,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'domain': domain,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TrustedDomain.fromJson(Map<String, dynamic> json) => TrustedDomain(
        id: json['id'] as String,
        domain: json['domain'] as String,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
