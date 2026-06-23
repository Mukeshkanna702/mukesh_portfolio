import 'package:flutter/material.dart';

/// Translates [child] vertically based on scroll position.
/// Use to create multi-speed depth layers.
///
/// [factor] > 0 = element moves DOWN as user scrolls (parallax behind)
/// [factor] < 0 = element moves UP faster than content (parallax ahead)
class ScrollParallax extends StatefulWidget {
  final Widget child;
  final ScrollController scrollController;
  final double factor; // 0.2 = slow, 0.5 = medium, 0.8 = fast
  final double? maxOffset;

  const ScrollParallax({
    super.key,
    required this.child,
    required this.scrollController,
    this.factor = 0.3,
    this.maxOffset,
  });

  @override
  State<ScrollParallax> createState() => _ScrollParallaxState();
}

class _ScrollParallaxState extends State<ScrollParallax> {
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    double raw = widget.scrollController.offset * widget.factor;
    if (widget.maxOffset != null) {
      raw = raw.clamp(-widget.maxOffset!, widget.maxOffset!);
    }
    if ((raw - _offset).abs() > 0.1) setState(() => _offset = raw);
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, _offset),
      child: widget.child,
    );
  }
}

/// Opacity parallax — fades [child] as user scrolls past it.
/// Useful for hero section content that should fade out while scrolling.
class ScrollFadeOut extends StatefulWidget {
  final Widget child;
  final ScrollController scrollController;
  final double fadeStartPx; // scroll offset at which fading starts
  final double fadeEndPx;   // scroll offset at which fully transparent

  const ScrollFadeOut({
    super.key,
    required this.child,
    required this.scrollController,
    this.fadeStartPx = 100,
    this.fadeEndPx = 400,
  });

  @override
  State<ScrollFadeOut> createState() => _ScrollFadeOutState();
}

class _ScrollFadeOutState extends State<ScrollFadeOut> {
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final scroll = widget.scrollController.offset;
    final opacity = 1.0 -
        ((scroll - widget.fadeStartPx) /
                (widget.fadeEndPx - widget.fadeStartPx))
            .clamp(0.0, 1.0);
    if ((opacity - _opacity).abs() > 0.005) {
      setState(() => _opacity = opacity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(opacity: _opacity, child: widget.child);
  }
}

/// Scale parallax — grows [child] as user scrolls (zoom-in on scroll effect).
class ScrollScaleReveal extends StatefulWidget {
  final Widget child;
  final ScrollController scrollController;
  final double startScale;
  final double endScale;
  final double triggerAtPx;   // scroll offset to start
  final double completedAtPx; // scroll offset to finish

  const ScrollScaleReveal({
    super.key,
    required this.child,
    required this.scrollController,
    this.startScale = 0.9,
    this.endScale = 1.0,
    this.triggerAtPx = 0,
    this.completedAtPx = 300,
  });

  @override
  State<ScrollScaleReveal> createState() => _ScrollScaleRevealState();
}

class _ScrollScaleRevealState extends State<ScrollScaleReveal> {
  double _scale = 0;

  @override
  void initState() {
    super.initState();
    _scale = widget.startScale;
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final scroll = widget.scrollController.offset;
    final t = ((scroll - widget.triggerAtPx) /
            (widget.completedAtPx - widget.triggerAtPx))
        .clamp(0.0, 1.0);
    final scale =
        widget.startScale + (widget.endScale - widget.startScale) * t;
    if ((scale - _scale).abs() > 0.001) setState(() => _scale = scale);
  }

  @override
  Widget build(BuildContext context) {
    return Transform.scale(scale: _scale, child: widget.child);
  }
}
