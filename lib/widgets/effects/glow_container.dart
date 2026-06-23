import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class GlowContainer extends StatelessWidget {
  final Widget child;
  final double glowRadius;
  final Color glowColor;
  final double borderRadius;

  const GlowContainer({
    super.key,
    required this.child,
    this.glowRadius = 20,
    this.glowColor = AppColors.primaryBlue,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.25),
            blurRadius: glowRadius,
            spreadRadius: 1,
          ),
        ],
      ),
      child: child,
    );
  }
}
