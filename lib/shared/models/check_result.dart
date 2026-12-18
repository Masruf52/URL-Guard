class CheckResult {
  final String checkName;
  final String status; // 'clean', 'warning', 'danger', 'unknown'
  final String description;
  final int riskPoints;

  const CheckResult({
    required this.checkName,
    required this.status,
    required this.description,
    required this.riskPoints,
  });

  Map<String, dynamic> toJson() => {
        'checkName': checkName,
        'status': status,
        'description': description,
        'riskPoints': riskPoints,
      };

  factory CheckResult.fromJson(Map<String, dynamic> json) => CheckResult(
        checkName: json['checkName'] as String,
        status: json['status'] as String,
        description: json['description'] as String,
        riskPoints: json['riskPoints'] as int? ?? 0,
      );
}
