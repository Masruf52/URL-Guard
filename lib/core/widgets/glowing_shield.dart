import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'status_badge.dart';

class GlowingShield extends StatefulWidget {
  final SecurityStatusType status;
  final double size;
  final bool animate;

  const GlowingShield({
    super.key,
    this.status = SecurityStatusType.safe,
    this.size = 120.0,
    this.animate = true,
  });

  @override
  State<GlowingShield> createState() => _GlowingShieldState();
}

class _GlowingShieldState extends State<GlowingShield>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _shieldColor {
    switch (widget.status) {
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

  IconData get _iconData {
    switch (widget.status) {
      case SecurityStatusType.safe:
        return Icons.shield_rounded;
      case SecurityStatusType.suspicious:
        return Icons.gpp_maybe_rounded;
      case SecurityStatusType.dangerous:
        return Icons.gpp_bad_rounded;
      case SecurityStatusType.unknown:
        return Icons.shield_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        final scale = widget.animate ? _pulseAnimation.value : 1.0;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _shieldColor.withOpacity(0.12),
              boxShadow: [
                BoxShadow(
                  color: _shieldColor.withOpacity(0.35),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                _iconData,
                size: widget.size * 0.55,
                color: _shieldColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
