import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated 3D wireframe geometry for the hero background.
/// Low-opacity, mouse-reactive, GPU-efficient via CustomPainter.
class FloatingGeometry extends StatefulWidget {
  final Offset mouseOffset; // normalized -0.5..0.5

  const FloatingGeometry({super.key, this.mouseOffset = Offset.zero});

  @override
  State<FloatingGeometry> createState() => _FloatingGeometryState();
}

class _FloatingGeometryState extends State<FloatingGeometry>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _GeometryPainter(
          time: _ctrl.value * math.pi * 2,
          mouse: widget.mouseOffset,
        ),
      ),
    );
  }
}

// ── Painter ───────────────────────────────────────────────────────────────────

class _GeometryPainter extends CustomPainter {
  final double time;
  final Offset mouse;

  const _GeometryPainter({required this.time, required this.mouse});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width;
    final cy = size.height;

    // ── Shape 1: Rotating octahedron — top-right area ─────────────────────────
    _drawOctahedron(
      canvas,
      center: Offset(
        cx * 0.78 + mouse.dx * -24,
        cy * 0.25 + mouse.dy * -20,
      ),
      scale: size.width * 0.065,
      rotX: time * 0.31,
      rotY: time * 0.47,
      color: const Color(0xFF3D156B),
      opacity: 0.055,
    );

    // ── Shape 2: Wireframe cube — left area ───────────────────────────────────
    _drawCube(
      canvas,
      center: Offset(
        cx * 0.12 + mouse.dx * 20,
        cy * 0.55 + mouse.dy * 15,
      ),
      scale: size.width * 0.05,
      rotX: time * 0.22,
      rotY: time * 0.55 + 1.2,
      color: const Color(0xFF7B1FA2),
      opacity: 0.045,
    );

    // ── Shape 3: Icosahedron — bottom-right ───────────────────────────────────
    _drawIcosahedron(
      canvas,
      center: Offset(
        cx * 0.85 + mouse.dx * -18,
        cy * 0.72 + mouse.dy * -12,
      ),
      scale: size.width * 0.04,
      rotX: time * 0.38 + 0.5,
      rotY: time * 0.28,
      color: const Color(0xFFDF3562),
      opacity: 0.038,
    );

    // ── Shape 4: Second octahedron — lower-left ───────────────────────────────
    _drawOctahedron(
      canvas,
      center: Offset(
        cx * 0.06 + mouse.dx * 14,
        cy * 0.15 + mouse.dy * 10,
      ),
      scale: size.width * 0.032,
      rotX: time * 0.44,
      rotY: time * 0.33 + 2.0,
      color: const Color(0xFFFEB97E),
      opacity: 0.035,
    );
  }

  // ── 3D projection helpers ─────────────────────────────────────────────────

  List<Offset> _project(List<List<double>> verts, Offset center, double scale,
      double rotX, double rotY) {
    return verts.map((v) {
      double x = v[0], y = v[1], z = v[2];

      // Rotate around Y axis
      final cosY = math.cos(rotY);
      final sinY = math.sin(rotY);
      final x1 = x * cosY - z * sinY;
      final z1 = x * sinY + z * cosY;

      // Rotate around X axis
      final cosX = math.cos(rotX);
      final sinX = math.sin(rotX);
      final y2 = y * cosX - z1 * sinX;
      final z2 = y * sinX + z1 * cosX;

      // Simple perspective projection
      final perspective = 4.0 / (4.0 + z2 * 0.5);

      return Offset(
        center.dx + x1 * scale * perspective,
        center.dy + y2 * scale * perspective,
      );
    }).toList();
  }

  void _drawEdges(
    Canvas canvas,
    List<Offset> projected,
    List<List<int>> edges,
    Color color,
    double opacity,
  ) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;
    for (final edge in edges) {
      canvas.drawLine(projected[edge[0]], projected[edge[1]], paint);
    }
  }

  // ── Octahedron (6 verts, 12 edges) ───────────────────────────────────────

  void _drawOctahedron(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required double rotX,
    required double rotY,
    required Color color,
    required double opacity,
  }) {
    const verts = [
      [0.0, -1.0, 0.0],  // top
      [1.0,  0.0, 0.0],  // right
      [0.0,  0.0, 1.0],  // front
      [-1.0, 0.0, 0.0],  // left
      [0.0,  0.0, -1.0], // back
      [0.0,  1.0, 0.0],  // bottom
    ];
    const edges = [
      [0, 1], [0, 2], [0, 3], [0, 4], // top to middle ring
      [1, 2], [2, 3], [3, 4], [4, 1], // middle ring
      [5, 1], [5, 2], [5, 3], [5, 4], // bottom to middle ring
    ];
    final proj = _project(
        verts.map((v) => v.map((e) => e.toDouble()).toList()).toList(),
        center, scale, rotX, rotY);
    _drawEdges(canvas, proj, edges, color, opacity);
  }

  // ── Cube (8 verts, 12 edges) ─────────────────────────────────────────────

  void _drawCube(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required double rotX,
    required double rotY,
    required Color color,
    required double opacity,
  }) {
    const verts = [
      [-1.0, -1.0, -1.0], [ 1.0, -1.0, -1.0],
      [ 1.0,  1.0, -1.0], [-1.0,  1.0, -1.0],
      [-1.0, -1.0,  1.0], [ 1.0, -1.0,  1.0],
      [ 1.0,  1.0,  1.0], [-1.0,  1.0,  1.0],
    ];
    const edges = [
      [0, 1], [1, 2], [2, 3], [3, 0], // back face
      [4, 5], [5, 6], [6, 7], [7, 4], // front face
      [0, 4], [1, 5], [2, 6], [3, 7], // connecting edges
    ];
    final proj = _project(
        verts.map((v) => v.map((e) => e.toDouble()).toList()).toList(),
        center, scale, rotX, rotY);
    _drawEdges(canvas, proj, edges, color, opacity);
  }

  // ── Icosahedron (12 verts, 30 edges) ────────────────────────────────────

  void _drawIcosahedron(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required double rotX,
    required double rotY,
    required Color color,
    required double opacity,
  }) {
    const phi = 1.618033988; // golden ratio
    final rawVerts = [
      [-1.0,  phi,  0.0], [ 1.0,  phi,  0.0],
      [-1.0, -phi,  0.0], [ 1.0, -phi,  0.0],
      [ 0.0, -1.0,  phi], [ 0.0,  1.0,  phi],
      [ 0.0, -1.0, -phi], [ 0.0,  1.0, -phi],
      [ phi,  0.0, -1.0], [ phi,  0.0,  1.0],
      [-phi,  0.0, -1.0], [-phi,  0.0,  1.0],
    ];
    const edges = [
      [0, 1], [0, 5], [0, 7], [0, 10], [0, 11],
      [1, 5], [1, 7], [1, 8], [1, 9],
      [2, 3], [2, 4], [2, 6], [2, 10], [2, 11],
      [3, 4], [3, 6], [3, 8], [3, 9],
      [4, 5], [4, 9], [4, 11],
      [5, 9], [5, 11],
      [6, 7], [6, 8], [6, 10],
      [7, 8], [7, 10],
      [8, 9], [10, 11],
    ];
    final proj = _project(rawVerts, center, scale, rotX, rotY);
    _drawEdges(canvas, proj, edges, color, opacity);
  }

  @override
  bool shouldRepaint(_GeometryPainter old) =>
      old.time != time || old.mouse != mouse;
}
