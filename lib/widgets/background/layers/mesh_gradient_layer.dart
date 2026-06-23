import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../background_time.dart';

// Each color node drifts on independent sinusoidal paths. Mouse position subtly
// shifts nodes toward the cursor for an organic "pulled light" effect.
class _Node {
  final Color color;
  final double bx, by; // base position (fraction of width/height)
  final double dx, dy; // drift amplitude (fraction)
  final double fx, fy; // drift frequency (cycles per unit time)
  final double px, py; // phase offset (radians)
  final double radius; // gradient radius (fraction of max(w,h))
  final double maxOpacity;
  final double mouseInfluence; // how strongly cursor pulls this node

  const _Node({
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
    required this.mouseInfluence,
  });
}

const _pi = math.pi;

const _darkNodes = <_Node>[
  _Node(color: Color(0xFF3D156B), bx: 0.14, by: 0.20, dx: 0.08, dy: 0.06, fx: 0.031, fy: 0.027, px: 0.000, py: 0.785, radius: 0.72, maxOpacity: 0.22, mouseInfluence: 0.12),
  _Node(color: Color(0xFFDF3562), bx: 0.82, by: 0.18, dx: 0.06, dy: 0.08, fx: 0.024, fy: 0.033, px: 1.047, py: 1.571, radius: 0.58, maxOpacity: 0.16, mouseInfluence: 0.08),
  _Node(color: Color(0xFFFEB97E), bx: 0.50, by: 0.72, dx: 0.07, dy: 0.05, fx: 0.020, fy: 0.028, px: 3.142, py: 2.356, radius: 0.48, maxOpacity: 0.13, mouseInfluence: 0.06),
  _Node(color: Color(0xFF7B1FA2), bx: 0.88, by: 0.80, dx: 0.04, dy: 0.05, fx: 0.037, fy: 0.022, px: 0.524, py: 3.142, radius: 0.38, maxOpacity: 0.11, mouseInfluence: 0.05),
  _Node(color: Color(0xFF6A1B9A), bx: 0.10, by: 0.66, dx: 0.05, dy: 0.07, fx: 0.029, fy: 0.018, px: 2.618, py: 1.047, radius: 0.44, maxOpacity: 0.15, mouseInfluence: 0.10),
  _Node(color: Color(0xFFDF3562), bx: 0.55, by: 0.38, dx: 0.09, dy: 0.07, fx: 0.016, fy: 0.025, px: 1.571, py: 2.094, radius: 0.52, maxOpacity: 0.09, mouseInfluence: 0.07),
];

const _lightNodes = <_Node>[
  _Node(color: Color(0xFF3D156B), bx: 0.14, by: 0.20, dx: 0.06, dy: 0.04, fx: 0.031, fy: 0.027, px: 0.000, py: 0.785, radius: 0.72, maxOpacity: 0.055, mouseInfluence: 0.08),
  _Node(color: Color(0xFFDF3562), bx: 0.82, by: 0.18, dx: 0.04, dy: 0.06, fx: 0.024, fy: 0.033, px: 1.047, py: 1.571, radius: 0.55, maxOpacity: 0.040, mouseInfluence: 0.05),
  _Node(color: Color(0xFFFEB97E), bx: 0.50, by: 0.72, dx: 0.05, dy: 0.04, fx: 0.020, fy: 0.028, px: 3.142, py: 2.356, radius: 0.48, maxOpacity: 0.048, mouseInfluence: 0.04),
  _Node(color: Color(0xFF7B1FA2), bx: 0.88, by: 0.80, dx: 0.03, dy: 0.04, fx: 0.037, fy: 0.022, px: 0.524, py: 3.142, radius: 0.38, maxOpacity: 0.030, mouseInfluence: 0.03),
  _Node(color: Color(0xFF6A1B9A), bx: 0.10, by: 0.66, dx: 0.04, dy: 0.05, fx: 0.029, fy: 0.018, px: 2.618, py: 1.047, radius: 0.42, maxOpacity: 0.038, mouseInfluence: 0.06),
  _Node(color: Color(0xFFDF3562), bx: 0.55, by: 0.38, dx: 0.06, dy: 0.05, fx: 0.016, fy: 0.025, px: 1.571, py: 2.094, radius: 0.50, maxOpacity: 0.028, mouseInfluence: 0.04),
];

class MeshGradientLayer extends StatelessWidget {
  final BackgroundTime time;
  final ValueNotifier<Offset> mouse;
  final bool isDark;
  final double speed;
  final double intensity;

  const MeshGradientLayer({
    super.key,
    required this.time,
    required this.mouse,
    required this.isDark,
    this.speed = 1.0,
    this.intensity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MeshPainter(
        time: time,
        mouse: mouse,
        isDark: isDark,
        speed: speed,
        intensity: intensity,
      ),
      size: Size.infinite,
    );
  }
}

class _MeshPainter extends CustomPainter {
  final BackgroundTime time;
  final ValueNotifier<Offset> mouse;
  final bool isDark;
  final double speed;
  final double intensity;

  _MeshPainter({
    required this.time,
    required this.mouse,
    required this.isDark,
    required this.speed,
    required this.intensity,
  }) : super(repaint: Listenable.merge([time, mouse]));

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.t * speed;
    final m = mouse.value;
    final hasMouse = m.dx >= 0;
    final mx = hasMouse ? m.dx / size.width - 0.5 : 0.0;
    final my = hasMouse ? m.dy / size.height - 0.5 : 0.0;

    // 9-second breathing cycle
    final breathe = 0.88 + 0.12 * math.sin(t * _pi / 4.5);

    final nodes = isDark ? _darkNodes : _lightNodes;
    final maxDim = math.max(size.width, size.height);

    for (final n in nodes) {
      final nx = (n.bx + n.dx * math.sin(t * n.fx * _pi * 2 + n.px) + mx * n.mouseInfluence)
          .clamp(-0.05, 1.05);
      final ny = (n.by + n.dy * math.cos(t * n.fy * _pi * 2 + n.py) + my * n.mouseInfluence)
          .clamp(-0.05, 1.05);

      final center = Offset(nx * size.width, ny * size.height);
      final r = n.radius * maxDim;
      final opacity = n.maxOpacity * breathe * intensity;

      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              n.color.withValues(alpha: opacity),
              n.color.withValues(alpha: opacity * 0.38),
              n.color.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(_MeshPainter old) =>
      old.isDark != isDark || old.speed != speed || old.intensity != intensity;
}
