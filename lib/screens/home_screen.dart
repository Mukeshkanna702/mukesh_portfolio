import 'package:flutter/material.dart';
import '../widgets/navigation/premium_navbar.dart';
import '../widgets/common/design_style_switcher.dart';
import '../widgets/effects/cursor_follower.dart';
import '../widgets/effects/toast_system.dart';
import '../sections/hero_section.dart';
import '../sections/about_section.dart';
import '../sections/skills_section.dart';
import '../sections/experience_section.dart';
import '../sections/projects_section.dart';
import '../sections/achievements_section.dart';
import '../sections/testimonials_section.dart';
import '../sections/contact_section.dart';
import '../sections/footer_section.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  bool _showBackToTop = false;
  double _scrollProgress = 0.0;

  final GlobalKey _aboutKey      = GlobalKey();
  final GlobalKey _skillsKey     = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _projectsKey   = GlobalKey();
  final GlobalKey _contactKey    = GlobalKey();

  late AnimationController _fabCtrl;
  late Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();
    _fabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabScale = CurvedAnimation(parent: _fabCtrl, curve: Curves.easeOut);
    _scrollController.addListener(_onScroll);
    ThemeController.mode.addListener(_onThemeChange);
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final progress = maxExtent > 0 ? (offset / maxExtent).clamp(0.0, 1.0) : 0.0;
    final showFab = offset > 300;

    if (showFab != _showBackToTop) {
      showFab ? _fabCtrl.forward() : _fabCtrl.reverse();
    }
    setState(() {
      _scrollProgress = progress;
      _showBackToTop = showFab;
    });
  }

  void _onThemeChange() => setState(() {});

  void _scrollToTop() => _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );

  void _scrollToSection(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
      alignment: 0.0,
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    ThemeController.mode.removeListener(_onThemeChange);
    _fabCtrl.dispose();
    super.dispose();
  }

  bool get _isDark => ThemeController.isDark;

  @override
  Widget build(BuildContext context) {
    // Initialize toast system so any section can call ToastManager.show()
    ToastManager.init(context);

    return Scaffold(
      backgroundColor: _isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CursorFollower(
        child: Stack(
        children: [
          // ── Scrollable content ───────────────────────────────────────────────
          ScrollConfiguration(
            behavior: _SmoothScrollBehavior(),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  HeroSection(
                    onViewWork: () => _scrollToSection(_aboutKey),
                    onGetInTouch: () => _scrollToSection(_contactKey),
                    scrollController: _scrollController,
                  ),
                  AboutSection(key: _aboutKey),
                  SkillsSection(key: _skillsKey),
                  ExperienceSection(key: _experienceKey),
                  ProjectsSection(key: _projectsKey),
                  const AchievementsSection(),
                  const TestimonialsSection(),
                  ContactSection(key: _contactKey),
                  FooterSection(
                    navLabels: const [
                      'About', 'Skills', 'Experience', 'Projects', 'Contact',
                    ],
                    navCallbacks: [
                      () => _scrollToSection(_aboutKey),
                      () => _scrollToSection(_skillsKey),
                      () => _scrollToSection(_experienceKey),
                      () => _scrollToSection(_projectsKey),
                      () => _scrollToSection(_contactKey),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Fixed navbar overlay ─────────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: PremiumNavbar(
              scrollController: _scrollController,
              sectionKeys: [
                _aboutKey,
                _skillsKey,
                _experienceKey,
                _projectsKey,
                _contactKey,
              ],
              isDark: _isDark,
              onThemeToggle: ThemeController.toggle,
            ),
          ),

          // ── Scroll progress bar ──────────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: _ScrollProgressBar(
              progress: _scrollProgress,
              isDark: _isDark,
            ),
          ),

          // ── Back to top FAB ──────────────────────────────────────────────────
          Positioned(
            bottom: 32, right: 32,
            child: ScaleTransition(
              scale: _fabScale,
              child: _BackToTopFab(onPressed: _scrollToTop),
            ),
          ),

          // ── Design style switcher ─────────────────────────────────────────────
          const Positioned(
            bottom: 32, left: 32,
            child: DesignStyleSwitcher(),
          ),
        ],
      ),
      ),
    );
  }
}

// ── Scroll Progress Bar ───────────────────────────────────────────────────────

class _ScrollProgressBar extends StatelessWidget {
  final double progress;
  final bool isDark;

  const _ScrollProgressBar({required this.progress, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: 2,
        child: Stack(
          children: [
            Container(color: Colors.transparent, width: double.infinity),
            AnimatedContainer(
              duration: const Duration(milliseconds: 50),
              width: constraints.maxWidth * progress,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.glowBlue,
                    AppColors.accentCyan,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Back to Top FAB ───────────────────────────────────────────────────────────

class _BackToTopFab extends StatefulWidget {
  final VoidCallback onPressed;
  const _BackToTopFab({required this.onPressed});

  @override
  State<_BackToTopFab> createState() => _BackToTopFabState();
}

class _BackToTopFabState extends State<_BackToTopFab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 52, height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _hovered ? AppColors.cyanGradient : AppColors.blueGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withValues(
                  alpha: _hovered ? 0.6 : 0.35,
                ),
                blurRadius: _hovered ? 24 : 14,
                spreadRadius: _hovered ? 3 : 1,
              ),
            ],
          ),
          child: const Icon(
            Icons.keyboard_arrow_up_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}

// ── Smooth Scroll Behavior ────────────────────────────────────────────────────

class _SmoothScrollBehavior extends ScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) =>
      child;
}
