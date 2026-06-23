import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool enableHover;
  final bool enableTilt;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? glowColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.enableHover = true,
    this.enableTilt = false,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    this.glowColor,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _glow;
  bool _hovered = false;
  double _tiltX = 0;
  double _tiltY = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _glow = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onHoverEnter() {
    setState(() => _hovered = true);
    _ctrl.forward();
  }

  void _onHoverExit() {
    setState(() {
      _hovered = false;
      _tiltX = 0;
      _tiltY = 0;
    });
    _ctrl.reverse();
  }

  void _onMouseMove(PointerEvent event) {
    if (!widget.enableTilt || !_hovered) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(event.position);
    final w = box.size.width;
    final h = box.size.height;
    setState(() {
      _tiltY = ((local.dx / w) - 0.5) * 0.08;
      _tiltX = -((local.dy / h) - 0.5) * 0.06;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glowCol = widget.glowColor ?? AppColors.primaryBlue;

    Widget card = AnimatedBuilder(
      animation: _glow,
      builder: (_, child) {
        // ── Light mode: crisp white card with blue accent shadow ─────────────
        if (!isDark) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              color: widget.backgroundColor ?? const Color(0xFEFFFFFF),
              border: Border.all(
                color: Color.lerp(
                  widget.borderColor ?? const Color(0x1A2563EB),
                  glowCol.withValues(alpha: 0.35),
                  _glow.value * 0.8,
                )!,
                width: 1.0 + _glow.value * 0.5,
              ),
              boxShadow: [
                // Base card shadow
                BoxShadow(
                  color: const Color(0x0F000000),
                  blurRadius: 16 + 8 * _glow.value,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
                // Blue glow on hover
                if (_glow.value > 0)
                  BoxShadow(
                    color: glowCol.withValues(alpha: 0.08 * _glow.value),
                    blurRadius: 32 * _glow.value,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: child,
            ),
          );
        }

        // ── Dark mode: glassmorphism with backdrop blur ───────────────────────
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            color: widget.backgroundColor ?? AppColors.darkGlass,
            border: Border.all(
              color: Color.lerp(
                widget.borderColor ?? AppColors.darkGlassBorder,
                glowCol,
                _glow.value * 0.6,
              )!,
              width: 1.0 + _glow.value * 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: glowCol.withValues(alpha: 0.06 + 0.20 * _glow.value),
                blurRadius: 8 + 40 * _glow.value,
                spreadRadius: _glow.value * 2,
              ),
              const BoxShadow(
                color: Color(0x40000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: child,
            ),
          ),
        );
      },
      child: Padding(
        padding: widget.padding ?? const EdgeInsets.all(24),
        child: widget.child,
      ),
    );

    if (widget.enableTilt) {
      card = Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(_tiltX)
          ..rotateY(_tiltY),
        alignment: Alignment.center,
        child: card,
      );
    }

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: widget.enableHover ? (_) => _onHoverEnter() : null,
      onExit: widget.enableHover ? (_) => _onHoverExit() : null,
      onHover: widget.enableTilt ? _onMouseMove : null,
      child: GestureDetector(
        onTap: widget.onTap,
        child: card,
      ),
    );
  }
}
