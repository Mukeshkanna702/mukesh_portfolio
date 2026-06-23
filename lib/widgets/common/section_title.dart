import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class SectionTitle extends StatelessWidget {
  final String tag;
  final String title;
  final String? subtitle;
  final CrossAxisAlignment alignment;
  final bool animate;

  const SectionTitle({
    super.key,
    required this.tag,
    required this.title,
    this.subtitle,
    this.alignment = CrossAxisAlignment.start,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: alignment,
      children: [
        Row(
          mainAxisAlignment: alignment == CrossAxisAlignment.center
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 2,
              decoration: const BoxDecoration(gradient: AppColors.blueGradient),
            ),
            const SizedBox(width: 10),
            Text(tag.toUpperCase(), style: AppTypography.sectionTag()),
            const SizedBox(width: 10),
            Container(
              width: 20,
              height: 2,
              decoration: const BoxDecoration(gradient: AppColors.blueGradient),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.cosmicGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Text(
            title,
            style: AppTypography.displayS(),
            textAlign: alignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.left,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 16),
          Text(
            subtitle!,
            style: AppTypography.bodyL(),
            textAlign: alignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.left,
          ),
        ],
      ],
    );

    if (!animate) return content;
    return content
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: 0.15, end: 0, duration: 600.ms, curve: Curves.easeOut);
  }
}
