import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Premium phone showcase with real screenshot carousel.
/// Displays actual app screenshots inside a high-fidelity device frame.
class PhoneShowcase extends StatefulWidget {
  final List<String> screenshots;
  final Color accentColor;
  final double width;
  final bool enableFloat;
  final Duration autoRotateDuration;

  const PhoneShowcase({
    super.key,
    required this.screenshots,
    required this.accentColor,
    this.width = 210,
    this.enableFloat = true,
    this.autoRotateDuration = const Duration(seconds: 3),
  });

  @override
  State<PhoneShowcase> createState() => _PhoneShowcaseState();
}

class _PhoneShowcaseState extends State<PhoneShowcase>
    with TickerProviderStateMixin {
  late AnimationController _floatCtrl;
  late AnimationController _rotateCtrl;
  late Animation<double> _float;
  late PageController _pageCtrl;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();

    if (widget.enableFloat) {
      _floatCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2800),
      )..repeat(reverse: true);
      _float = CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut);
    }

    if (widget.screenshots.length > 1) {
      _rotateCtrl = AnimationController(
        vsync: this,
        duration: widget.autoRotateDuration,
      );
      _rotateCtrl.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _nextPage();
          _rotateCtrl.reset();
          _rotateCtrl.forward();
        }
      });
      _rotateCtrl.forward();
    }
  }

  void _nextPage() {
    if (!mounted || widget.screenshots.isEmpty) return;
    final next = (_currentPage + 1) % widget.screenshots.length;
    _pageCtrl.animateToPage(
      next,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
    setState(() => _currentPage = next);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    if (widget.enableFloat) _floatCtrl.dispose();
    if (widget.screenshots.length > 1) _rotateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.width * 2.16;

    Widget phone = SizedBox(
      width: widget.width,
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow behind phone
          Container(
            width: widget.width,
            height: h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.22),
                  blurRadius: 70,
                  spreadRadius: 12,
                ),
                BoxShadow(
                  color: const Color(0xFF22D3EE).withValues(alpha: 0.08),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
          // Phone frame
          Container(
            width: widget.width,
            height: h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(44),
              color: const Color(0xFF060B14),
              border: Border.all(
                color: widget.accentColor.withValues(alpha: 0.28),
                width: 2.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(41.5),
              child: Stack(
                children: [
                  // Screenshot carousel
                  widget.screenshots.isNotEmpty
                      ? PageView.builder(
                          controller: _pageCtrl,
                          itemCount: widget.screenshots.length,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (_, i) => Image.asset(
                            widget.screenshots[i],
                            fit: BoxFit.cover,
                            width: widget.width,
                            height: h,
                            errorBuilder: (_, __, ___) => _colorPlaceholder(),
                          ),
                        )
                      : _colorPlaceholder(),

                  // Notch overlay
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: _notch(),
                  ),

                  // Page indicator
                  if (widget.screenshots.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: _pageIndicator(),
                    ),
                ],
              ),
            ),
          ),
          // Side button details
          Positioned(
            right: -2,
            top: h * 0.28,
            child: Container(
              width: 3,
              height: h * 0.12,
              decoration: BoxDecoration(
                color: widget.accentColor.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            left: -2,
            top: h * 0.22,
            child: Column(
              children: [
                Container(
                  width: 3, height: h * 0.06,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: h * 0.015),
                Container(
                  width: 3, height: h * 0.09,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: h * 0.015),
                Container(
                  width: 3, height: h * 0.09,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          // Glass sheen
          Positioned(
            top: 8, left: 14,
            child: Container(
              width: widget.width * 0.3,
              height: h * 0.18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.07),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (widget.enableFloat) {
      phone = AnimatedBuilder(
        animation: _float,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -10 + _float.value * 10),
          child: child,
        ),
        child: phone,
      );
    }

    return phone
        .animate()
        .fadeIn(duration: 900.ms, delay: 300.ms)
        .slideX(begin: 0.15, end: 0, duration: 900.ms, curve: Curves.easeOutCubic);
  }

  Widget _notch() {
    return Container(
      height: 34,
      color: const Color(0xFF000000),
      child: Center(
        child: Container(
          width: 110,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _pageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.screenshots.length,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: i == _currentPage ? 16 : 5,
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: i == _currentPage
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }

  Widget _colorPlaceholder() {
    return Container(
      color: const Color(0xFF050B1A),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    widget.accentColor,
                    widget.accentColor.withValues(alpha: 0.6),
                  ],
                ),
              ),
              child: const Icon(Icons.phone_iphone_rounded, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              'Screenshot\ncoming soon',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Legacy alias — kept for backward compat
class PhoneMockup extends PhoneShowcase {
  const PhoneMockup({
    super.key,
    String appName = '',
    String initials = '',
    Color accentColor = const Color(0xFF3B82F6),
    double width = 200,
  }) : super(
          screenshots: const [],
          accentColor: accentColor,
          width: width,
        );
}
