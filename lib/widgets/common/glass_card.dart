import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/design_style.dart';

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
  Offset _sheenPos = Offset.zero;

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
      _sheenPos = Offset.zero;
    });
    _ctrl.reverse();
  }

  void _onMouseMove(PointerEvent event) {
    if (!_hovered) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(event.position);
    final w = box.size.width;
    final h = box.size.height;
    final nx = (local.dx / w).clamp(0.0, 1.0);
    final ny = (local.dy / h).clamp(0.0, 1.0);
    setState(() {
      if (widget.enableTilt) {
        _tiltY = (nx - 0.5) * 0.08;
        _tiltX = -(ny - 0.5) * 0.06;
      }
      _sheenPos = Offset(nx * 2 - 1, ny * 2 - 1);
    });
  }

  Widget _buildSheen() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(_sheenPos.dx, _sheenPos.dy),
          radius: 0.85,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.04),
            Colors.transparent,
          ],
          stops: const [0.0, 0.35, 1.0],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glowCol = widget.glowColor ?? AppColors.primaryBlue;

    return ValueListenableBuilder<DesignStyle>(
      valueListenable: DesignStyleController.style,
      builder: (_, designStyle, __) {
        Widget card = AnimatedBuilder(
          animation: _glow,
          builder: (_, child) =>
              _buildCard(isDark, glowCol, designStyle, child),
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
          onHover:
              (widget.enableHover || widget.enableTilt) ? _onMouseMove : null,
          child: GestureDetector(onTap: widget.onTap, child: card),
        );
      },
    );
  }

  Widget _buildCard(
    bool isDark,
    Color glowCol,
    DesignStyle style,
    Widget? child,
  ) {
    return switch (style) {
      DesignStyle.glassmorphism =>
        _buildGlassmorphism(isDark, glowCol, child),
      DesignStyle.neumorphism   => _buildNeumorphism(isDark, child),
      DesignStyle.skeuomorphism => _buildSkeuomorphism(isDark, glowCol, child),
      DesignStyle.claymorphism  => _buildClaymorphism(isDark, glowCol, child),
    };
  }

  // ── Glassmorphism ────────────────────────────────────────────────────────────

  Widget _buildGlassmorphism(bool isDark, Color glowCol, Widget? child) {
    final r = widget.borderRadius;
    final g = _glow.value;

    if (!isDark) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          color: widget.backgroundColor ?? const Color(0xFEFFFFFF),
          border: Border.all(
            color: Color.lerp(
              widget.borderColor ?? const Color(0x1A3D156B),
              glowCol.withValues(alpha: 0.35),
              g * 0.8,
            )!,
            width: 1.0 + g * 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0F000000),
              blurRadius: 16 + 8 * g,
              offset: const Offset(0, 4),
            ),
            if (g > 0)
              BoxShadow(
                color: glowCol.withValues(alpha: 0.08 * g),
                blurRadius: 32 * g,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(r),
          child: Stack(
            children: [
              if (child != null) child,
              if (_hovered)
                Positioned.fill(child: IgnorePointer(child: _buildSheen())),
            ],
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        color: widget.backgroundColor ?? AppColors.darkGlass,
        border: Border.all(
          color: Color.lerp(
            widget.borderColor ?? AppColors.darkGlassBorder,
            glowCol,
            g * 0.6,
          )!,
          width: 1.0 + g * 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glowCol.withValues(alpha: 0.06 + 0.20 * g),
            blurRadius: 8 + 40 * g,
            spreadRadius: g * 2,
          ),
          const BoxShadow(
            color: Color(0x40000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: child,
            ),
            if (_hovered)
              Positioned.fill(child: IgnorePointer(child: _buildSheen())),
          ],
        ),
      ),
    );
  }

  // ── Neumorphism ──────────────────────────────────────────────────────────────

  Widget _buildNeumorphism(bool isDark, Widget? child) {
    const r = 16.0;
    final g = _glow.value;
    final spread = 5.0 + 2.0 * g;
    final blur = 12.0 + 4.0 * g;

    final bg = isDark
        ? (widget.backgroundColor ?? const Color(0xFF160A2E))
        : (widget.backgroundColor ?? const Color(0xFFF0E4FF));

    final shadowDark = isDark
        ? const Color(0xFF03010E)
        : const Color(0xFFD9C0EE);
    final shadowLight = isDark
        ? const Color(0xFF241245)
        : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(r),
        boxShadow: [
          BoxShadow(
            color: shadowDark,
            offset: Offset(spread, spread),
            blurRadius: blur,
          ),
          BoxShadow(
            color: shadowLight,
            offset: Offset(-spread, -spread),
            blurRadius: blur,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: child,
      ),
    );
  }

  // ── Skeuomorphism ────────────────────────────────────────────────────────────

  Widget _buildSkeuomorphism(bool isDark, Color glowCol, Widget? child) {
    final r = widget.borderRadius;
    final g = _glow.value;

    if (!isDark) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFE8EEF5)],
          ),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.12 + 0.08 * g),
              blurRadius: 16 + 8 * g,
              offset: const Offset(0, 6),
            ),
            const BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.8),
              blurRadius: 2,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(r),
          child: Stack(
            children: [
              Positioned(
                top: 0, left: 0, right: 0,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.white.withValues(alpha: 0),
                      Colors.white,
                      Colors.white.withValues(alpha: 0),
                    ]),
                  ),
                ),
              ),
              if (child != null) child,
              if (_hovered)
                Positioned.fill(child: IgnorePointer(child: _buildSheen())),
            ],
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F0838), Color(0xFF160A2E)],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08 + 0.06 * g),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: glowCol.withValues(alpha: 0.08 + 0.15 * g),
            blurRadius: 20 + 20 * g,
            offset: const Offset(0, 8),
          ),
          const BoxShadow(
            color: Color(0x60000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.06),
            blurRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Stack(
          children: [
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.white.withValues(alpha: 0),
                    Colors.white.withValues(alpha: 0.15),
                    Colors.white.withValues(alpha: 0),
                  ]),
                ),
              ),
            ),
            if (child != null) child,
            if (_hovered)
              Positioned.fill(child: IgnorePointer(child: _buildSheen())),
          ],
        ),
      ),
    );
  }

  // ── Claymorphism ─────────────────────────────────────────────────────────────

  Widget _buildClaymorphism(bool isDark, Color glowCol, Widget? child) {
    final r = widget.borderRadius < 20 ? 20.0 : widget.borderRadius;
    final g = _glow.value;

    final bg = isDark
        ? (widget.backgroundColor ?? const Color(0xFF1F0838))
        : (widget.backgroundColor ?? Colors.white);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06 + 0.04 * g)
              : glowCol.withValues(alpha: 0.12 + 0.08 * g),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glowCol.withValues(
              alpha: isDark ? 0.25 + 0.15 * g : 0.18 + 0.12 * g,
            ),
            blurRadius: 24 + 8 * g,
            offset: const Offset(0, 10),
            spreadRadius: -2,
          ),
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.40 : 0.06,
            ),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Stack(
          children: [
            if (child != null) child,
            if (_hovered)
              Positioned.fill(child: IgnorePointer(child: _buildSheen())),
          ],
        ),
      ),
    );
  }
}
