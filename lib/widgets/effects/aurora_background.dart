import 'dart:math' as math;
import 'package:flutter/material.dart';

class AuroraPainter extends CustomPainter {
  final double t;
  final bool isDark;

  const AuroraPainter({required this.t, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final mul = isDark ? 1.0 : 0.32; // light mode orbs are very subtle

    // Primary blue orb — top left
    _blob(canvas, size,
      cx: size.width * (0.12 + 0.06 * math.sin(t * math.pi * 2)),
      cy: size.height * (0.22 + 0.05 * math.cos(t * math.pi * 2 * 0.7)),
      r: size.width * 0.42,
      color: const Color(0xFF3B82F6),
      opacity: 0.14 * mul,
      phase: 0,
    );
    // Electric blue — center right
    _blob(canvas, size,
      cx: size.width * (0.82 + 0.04 * math.cos(t * math.pi * 2 * 1.3)),
      cy: size.height * (0.20 + 0.07 * math.sin(t * math.pi * 2 * 0.9)),
      r: size.width * 0.36,
      color: const Color(0xFF2563EB),
      opacity: 0.10 * mul,
      phase: math.pi / 3,
    );
    // Cyan accent — bottom center
    _blob(canvas, size,
      cx: size.width * (0.48 + 0.07 * math.sin(t * math.pi * 2 * 0.8)),
      cy: size.height * (0.70 + 0.06 * math.cos(t * math.pi * 2 * 1.1)),
      r: size.width * 0.30,
      color: const Color(0xFF22D3EE),
      opacity: 0.08 * mul,
      phase: math.pi,
    );
    // Indigo — bottom right
    _blob(canvas, size,
      cx: size.width * 0.88,
      cy: size.height * 0.82,
      r: size.width * 0.22,
      color: const Color(0xFF6366F1),
      opacity: 0.06 * mul,
      phase: math.pi * 1.5,
    );
  }

  void _blob(
    Canvas canvas, Size size, {
    required double cx, required double cy, required double r,
    required Color color, required double opacity, required double phase,
  }) {
    final pulse = 0.85 + 0.15 * math.sin(t * math.pi * 2 + phase);
    final effectiveR = r * pulse;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: opacity),
          color.withValues(alpha: 0),
        ],
        stops: const [0, 1],
      ).createShader(Rect.fromCircle(
        center: Offset(cx, cy),
        radius: effectiveR,
      ));
    canvas.drawCircle(Offset(cx, cy), effectiveR, paint);
  }

  @override
  bool shouldRepaint(AuroraPainter old) => old.t != t || old.isDark != isDark;
}

class AuroraBackground extends StatefulWidget {
  final Widget child;
  // If null, auto-picks from theme (dark=0xFF030712, light=0xFFF8FAFC)
  final Color? backgroundColor;

  const AuroraBackground({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = widget.backgroundColor ??
        (isDark ? const Color(0xFF030712) : const Color(0xFFF8FAFC));

    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: bg)),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => CustomPaint(
              painter: AuroraPainter(t: _ctrl.value, isDark: isDark),
              size: Size.infinite,
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
