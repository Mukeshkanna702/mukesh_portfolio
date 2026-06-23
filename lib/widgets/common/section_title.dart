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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textAlign = alignment == CrossAxisAlignment.center
        ? TextAlign.center
        : TextAlign.left;
    final wrapAlign = alignment == CrossAxisAlignment.center
        ? WrapAlignment.center
        : WrapAlignment.start;

    final tagRow = Row(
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
    );

    final words = title.split(' ');
    final titleWidget = ShaderMask(
      shaderCallback: (bounds) =>
          AppColors.cosmicGradient.createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Wrap(
        alignment: wrapAlign,
        spacing: 8,
        runSpacing: 4,
        children: words.asMap().entries.map((e) {
          final i = e.key;
          final word = e.value;
          if (!animate) {
            return Text(word, style: AppTypography.displayS());
          }
          return ClipRect(
            child: Text(word, style: AppTypography.displayS())
                .animate(delay: Duration(milliseconds: 120 + i * 90))
                .slideY(
                  begin: 1.3,
                  end: 0,
                  duration: 650.ms,
                  curve: Curves.easeOutCubic,
                ),
          );
        }).toList(),
      ),
    );

    final subtitleWidget = subtitle == null
        ? null
        : Text(
            subtitle!,
            style: AppTypography.bodyL().copyWith(
              color: isDark
                  ? AppColors.textSecondary
                  : AppColors.lightTextSecondary,
            ),
            textAlign: textAlign,
          );

    if (!animate) {
      return Column(
        crossAxisAlignment: alignment,
        children: [
          tagRow,
          const SizedBox(height: 16),
          titleWidget,
          if (subtitleWidget != null) ...[
            const SizedBox(height: 16),
            subtitleWidget,
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: alignment,
      children: [
        tagRow
            .animate()
            .fadeIn(duration: 500.ms, delay: 50.ms, curve: Curves.easeOut),
        const SizedBox(height: 16),
        titleWidget,
        if (subtitleWidget != null) ...[
          const SizedBox(height: 16),
          subtitleWidget
              .animate(delay: 400.ms)
              .fadeIn(duration: 600.ms, curve: Curves.easeOut)
              .slideY(
                begin: 0.12,
                end: 0,
                duration: 600.ms,
                curve: Curves.easeOut,
              ),
        ],
      ],
    );
  }
}
