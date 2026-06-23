import 'dart:math' as math;
import 'package:flutter/material.dart';

class AuroraPainter extends CustomPainter {
  final double t;
  final bool isDark;

  const AuroraPainter({required this.t, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final mul = isDark ? 1.0 : 0.32; // light mode orbs are very subtle

    // Deep purple orb — top left
    _blob(canvas, size,
      cx: size.width * (0.12 + 0.06 * math.sin(t * math.pi * 2)),
      cy: size.height * (0.22 + 0.05 * math.cos(t * math.pi * 2 * 0.7)),
      r: size.width * 0.42,
      color: const Color(0xFF3D156B),
      opacity: 0.14 * mul,
      phase: 0,
    );
    // Crimson rose — center right
    _blob(canvas, size,
      cx: size.width * (0.82 + 0.04 * math.cos(t * math.pi * 2 * 1.3)),
      cy: size.height * (0.20 + 0.07 * math.sin(t * math.pi * 2 * 0.9)),
      r: size.width * 0.36,
      color: const Color(0xFFDF3562),
      opacity: 0.10 * mul,
      phase: math.pi / 3,
    );
    // Warm peach — bottom center
    _blob(canvas, size,
      cx: size.width * (0.48 + 0.07 * math.sin(t * math.pi * 2 * 0.8)),
      cy: size.height * (0.70 + 0.06 * math.cos(t * math.pi * 2 * 1.1)),
      r: size.width * 0.30,
      color: const Color(0xFFFEB97E),
      opacity: 0.08 * mul,
      phase: math.pi,
    );
    // Deep violet — bottom right
    _blob(canvas, size,
      cx: size.width * 0.88,
      cy: size.height * 0.82,
      r: size.width * 0.22,
      color: const Color(0xFF7B1FA2),
      opacity: 0.06 * mul,
      phase: math.pi * 1.5,
    );

    // Cinematic diagonal light beams — very subtle, sweep slowly
    _beam(canvas, size,
      progress: (t * 0.22) % 1.0,
      opacity: 0.022 * mul,
      angle: 0.35,
      width: 90,
    );
    _beam(canvas, size,
      progress: (t * 0.14 + 0.55) % 1.0,
      opacity: 0.016 * mul,
      angle: -0.28,
      width: 65,
    );
  }

  void _beam(
    Canvas canvas, Size size, {
    required double progress,
    required double opacity,
    required double angle,
    required double width,
  }) {
    // Sweep from off-screen left to off-screen right
    final sweepX = size.width * -0.2 + size.width * 1.4 * progress;

    canvas.save();
    canvas.translate(sweepX, size.height * 0.5);
    canvas.rotate(angle);

    final rect = Rect.fromLTWH(-width / 2, -size.height, width, size.height * 2);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: opacity),
          Colors.white.withValues(alpha: opacity),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(rect);

    canvas.drawRect(rect, paint);
    canvas.restore();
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
  // If null, auto-picks from theme (dark=0xFF060212, light=0xFFFDF5FF)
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
        (isDark ? const Color(0xFF060212) : const Color(0xFFFDF5FF));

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
