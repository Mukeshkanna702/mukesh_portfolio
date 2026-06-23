import 'package:flutter/material.dart';

class _BlueConnectorPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _BlueConnectorPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3 * progress)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.08 * progress)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final path = Path();
    final cx = size.width / 2;
    final cp1 = Offset(cx + 60, size.height * 0.3);
    final cp2 = Offset(cx - 60, size.height * 0.7);

    path.moveTo(cx, 0);
    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, cx, size.height);

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final measure = metrics.first;

    final end = measure.length * progress;
    final sub = measure.extractPath(0, end);

    canvas.drawPath(sub, glowPaint);
    canvas.drawPath(sub, paint);

    for (double t = 0.1; t <= progress; t += 0.2) {
      final tg = measure.getTangentForOffset(measure.length * t);
      if (tg == null) continue;
      final dotPaint = Paint()
        ..color = color.withValues(alpha: 0.7 * progress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(tg.position, 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_BlueConnectorPainter old) => old.progress != progress;
}

class SectionConnector extends StatefulWidget {
  final double height;
  final Color color;

  const SectionConnector({
    super.key,
    this.height = 120,
    this.color = const Color(0xFF3B82F6),
  });

  @override
  State<SectionConnector> createState() => _SectionConnectorState();
}

class _SectionConnectorState extends State<SectionConnector>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _prog;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _prog = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _prog,
        builder: (_, __) => SizedBox(
          height: widget.height,
          child: CustomPaint(
            painter: _BlueConnectorPainter(
              progress: 0.5 + 0.5 * _prog.value,
              color: widget.color,
            ),
            size: Size.infinite,
          ),
        ),
      );
}
