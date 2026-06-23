import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../background_time.dart';

class _Beam {
  final double angle;
  final double width;
  final double cycleLen; // seconds per full sweep
  final double phaseOff; // 0–1 initial progress offset
  final double maxOpacity;
  final Color? tint; // null = pure white

  const _Beam({
    required this.angle,
    required this.width,
    required this.cycleLen,
    required this.phaseOff,
    required this.maxOpacity,
    this.tint,
  });
}

const _beams = <_Beam>[
  _Beam(angle:  0.35, width:  88, cycleLen: 45.0, phaseOff: 0.00, maxOpacity: 0.024),
  _Beam(angle: -0.28, width:  62, cycleLen: 71.0, phaseOff: 0.55, maxOpacity: 0.016),
  _Beam(angle:  0.18, width: 130, cycleLen: 143.0, phaseOff: 0.22, maxOpacity: 0.010, tint: Color(0xFF3D156B)),
  _Beam(angle: -0.44, width:  44, cycleLen: 31.0, phaseOff: 0.78, maxOpacity: 0.014),
];

class CinematicBeamsLayer extends StatelessWidget {
  final BackgroundTime time;
  final bool isDark;
  final double intensity;

  const CinematicBeamsLayer({
    super.key,
    required this.time,
    required this.isDark,
    this.intensity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BeamsPainter(time: time, isDark: isDark, intensity: intensity),
      size: Size.infinite,
    );
  }
}

class _BeamsPainter extends CustomPainter {
  final BackgroundTime time;
  final bool isDark;
  final double intensity;

  _BeamsPainter({
    required this.time,
    required this.isDark,
    required this.intensity,
  }) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final mul = isDark ? intensity : intensity * 0.40;
    if (mul < 0.001) return;

    final t = time.t;

    for (final b in _beams) {
      // Shimmer: opacity pulses on a 4-second sub-cycle per beam
      final shimmer = 0.60 + 0.40 * math.sin(t * math.pi * 2 / 4.0 + b.phaseOff * 11.0);
      final progress = (t / b.cycleLen + b.phaseOff) % 1.0;
      final sweepX = size.width * -0.2 + size.width * 1.4 * progress;
      final opacity = b.maxOpacity * shimmer * mul;

      canvas.save();
      canvas.translate(sweepX, size.height * 0.5);
      canvas.rotate(b.angle);

      final bw = b.width.toDouble();
      final rect = Rect.fromLTWH(-bw / 2, -size.height, bw, size.height * 2);
      final base = b.tint ?? Colors.white;

      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              base.withValues(alpha: 0),
              base.withValues(alpha: opacity),
              base.withValues(alpha: opacity),
              base.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.28, 0.72, 1.0],
          ).createShader(rect),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BeamsPainter old) =>
      old.isDark != isDark || old.intensity != intensity;
}
