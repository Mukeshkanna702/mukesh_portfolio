import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../background_time.dart';

class _Blob {
  final Color color;
  final double bx, by;
  final double dx, dy;
  final double fx, fy;
  final double px, py;
  final double radius;
  final double maxOpacity;
  final double wobble; // secondary radius oscillation amplitude

  const _Blob({
    required this.color,
    required this.bx,
    required this.by,
    required this.dx,
    required this.dy,
    required this.fx,
    required this.fy,
    required this.px,
    required this.py,
    required this.radius,
    required this.maxOpacity,
    this.wobble = 0.0,
  });
}

const _pi = math.pi;

const _blobs = <_Blob>[
  _Blob(color: Color(0xFF3D156B), bx: 0.12, by: 0.22, dx: 0.06, dy: 0.05, fx: 0.031, fy: 0.027, px: 0.000, py: 0.000, radius: 0.44, maxOpacity: 0.13, wobble: 0.07),
  _Blob(color: Color(0xFFDF3562), bx: 0.82, by: 0.20, dx: 0.04, dy: 0.07, fx: 0.024, fy: 0.033, px: 1.047, py: 1.571, radius: 0.35, maxOpacity: 0.09, wobble: 0.05),
  _Blob(color: Color(0xFFFEB97E), bx: 0.48, by: 0.70, dx: 0.07, dy: 0.05, fx: 0.020, fy: 0.028, px: 3.142, py: 2.356, radius: 0.30, maxOpacity: 0.07, wobble: 0.04),
  _Blob(color: Color(0xFF7B1FA2), bx: 0.88, by: 0.82, dx: 0.03, dy: 0.04, fx: 0.037, fy: 0.022, px: 0.524, py: 3.142, radius: 0.22, maxOpacity: 0.07),
  _Blob(color: Color(0xFF3D156B), bx: 0.40, by: 0.12, dx: 0.08, dy: 0.04, fx: 0.019, fy: 0.035, px: 4.712, py: 0.785, radius: 0.28, maxOpacity: 0.09, wobble: 0.06),
  _Blob(color: Color(0xFF6A1B9A), bx: 0.10, by: 0.60, dx: 0.04, dy: 0.06, fx: 0.028, fy: 0.018, px: 2.513, py: 1.047, radius: 0.24, maxOpacity: 0.08),
  _Blob(color: Color(0xFFDF3562), bx: 0.65, by: 0.45, dx: 0.05, dy: 0.08, fx: 0.014, fy: 0.023, px: 1.257, py: 3.770, radius: 0.20, maxOpacity: 0.06, wobble: 0.08),
];

class EnhancedAuroraLayer extends StatelessWidget {
  final BackgroundTime time;
  final bool isDark;
  final double intensity;

  const EnhancedAuroraLayer({
    super.key,
    required this.time,
    required this.isDark,
    this.intensity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AuroraPainter(time: time, isDark: isDark, intensity: intensity),
      size: Size.infinite,
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final BackgroundTime time;
  final bool isDark;
  final double intensity;

  _AuroraPainter({
    required this.time,
    required this.isDark,
    required this.intensity,
  }) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final mul = isDark ? intensity : intensity * 0.28;
    if (mul <= 0.001) return;

    final t = time.t;
    // 6-second global pulse
    final pulse = 0.90 + 0.10 * math.sin(t * _pi / 3.0);

    for (final b in _blobs) {
      final phase = t * _pi * 2;
      final x = size.width  * (b.bx + b.dx * math.sin(phase * b.fx + b.px));
      final y = size.height * (b.by + b.dy * math.cos(phase * b.fy + b.py));
      final r = size.width  * b.radius * (1.0 + b.wobble * math.sin(phase * 0.17 + b.px));
      final opacity = b.maxOpacity * mul * pulse;

      _paintBlob(canvas, Offset(x, y), r, b.color, opacity);
    }

    // Two slow-sweep diagonal light beams
    _paintBeam(canvas, size,
        progress: (t * 0.022) % 1.0, opacity: 0.018 * mul,
        angle: 0.35, width: 90);
    _paintBeam(canvas, size,
        progress: (t * 0.014 + 0.55) % 1.0, opacity: 0.013 * mul,
        angle: -0.28, width: 65);
  }

  void _paintBlob(Canvas canvas, Offset center, double r, Color color, double opacity) {
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * 0.28),
            color.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.50, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  void _paintBeam(Canvas canvas, Size size, {
    required double progress,
    required double opacity,
    required double angle,
    required double width,
  }) {
    final sweepX = size.width * -0.2 + size.width * 1.4 * progress;
    canvas.save();
    canvas.translate(sweepX, size.height * 0.5);
    canvas.rotate(angle);
    final rect = Rect.fromLTWH(-width / 2, -size.height, width, size.height * 2);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: opacity),
            Colors.white.withValues(alpha: opacity),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.30, 0.70, 1.0],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.isDark != isDark || old.intensity != intensity;
}
