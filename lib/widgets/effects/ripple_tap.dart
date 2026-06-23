import 'package:flutter/material.dart';

/// Wraps [child] with a premium ripple effect on tap.
/// The ripple expands from the tap position and fades out.
class RippleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color rippleColor;
  final double borderRadius;
  final bool enabled;

  const RippleTap({
    super.key,
    required this.child,
    this.onTap,
    this.rippleColor = const Color(0xFF3D156B),
    this.borderRadius = 12,
    this.enabled = true,
  });

  @override
  State<RippleTap> createState() => _RippleTapState();
}

class _RippleTapState extends State<RippleTap> with TickerProviderStateMixin {
  final List<_RippleEntry> _ripples = [];

  void _onTapDown(TapDownDetails details) {
    if (!widget.enabled) return;
    final entry = _RippleEntry(
      position: details.localPosition,
      ctrl: AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 520),
      ),
    );
    entry.ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        entry.ctrl.dispose();
        if (mounted) setState(() => _ripples.remove(entry));
      }
    });
    setState(() => _ripples.add(entry));
    entry.ctrl.forward();
  }

  @override
  void dispose() {
    for (final r in _ripples) {
      r.ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            widget.child,
            ..._ripples.map(
              (r) => Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: r.ctrl,
                    builder: (_, __) => CustomPaint(
                      painter: _RipplePainter(
                        position: r.position,
                        progress: r.anim.value,
                        color: widget.rippleColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RippleEntry {
  final Offset position;
  final AnimationController ctrl;
  late final Animation<double> anim;

  _RippleEntry({required this.position, required this.ctrl}) {
    anim = CurvedAnimation(parent: ctrl, curve: Curves.easeOutQuart);
  }
}

class _RipplePainter extends CustomPainter {
  final Offset position;
  final double progress;
  final Color color;

  const _RipplePainter({
    required this.position,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Max radius: distance from tap to the farthest corner
    final maxR = [
      (position - Offset.zero).distance,
      (position - Offset(size.width, 0)).distance,
      (position - Offset(0, size.height)).distance,
      (position - Offset(size.width, size.height)).distance,
    ].reduce((a, b) => a > b ? a : b);

    final radius = maxR * progress;
    final opacity = (1.0 - progress) * 0.18;

    final paint = Paint()
      ..color = color.withValues(alpha: opacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(position, radius, paint);
  }

  @override
  bool shouldRepaint(_RipplePainter old) =>
      old.progress != progress || old.position != position;
}
