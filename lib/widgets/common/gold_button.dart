import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum GoldButtonVariant { primary, secondary, ghost }

class GoldButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final GoldButtonVariant variant;
  final Widget? leading;
  final Widget? trailing;
  final double? width;
  final double height;
  final double borderRadius;

  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = GoldButtonVariant.primary,
    this.leading,
    this.trailing,
    this.width,
    this.height = 52,
    this.borderRadius = 10,
  });

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  bool _pressed = false;
  Offset _magnetOffset = Offset.zero;
  late AnimationController _shimmerCtrl;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _shimmer = Tween<double>(begin: -1.5, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  void _onEnter(_) {
    setState(() => _hovered = true);
    _shimmerCtrl.forward(from: 0);
  }

  void _onExit(_) => setState(() {
    _hovered = false;
    _magnetOffset = Offset.zero;
  });

  void _onHoverMove(PointerHoverEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(event.position);
    final center = Offset(box.size.width / 2, box.size.height / 2);
    final delta = local - center;
    setState(() {
      _magnetOffset = Offset(
        (delta.dx * 0.18).clamp(-8.0, 8.0),
        (delta.dy * 0.18).clamp(-8.0, 8.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onPressed != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      onEnter: _onEnter,
      onExit: _onExit,
      onHover: _onHoverMove,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed?.call();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: Transform.translate(
          offset: _magnetOffset,
          child: AnimatedScale(
          scale: _pressed ? 0.96 : (_hovered ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width,
            height: widget.height,
            decoration: _decoration,
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.variant == GoldButtonVariant.primary)
                  AnimatedBuilder(
                    animation: _shimmer,
                    builder: (_, __) => Transform.translate(
                      offset: Offset(_shimmer.value * 220, 0),
                      child: Container(
                        width: 70,
                        height: widget.height,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: 0.18),
                            Colors.white.withValues(alpha: 0),
                          ]),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: 8),
                      ],
                      Text(widget.label, style: _labelStyle),
                      if (widget.trailing != null) ...[
                        const SizedBox(width: 8),
                        widget.trailing!,
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  BoxDecoration get _decoration {
    switch (widget.variant) {
      case GoldButtonVariant.primary:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          gradient: _hovered
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.neonBlue, AppColors.primaryBlue],
                )
              : AppColors.blueGradient,
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.55),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: AppColors.accentCyan.withValues(alpha: 0.2),
                    blurRadius: 40,
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
        );
      case GoldButtonVariant.secondary:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: _hovered
              ? const Color(0x143D156B)
              : Colors.transparent,
          border: Border.all(
            color: _hovered ? AppColors.neonBlue : AppColors.blueBorder,
            width: 1.5,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    blurRadius: 18,
                  )
                ]
              : [],
        );
      case GoldButtonVariant.ghost:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: _hovered ? const Color(0x143D156B) : Colors.transparent,
        );
    }
  }

  TextStyle get _labelStyle {
    final base = AppTypography.buttonL();
    switch (widget.variant) {
      case GoldButtonVariant.primary:
        return base.copyWith(color: Colors.white);
      case GoldButtonVariant.secondary:
      case GoldButtonVariant.ghost:
        return base.copyWith(
          color: _hovered ? AppColors.neonBlue : AppColors.primaryBlue,
        );
    }
  }
}
