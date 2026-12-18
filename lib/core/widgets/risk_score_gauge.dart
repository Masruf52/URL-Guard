import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../constants/app_colors.dart';

class RiskScoreGauge extends StatelessWidget {
  final int score;
  final double radius;

  const RiskScoreGauge({
    super.key,
    required this.score,
    this.radius = 65.0,
  });

  Color get _scoreColor {
    if (score <= 24) return AppColors.safeGreen;
    if (score <= 49) return AppColors.warningOrange;
    if (score <= 74) return const Color(0xFFFF7A00);
    return AppColors.dangerRed;
  }

  String get _riskLevelText {
    if (score <= 24) return 'LOW RISK';
    if (score <= 49) return 'MODERATE RISK';
    if (score <= 74) return 'HIGH RISK';
    return 'CRITICAL RISK';
  }

  @override
  Widget build(BuildContext context) {
    final double percent = (score.clamp(0, 100)) / 100.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularPercentIndicator(
          radius: radius,
          lineWidth: 10.0,
          percent: percent,
          center: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: radius * 0.45,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              Text(
                '/100',
                style: TextStyle(
                  fontSize: radius * 0.18,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          progressColor: _scoreColor,
          backgroundColor: AppColors.inputBackground,
          circularStrokeCap: CircularStrokeCap.round,
          animation: true,
          animationDuration: 1200,
        ),
        const SizedBox(height: 8),
        Text(
          _riskLevelText,
          style: TextStyle(
            color: _scoreColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}
