import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class _Node {
  double x, y, vx, vy, opacity;
  double radius;

  _Node({
    required this.x, required this.y,
    required this.vx, required this.vy,
    required this.opacity, required this.radius,
  });
}

class _NetworkPainter extends CustomPainter {
  final List<_Node> nodes;
  final double connectionDist;

  const _NetworkPainter(this.nodes, {this.connectionDist = 140});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    for (int i = 0; i < nodes.length; i++) {
      final a = nodes[i];
      for (int j = i + 1; j < nodes.length; j++) {
        final b = nodes[j];
        final dx = a.x - b.x;
        final dy = a.y - b.y;
        final dist = math.sqrt(dx * dx + dy * dy);
        if (dist < connectionDist) {
          final fade = (1 - dist / connectionDist).clamp(0.0, 1.0);
          linePaint.color = Color.fromRGBO(96, 165, 250, fade * 0.25);
          canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), linePaint);
        }
      }
    }

    for (final n in nodes) {
      final dotPaint = Paint()
        ..color = Color.fromRGBO(96, 165, 250, n.opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, n.radius * 0.8);
      canvas.drawCircle(Offset(n.x, n.y), n.radius, dotPaint);

      final corePaint = Paint()
        ..color = Color.fromRGBO(147, 197, 253, n.opacity * 0.9);
      canvas.drawCircle(Offset(n.x, n.y), n.radius * 0.4, corePaint);
    }
  }

  @override
  bool shouldRepaint(_NetworkPainter _) => true;
}

class ParticleField extends StatefulWidget {
  final int count;

  const ParticleField({super.key, this.count = 55});

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  final List<_Node> _nodes = [];
  final math.Random _rng = math.Random();
  Ticker? _ticker;
  double _w = 800, _h = 600;
  Duration _prev = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sz = MediaQuery.of(context).size;
      _w = sz.width; _h = sz.height;
      _spawnAll();
    });
  }

  void _spawnAll() {
    _nodes.clear();
    for (int i = 0; i < widget.count; i++) {
      _nodes.add(_Node(
        x: _rng.nextDouble() * _w,
        y: _rng.nextDouble() * _h,
        vx: (_rng.nextDouble() - 0.5) * 0.3,
        vy: (_rng.nextDouble() - 0.5) * 0.3,
        opacity: 0.3 + _rng.nextDouble() * 0.5,
        radius: 1.5 + _rng.nextDouble() * 2.0,
      ));
    }
  }

  void _tick(Duration now) {
    if (!mounted) return;
    final dt = (now - _prev).inMilliseconds.clamp(1, 50);
    _prev = now;
    final scale = dt / 16.0;

    for (final n in _nodes) {
      n.x += n.vx * scale;
      n.y += n.vy * scale;
      if (n.x < 0 || n.x > _w) n.vx *= -1;
      if (n.y < 0 || n.y > _h) n.vy *= -1;
      n.x = n.x.clamp(0, _w);
      n.y = n.y.clamp(0, _h);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NetworkPainter(_nodes),
      size: Size.infinite,
    );
  }
}
