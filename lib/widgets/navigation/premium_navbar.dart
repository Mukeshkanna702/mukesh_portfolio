import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_switcher.dart';
import '../../core/constants/app_assets.dart';
import '../../responsive/device_type.dart';

class PremiumNavbar extends StatefulWidget {
  final ScrollController scrollController;
  final List<GlobalKey> sectionKeys;
  final bool isDark;
  final VoidCallback onThemeToggle;

  const PremiumNavbar({
    super.key,
    required this.scrollController,
    required this.sectionKeys,
    required this.isDark,
    required this.onThemeToggle,
  });

  @override
  State<PremiumNavbar> createState() => _PremiumNavbarState();
}

class _PremiumNavbarState extends State<PremiumNavbar> {
  bool _scrolled = false;
  int _active = 0;
  bool _menuOpen = false;

  // Per-item GlobalKeys for the sliding indicator
  final List<GlobalKey> _itemKeys = List.generate(5, (_) => GlobalKey());

  // Indicator geometry (updated post-layout)
  double _indicatorLeft = 0;
  double _indicatorWidth = 60;
  bool _indicatorReady = false;

  // Hover index
  int _hovered = -1;

  final List<String> _labels = [
    'About', 'Skills', 'Experience', 'Projects', 'Contact',
  ];

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    // Measure positions after first layout
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureIndicator());
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final offset = widget.scrollController.offset;
    final newActive = offset < 400  ? 0
        : offset < 900  ? 1
        : offset < 1600 ? 2
        : offset < 2400 ? 3
        : offset < 3200 ? 4
        : 5;
    if (newActive != _active || (_scrolled != (offset > 20))) {
      setState(() {
        _scrolled = offset > 20;
        _active = newActive;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureIndicator());
    }
  }

  void _measureIndicator() {
    if (!mounted) return;
    final activeIdx = _active - 1;
    if (activeIdx < 0 || activeIdx >= _itemKeys.length) {
      if (mounted) setState(() => _indicatorReady = false);
      return;
    }
    final ctx = _itemKeys[activeIdx].currentContext;
    if (ctx == null) return;
    final navBox = context.findRenderObject() as RenderBox?;
    if (navBox == null) return;
    final itemBox = ctx.findRenderObject() as RenderBox?;
    if (itemBox == null) return;

    final itemPos = itemBox.localToGlobal(Offset.zero, ancestor: navBox);
    setState(() {
      _indicatorLeft = itemPos.dx;
      _indicatorWidth = itemBox.size.width;
      _indicatorReady = true;
    });
  }

  void _scrollTo(int index) {
    if (index >= widget.sectionKeys.length) return;
    final ctx = widget.sectionKeys[index].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
    setState(() => _menuOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeHelper.isMobile(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: _scrolled
          ? BoxDecoration(
              color: widget.isDark
                  ? const Color(0xE6030712)
                  : const Color(0xF0F8FAFC),
              border: Border(
                bottom: BorderSide(
                  color: widget.isDark
                      ? AppColors.darkGlassBorder
                      : AppColors.lightBorder,
                ),
              ),
            )
          : null,
      child: ClipRect(
        child: BackdropFilter(
          filter: _scrolled
              ? ImageFilter.blur(sigmaX: 20, sigmaY: 20)
              : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : 48,
                vertical: 14,
              ),
              child: isMobile ? _mobileBar(context) : _desktopBar(context),
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideY(begin: -0.5, end: 0, duration: 600.ms);
  }

  Widget _desktopBar(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          children: [
            _logo(),
            const Spacer(),
            // Nav items row — measure positions for the indicator
            ...List.generate(_labels.length, (i) => _navItem(i)),
            const SizedBox(width: 20),
            const ThemeSwitcher(),
            const SizedBox(width: 16),
            _ctaButton(),
          ],
        ),

        // Sliding active indicator pill
        if (_indicatorReady && _active > 0 && _active <= _labels.length)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            curve: const Cubic(0.34, 1.56, 0.64, 1.0),
            left: _indicatorLeft,
            bottom: -2,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: const Cubic(0.34, 1.56, 0.64, 1.0),
              width: _indicatorWidth,
              height: 2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [AppColors.primaryBlue, AppColors.accentCyan],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.6),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _mobileBar(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _logo(),
            const Spacer(),
            const ThemeSwitcher(),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => setState(() => _menuOpen = !_menuOpen),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.blueBorder),
                  borderRadius: BorderRadius.circular(8),
                  color: _menuOpen
                      ? const Color(0x143D156B)
                      : Colors.transparent,
                ),
                child: Icon(
                  _menuOpen ? Icons.close_rounded : Icons.menu_rounded,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        if (_menuOpen)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xF0160A2E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.darkGlassBorder),
            ),
            child: Column(
              children: List.generate(
                _labels.length,
                (i) => ListTile(
                  dense: true,
                  title: Text(
                    _labels[i],
                    style: AppTypography.navItem().copyWith(
                      color: _active == i + 1
                          ? AppColors.neonBlue
                          : AppColors.textSecondary,
                      fontWeight: _active == i + 1
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  onTap: () => _scrollTo(i),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.1, end: 0),
      ],
    );
  }

  Widget _logo() {
    return GestureDetector(
      onTap: () => widget.scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.35),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  AppAssets.profilePic,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.blueGradient,
                    ),
                    child: Center(
                      child: Text(
                        'MK',
                        style: AppTypography.labelL().copyWith(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Mukesh Kanna',
                  style: AppTypography.labelL().copyWith(
                    color: widget.isDark
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary,
                    letterSpacing: 0.5,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Flutter Developer',
                  style: AppTypography.labelS().copyWith(
                    color: AppColors.neonBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index) {
    final isActive  = _active == index + 1;
    final isHovered = _hovered == index;
    final highlight = isActive || isHovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = index),
      onExit:  (_) => setState(() => _hovered = -1),
      child: GestureDetector(
        key: _itemKeys[index],
        onTap: () => _scrollTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: highlight
                ? AppColors.blueTintGlass
                : Colors.transparent,
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: AppTypography.navItem().copyWith(
              color: highlight
                  ? AppColors.neonBlue
                  : (widget.isDark
                      ? AppColors.textSecondary
                      : AppColors.lightTextSecondary),
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(_labels[index]),
          ),
        ),
      ),
    );
  }

  Widget _ctaButton() {
    return _HoverCtaButton(onTap: () => _scrollTo(4));
  }
}

// ── CTA button with hover micro-animation ─────────────────────────────────────

class _HoverCtaButton extends StatefulWidget {
  final VoidCallback onTap;
  const _HoverCtaButton({required this.onTap});

  @override
  State<_HoverCtaButton> createState() => _HoverCtaButtonState();
}

class _HoverCtaButtonState extends State<_HoverCtaButton> {
  bool _hov = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hov = true),
      onExit:  (_) => setState(() { _hov = false; _pressed = false; }),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : (_hov ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 150),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              gradient: _hov
                  ? const LinearGradient(
                      colors: [AppColors.neonBlue, AppColors.primaryBlue])
                  : AppColors.blueGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(
                    alpha: _hov ? 0.55 : 0.35,
                  ),
                  blurRadius: _hov ? 24 : 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              'Hire Me',
              style: AppTypography.buttonL().copyWith(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
