import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Overlays a premium ring cursor that lags behind the actual pointer.
/// Wrap [HomeScreen] (or any full-screen content) with this widget.
/// The system cursor remains visible; this adds a glowing companion ring.
class CursorFollower extends StatefulWidget {
  final Widget child;
  const CursorFollower({super.key, required this.child});

  @override
  State<CursorFollower> createState() => _CursorFollowerState();
}

class _CursorFollowerState extends State<CursorFollower>
    with SingleTickerProviderStateMixin {
  late _CursorData _data;
  late Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _data = _CursorData();
    _ticker = createTicker((_) => _data.tick())..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: (e) => _data.updateTarget(e.position, hover: true),
      onPointerMove:  (e) => _data.updateTarget(e.position, hover: false),
      onPointerDown:  (e) {
        _data.updateTarget(e.position, hover: false);
        _data.setPressed(true);
      },
      onPointerUp:    (_) => _data.setPressed(false),
      child: Stack(
        children: [
          widget.child,
          // Zero-rebuild cursor layer — repaints via ChangeNotifier only
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _CursorPainter(data: _data)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data model (ChangeNotifier drives CustomPainter repaints) ────────────────

class _CursorData extends ChangeNotifier {
  // Off-screen default so the ring doesn't flash at (0,0) on first frame
  Offset _target = const Offset(-200, -200);
  Offset _ring   = const Offset(-200, -200);
  bool   _pressed = false;
  bool   _hovering = false;
  double _burstProgress = 1.0; // 1 = fully decayed (not animating)
  double _ringRadius = _kRingNormal;

  static const double _kRingNormal = 18.0;
  static const double _kRingHover  = 28.0;
  static const double _kRingPress  = 12.0;

  void updateTarget(Offset pos, {required bool hover}) {
    _target = pos;
    _hovering = hover;
    notifyListeners();
  }

  void setPressed(bool v) {
    _pressed = v;
    if (v) _burstProgress = 0.0;
    notifyListeners();
  }

  void tick() {
    bool changed = false;

    // Smooth ring position — lerp 10% each frame
    final dx = _target.dx - _ring.dx;
    final dy = _target.dy - _ring.dy;
    if (dx.abs() > 0.08 || dy.abs() > 0.08) {
      _ring = Offset(_ring.dx + dx * 0.10, _ring.dy + dy * 0.10);
      changed = true;
    }

    // Target ring radius
    final targetRadius = _pressed
        ? _kRingPress
        : (_hovering ? _kRingHover : _kRingNormal);
    if ((_ringRadius - targetRadius).abs() > 0.1) {
      _ringRadius += (targetRadius - _ringRadius) * 0.14;
      changed = true;
    }

    // Burst animation
    if (_burstProgress < 1.0) {
      _burstProgress = (_burstProgress + 0.045).clamp(0.0, 1.0);
      changed = true;
    }

    if (changed) notifyListeners();
  }

  Offset get dot    => _target;
  Offset get ring   => _ring;
  bool get pressed  => _pressed;
  double get radius => _ringRadius;
  double get burst  => _burstProgress;
}

// ── Painter — only repaints via _CursorData notifier ─────────────────────────

class _CursorPainter extends CustomPainter {
  final _CursorData data;

  _CursorPainter({required this.data}) : super(repaint: data);

  @override
  void paint(Canvas canvas, Size size) {
    final dot    = data.dot;
    final ring   = data.ring;
    final radius = data.radius;
    final burst  = data.burst;

    // Off-screen guard
    if (dot.dx < -100) return;

    // ── Glow aura (ring position) ─────────────────────────────────────────────
    final auraPaint = Paint()
      ..color = const Color(0xFF3D156B).withValues(alpha: 0.07)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(ring, radius + 12, auraPaint);

    // ── Ring stroke ───────────────────────────────────────────────────────────
    final ringPaint = Paint()
      ..color = const Color(0xFFC084FC).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(ring, radius, ringPaint);

    // ── Click burst ───────────────────────────────────────────────────────────
    if (burst < 1.0) {
      // Ease-out curve for burst
      final t = 1.0 - (1.0 - burst) * (1.0 - burst);
      final burstPaint = Paint()
        ..color = const Color(0xFF3D156B).withValues(alpha: (1.0 - t) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawCircle(dot, 40.0 * t, burstPaint);

      // Second inner burst (different speed)
      final t2 = (burst * 1.4).clamp(0.0, 1.0);
      final burstPaint2 = Paint()
        ..color = const Color(0xFFDF3562).withValues(alpha: (1.0 - t2) * 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawCircle(dot, 24.0 * t2, burstPaint2);
    }

    // ── Center dot (exact mouse position) ────────────────────────────────────
    final dotOpacity = data.pressed ? 0.55 : 0.80;
    final dotRadius  = data.pressed ? 2.0 : 3.0;
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: dotOpacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(dot, dotRadius, dotPaint);

    // Dot glow
    final dotGlowPaint = Paint()
      ..color = const Color(0xFFE8B4FF).withValues(alpha: 0.30)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(dot, 6, dotGlowPaint);
  }

  @override
  bool shouldRepaint(_CursorPainter old) => old.data != data;
}
