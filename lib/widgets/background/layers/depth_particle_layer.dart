import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../background_time.dart';

// Particle data is immutable — positions are always computed as f(t, seed).
// No mutable state inside the painter; all animation is purely functional.
class _P {
  final double bx, by; // base position (0–1)
  final double ax, ay; // drift amplitude (0–1)
  final double fx, fy; // drift frequency (Hz-ish)
  final double px, py; // phase offset (radians)
  final double z;       // depth 0=far, 1=close
  final double dotR;    // render radius (logical px)
  final Color color;
  final double twinkleF;
  final double twinkleP;

  const _P({
    required this.bx, required this.by,
    required this.ax, required this.ay,
    required this.fx, required this.fy,
    required this.px, required this.py,
    required this.z,
    required this.dotR,
    required this.color,
    required this.twinkleF,
    required this.twinkleP,
  });
}

List<_P> _generate(int count, bool isDark) {
  final rng = math.Random(42);
  const dc = [
    Color(0xFFC084FC), Color(0xFFC084FC), Color(0xFFC084FC),
    Color(0xFF3D156B), Color(0xFF3D156B),
    Color(0xFFDF3562),
    Color(0xFFFEB97E),
    Color(0xFF7B1FA2),
  ];
  const lc = [
    Color(0xFF9B4DCA), Color(0xFF9B4DCA),
    Color(0xFF5B1D8A),
    Color(0xFFDF3562),
    Color(0xFF7B1FA2),
  ];
  final palette = isDark ? dc : lc;
  return List.generate(count, (_) {
    final z = rng.nextDouble();
    return _P(
      bx: rng.nextDouble(),
      by: rng.nextDouble(),
      ax: 0.008 + rng.nextDouble() * 0.030 * (0.3 + z),
      ay: 0.008 + rng.nextDouble() * 0.030 * (0.3 + z),
      fx: 0.006 + rng.nextDouble() * 0.012,
      fy: 0.006 + rng.nextDouble() * 0.012,
      px: rng.nextDouble() * math.pi * 2,
      py: rng.nextDouble() * math.pi * 2,
      z: z,
      dotR: 0.7 + z * 2.6,
      color: palette[rng.nextInt(palette.length)],
      twinkleF: 0.025 + rng.nextDouble() * 0.060,
      twinkleP: rng.nextDouble() * math.pi * 2,
    );
  });
}

class DepthParticleLayer extends StatefulWidget {
  final BackgroundTime time;
  final ValueNotifier<Offset> mouse;
  final bool isDark;
  final int count;

  const DepthParticleLayer({
    super.key,
    required this.time,
    required this.mouse,
    required this.isDark,
    required this.count,
  });

  @override
  State<DepthParticleLayer> createState() => _State();
}

class _State extends State<DepthParticleLayer> {
  late List<_P> _particles;

  @override
  void initState() {
    super.initState();
    _particles = _generate(widget.count, widget.isDark);
  }

  @override
  void didUpdateWidget(DepthParticleLayer old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count || old.isDark != widget.isDark) {
      _particles = _generate(widget.count, widget.isDark);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _Painter(
        time: widget.time,
        mouse: widget.mouse,
        isDark: widget.isDark,
        particles: _particles,
      ),
      size: Size.infinite,
    );
  }
}

class _Painter extends CustomPainter {
  final BackgroundTime time;
  final ValueNotifier<Offset> mouse;
  final bool isDark;
  final List<_P> particles;

  _Painter({
    required this.time,
    required this.mouse,
    required this.isDark,
    required this.particles,
  }) : super(repaint: Listenable.merge([time, mouse]));

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.t;
    final m = mouse.value;
    final hasMouse = m.dx >= 0;

    for (final p in particles) {
      double nx = p.bx + p.ax * math.sin(t * p.fx * math.pi * 2 + p.px);
      double ny = p.by + p.ay * math.cos(t * p.fy * math.pi * 2 + p.py);

      // Subtle mouse repulsion — closer particles react more
      if (hasMouse) {
        final mx = m.dx / size.width;
        final my = m.dy / size.height;
        final dx = nx - mx;
        final dy = ny - my;
        final d = math.sqrt(dx * dx + dy * dy);
        final repelR = 0.06 + p.z * 0.04;
        if (d > 0.0005 && d < repelR) {
          final s = (1.0 - d / repelR) * (0.022 + p.z * 0.018);
          nx += dx / d * s;
          ny += dy / d * s;
        }
      }

      // Twinkle envelope: 0.35–1.0
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * p.twinkleF * math.pi * 2 + p.twinkleP));
      final baseOp = isDark ? 0.18 + p.z * 0.60 : 0.06 + p.z * 0.18;
      final opacity = (baseOp * twinkle).clamp(0.0, 1.0);

      final x = nx * size.width;
      final y = ny * size.height;

      // Soft halo for near-depth particles only
      if (p.z > 0.6) {
        canvas.drawCircle(
          Offset(x, y),
          p.dotR * 3.0,
          Paint()..color = p.color.withValues(alpha: opacity * 0.14),
        );
      }

      canvas.drawCircle(
        Offset(x, y),
        p.dotR,
        Paint()..color = p.color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.isDark != isDark || old.particles != particles;
}
