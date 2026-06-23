import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../background_time.dart';

// 600 pseudo-random point positions are pre-computed once at class-load time.
// Each frame, the canvas origin shifts by a slowly-drifting offset so grain
// appears to crawl without allocating new Float32Lists every tick.
class NoiseGrainLayer extends StatefulWidget {
  final BackgroundTime time;
  final bool isDark;
  final double opacity;

  const NoiseGrainLayer({
    super.key,
    required this.time,
    required this.isDark,
    this.opacity = 1.0,
  });

  @override
  State<NoiseGrainLayer> createState() => _State();
}

class _State extends State<NoiseGrainLayer> {
  static const _count = 600;
  static final Float32List _pts = _precompute();

  static Float32List _precompute() {
    final rng = math.Random(1337);
    final pts = Float32List(_count * 2);
    for (int i = 0; i < _count; i++) {
      pts[i * 2]     = rng.nextDouble();
      pts[i * 2 + 1] = rng.nextDouble();
    }
    return pts;
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GrainPainter(
        time: widget.time,
        isDark: widget.isDark,
        opacity: widget.opacity,
        pts: _pts,
      ),
      size: Size.infinite,
    );
  }
}

class _GrainPainter extends CustomPainter {
  final BackgroundTime time;
  final bool isDark;
  final double opacity;
  final Float32List pts;

  _GrainPainter({
    required this.time,
    required this.isDark,
    required this.opacity,
    required this.pts,
  }) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final effectiveOp = isDark ? opacity * 0.026 : opacity * 0.013;
    if (effectiveOp < 0.002) return;

    final t = time.t;
    // Slow drift in two independent axes so grain never stands still
    final ox = (t * 0.031) % 1.0;
    final oy = (t * 0.019) % 1.0;

    const count = 600;
    final scaled = Float32List(count * 2);
    for (int i = 0; i < count; i++) {
      scaled[i * 2]     = ((pts[i * 2]     + ox) % 1.0) * size.width;
      scaled[i * 2 + 1] = ((pts[i * 2 + 1] + oy) % 1.0) * size.height;
    }

    canvas.drawRawPoints(
      ui.PointMode.points,
      scaled,
      Paint()
        ..color = (isDark ? Colors.white : Colors.black)
            .withValues(alpha: effectiveOp)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GrainPainter old) =>
      old.isDark != isDark || old.opacity != opacity;
}
