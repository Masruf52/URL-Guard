import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum SecurityStatusType { safe, suspicious, dangerous, unknown }

class StatusBadge extends StatelessWidget {
  final SecurityStatusType status;
  final String? customLabel;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.compact = false,
  });

  Color get _color {
    switch (status) {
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

  Color get _backgroundColor {
    switch (status) {
      case SecurityStatusType.safe:
        return AppColors.safeGreenGlow;
      case SecurityStatusType.suspicious:
        return AppColors.warningOrangeGlow;
      case SecurityStatusType.dangerous:
        return AppColors.dangerRedGlow;
      case SecurityStatusType.unknown:
        return AppColors.unknownGrayGlow;
    }
  }

  IconData get _icon {
    switch (status) {
      case SecurityStatusType.safe:
        return Icons.verified_user_rounded;
      case SecurityStatusType.suspicious:
        return Icons.warning_amber_rounded;
      case SecurityStatusType.dangerous:
        return Icons.gpp_bad_rounded;
      case SecurityStatusType.unknown:
        return Icons.help_outline_rounded;
    }
  }

  String get _label {
    if (customLabel != null) return customLabel!;
    switch (status) {
      case SecurityStatusType.safe:
        return 'SAFE';
      case SecurityStatusType.suspicious:
        return 'SUSPICIOUS';
      case SecurityStatusType.dangerous:
        return 'DANGEROUS';
      case SecurityStatusType.unknown:
        return 'UNKNOWN';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: _color, size: compact ? 14 : 16),
          const SizedBox(width: 6),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontWeight: FontWeight.bold,
              fontSize: compact ? 11 : 13,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
