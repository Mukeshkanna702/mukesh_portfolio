import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum ChipVariant { tech, category, status }

class PremiumChip extends StatefulWidget {
  final String label;
  final ChipVariant variant;
  final bool isActive;
  final VoidCallback? onTap;

  const PremiumChip({
    super.key,
    required this.label,
    this.variant = ChipVariant.tech,
    this.isActive = false,
    this.onTap,
  });

  @override
  State<PremiumChip> createState() => _PremiumChipState();
}

class _PremiumChipState extends State<PremiumChip> {
  bool _hovered = false;

  bool get _isHighlighted => widget.isActive || _hovered;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlighted = _isHighlighted;

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: highlighted
                ? const Color(0x1A3D156B)
                : (isDark ? AppColors.darkGlass : const Color(0xFFF1F5F9)),
            border: Border.all(
              color: highlighted
                  ? AppColors.neonBlue
                  : (isDark ? AppColors.darkGlassBorder : const Color(0x333D156B)),
              width: 1,
            ),
            boxShadow: highlighted
                ? [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.15),
                      blurRadius: 10,
                    ),
                  ]
                : [],
          ),
          child: Text(
            widget.label,
            style: AppTypography.chipText().copyWith(
              color: highlighted
                  ? AppColors.neonBlue
                  : (isDark ? AppColors.textSecondary : AppColors.lightTextSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
