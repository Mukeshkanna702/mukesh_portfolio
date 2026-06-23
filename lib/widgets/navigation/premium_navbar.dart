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

  final List<String> _labels = [
    'About', 'Skills', 'Experience', 'Projects', 'Contact',
  ];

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
    final offset = widget.scrollController.offset;
    setState(() {
      _scrolled = offset > 20;
      if (offset < 400) _active = 0;
      else if (offset < 900) _active = 1;
      else if (offset < 1600) _active = 2;
      else if (offset < 2400) _active = 3;
      else if (offset < 3200) _active = 4;
      else _active = 5;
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
              child: isMobile
                  ? _mobileBar(context)
                  : _desktopBar(context),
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
    return Row(
      children: [
        _logo(),
        const Spacer(),
        ...List.generate(_labels.length, (i) => _navItem(i)),
        const SizedBox(width: 20),
        const ThemeSwitcher(),
        const SizedBox(width: 16),
        _ctaButton(),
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
                      ? const Color(0x143B82F6)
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
              color: const Color(0xF00F172A),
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
    final isActive = _active == index + 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _scrollTo(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: isActive ? AppColors.blueTintGlass : Colors.transparent,
              border: isActive
                  ? Border.all(color: AppColors.blueBorder)
                  : null,
            ),
            child: Text(
              _labels[index],
              style: AppTypography.navItem().copyWith(
                color: isActive
                    ? AppColors.neonBlue
                    : (widget.isDark
                        ? AppColors.textSecondary
                        : AppColors.lightTextSecondary),
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ctaButton() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _scrollTo(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            gradient: AppColors.blueGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.35),
                blurRadius: 14,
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
    );
  }
}
