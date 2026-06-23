import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_assets.dart';
import '../widgets/common/gold_button.dart';
import '../core/background/background_config.dart';
import '../widgets/background/premium_background.dart';
import '../widgets/effects/particle_field.dart';
import '../widgets/effects/phone_mockup.dart';
import '../widgets/effects/floating_geometry.dart';
import '../widgets/effects/scroll_parallax.dart';
import '../responsive/device_type.dart';

class HeroSection extends StatefulWidget {
  final VoidCallback? onViewWork;
  final VoidCallback? onGetInTouch;
  final ScrollController? scrollController;

  const HeroSection({
    super.key,
    this.onViewWork,
    this.onGetInTouch,
    this.scrollController,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  late AnimationController _scrollCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _parallaxCtrl;

  // Mouse parallax — smoothly follows cursor
  Offset _targetMouse = Offset.zero;
  Offset _mouse = Offset.zero;

  @override
  void initState() {
    super.initState();
    _scrollCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Ticker-driven smooth parallax
    _parallaxCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
    _parallaxCtrl.addListener(_smoothParallax);
  }

  void _smoothParallax() {
    if (!mounted) return;
    // Lerp current toward target for buttery smoothness
    final next = Offset.lerp(_mouse, _targetMouse, 0.06)!;
    if ((next - _mouse).distance > 0.001) {
      setState(() => _mouse = next);
    }
  }

  void _onMouseMove(PointerHoverEvent event) {
    final size = MediaQuery.of(context).size;
    _targetMouse = Offset(
      (event.position.dx / size.width - 0.5),
      (event.position.dy / size.height - 0.5),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _glowCtrl.dispose();
    _parallaxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = DeviceTypeHelper.isDesktop(context);
    final size = MediaQuery.of(context).size;

    return SizedBox(
      height: size.height,
      width: size.width,
      child: PremiumBackground(
        config: BackgroundConfig.hero,
        child: MouseRegion(
          onHover: isDesktop ? _onMouseMove : null,
          child: Stack(
            children: [
              const Positioned.fill(child: ParticleField()),
              // 3D wireframe geometry — behind spotlight
              if (isDesktop)
                Positioned.fill(
                  child: FloatingGeometry(mouseOffset: _mouse),
                ),
              if (isDesktop) _buildCursorSpotlight(size),
              _buildContent(context, isDesktop, isDark),
              _buildScrollIndicator(isDark),
              if (isDesktop) _buildStatusBadge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isDesktop, bool isDark) {
    final sc = widget.scrollController;
    Widget textCol = _textContent(context, isDesktop, isDark);
    Widget showcase = _rightShowcase(isDark);

    // Scroll parallax: text rises slightly, showcase sinks slightly
    if (sc != null && isDesktop) {
      textCol = ScrollParallax(
        scrollController: sc,
        factor: -0.12, // text moves up slightly as user scrolls
        child: ScrollFadeOut(
          scrollController: sc,
          fadeStartPx: 60,
          fadeEndPx: 380,
          child: textCol,
        ),
      );
      showcase = ScrollParallax(
        scrollController: sc,
        factor: 0.08, // showcase sinks slightly
        child: showcase,
      );
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 72 : 24,
          vertical: 40,
        ),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 5, child: textCol),
                  const SizedBox(width: 32),
                  Expanded(flex: 5, child: showcase),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _textContent(context, isDesktop, isDark),
                    const SizedBox(height: 40),
                    SizedBox(
                      height: 460,
                      child: _rightShowcase(isDark),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _textContent(BuildContext context, bool isDesktop, bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment:
          isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        _tagline(isDesktop)
            .animate()
            .fadeIn(duration: 600.ms, delay: 200.ms)
            .slideY(begin: -0.3, end: 0),
        const SizedBox(height: 18),
        _singleLineName(context, isDesktop)
            .animate()
            .fadeIn(duration: 900.ms, delay: 400.ms)
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: 18),
        _typewriter(isDesktop, isDark)
            .animate()
            .fadeIn(duration: 600.ms, delay: 700.ms),
        const SizedBox(height: 18),
        _headline(isDesktop, isDark)
            .animate()
            .fadeIn(duration: 600.ms, delay: 900.ms)
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: 32),
        _ctaButtons(isDesktop)
            .animate()
            .fadeIn(duration: 600.ms, delay: 1100.ms)
            .slideY(begin: 0.3, end: 0),
        const SizedBox(height: 32),
        _socialRow(isDesktop, isDark)
            .animate()
            .fadeIn(duration: 600.ms, delay: 1300.ms),
      ],
    );
  }

  Widget _tagline(bool isDesktop) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24, height: 2,
          decoration: const BoxDecoration(gradient: AppColors.blueGradient),
        ),
        const SizedBox(width: 10),
        Text(
          'Flutter Developer & Mobile Architect',
          style: AppTypography.labelS().copyWith(
            color: AppColors.neonBlue,
            letterSpacing: 2.2,
            fontSize: isDesktop ? 12 : 10,
          ),
        ),
      ],
    );
  }

  // ── CINEMATIC NAME — wipe reveal left-to-right ───────────────────────────
  Widget _singleLineName(BuildContext context, bool isDesktop) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final nameWidget = FittedBox(
          fit: BoxFit.scaleDown,
          alignment: isDesktop ? Alignment.centerLeft : Alignment.center,
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFE8B4FF), Color(0xFF3D156B), Color(0xFFDF3562)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(Rect.fromLTWH(0, 0, 700, 100)),
            blendMode: BlendMode.srcIn,
            child: Text(
              'Mukesh Kanna G',
              maxLines: 1,
              softWrap: false,
              style: GoogleFonts.playfairDisplay(
                fontSize: isDesktop ? 86 : 62,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -2.0,
                height: 1.0,
              ),
            ),
          ),
        );

        // Cinematic clip-wipe reveal: text slides up FROM bottom of clip zone
        return ClipRect(
          child: nameWidget
              .animate(delay: 380.ms)
              .slideY(
                begin: 0.65,
                end: 0,
                duration: 980.ms,
                curve: const Cubic(0.16, 1.0, 0.3, 1.0),
              )
              .fadeIn(duration: 600.ms, curve: Curves.easeOut),
        );
      },
    );
  }

  Widget _typewriter(bool isDesktop, bool isDark) {
    final ts = AppTypography.headlineM().copyWith(
      color: isDark ? Colors.white : AppColors.lightTextPrimary,
      fontSize: isDesktop ? 19 : 15,
    );
    return SizedBox(
      height: 38,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('> ', style: ts.copyWith(color: AppColors.accentCyan, fontWeight: FontWeight.bold)),
          Flexible(
            child: AnimatedTextKit(
              animatedTexts: [
                TypewriterAnimatedText('Flutter Developer',
                    textStyle: ts, speed: const Duration(milliseconds: 80)),
                TypewriterAnimatedText('Mobile App Architect',
                    textStyle: ts, speed: const Duration(milliseconds: 80)),
                TypewriterAnimatedText('BLoC Architecture Expert',
                    textStyle: ts, speed: const Duration(milliseconds: 80)),
                TypewriterAnimatedText('Clean Code Enthusiast',
                    textStyle: ts, speed: const Duration(milliseconds: 80)),
              ],
              repeatForever: true,
              pause: const Duration(milliseconds: 1600),
              displayFullTextOnTap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headline(bool isDesktop, bool isDark) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: isDesktop ? 540 : double.infinity),
      child: Text(
        AppConstants.headline,
        style: AppTypography.bodyL().copyWith(
          color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
          height: 1.75,
          fontSize: isDesktop ? 16 : 14,
        ),
        textAlign: isDesktop ? TextAlign.left : TextAlign.center,
      ),
    );
  }

  Widget _ctaButtons(bool isDesktop) {
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      alignment: isDesktop ? WrapAlignment.start : WrapAlignment.center,
      children: [
        GoldButton(
          label: 'View My Work',
          onPressed: widget.onViewWork ?? () {},
          leading: const Icon(Icons.arrow_forward_rounded, size: 17, color: Colors.white),
        ),
        GoldButton(
          label: 'Get In Touch',
          onPressed: widget.onGetInTouch ?? () {},
          variant: GoldButtonVariant.secondary,
          leading: Icon(Icons.mail_outline_rounded, size: 17,
              color: AppColors.primaryBlue),
        ),
      ],
    );
  }

  Widget _socialRow(bool isDesktop, bool isDark) {
    final socials = [
      {'icon': Icons.code_rounded, 'label': 'GitHub', 'url': AppConstants.github},
      {'icon': Icons.work_outline_rounded, 'label': 'LinkedIn', 'url': AppConstants.linkedin},
      {'icon': Icons.alternate_email_rounded, 'label': 'Email', 'url': 'mailto:${AppConstants.email}'},
    ];
    return Row(
      mainAxisSize: isDesktop ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: isDesktop ? MainAxisAlignment.start : MainAxisAlignment.center,
      children: [
        for (int i = 0; i < socials.length; i++) ...[
          _SocialBtn(
            icon: socials[i]['icon'] as IconData,
            tooltip: socials[i]['label'] as String,
            onTap: () => _launch(socials[i]['url'] as String),
            isDark: isDark,
          ),
          const SizedBox(width: 8),
        ],
        const SizedBox(width: 8),
        _availableBadge(),
      ],
    );
  }

  Widget _availableBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0x1AFEB97E),
        border: Border.all(color: const Color(0x4DFEB97E)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFEB97E)),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 1200.ms),
          const SizedBox(width: 6),
          Text(
            'Available for opportunities',
            style: AppTypography.labelS().copyWith(
              color: AppColors.accentCyan,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── RIGHT SIDE — Real screenshot showcase with parallax ───────────────────
  Widget _rightShowcase(bool isDark) {
    return Center(
      child: Transform.translate(
        offset: Offset(-_mouse.dx * 26, -_mouse.dy * 20),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Ambient glow layer
            AnimatedBuilder(
              animation: _glowCtrl,
              builder: (_, __) => Container(
                width: 260, height: 480,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(44),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(
                        alpha: 0.07 + 0.06 * _glowCtrl.value,
                      ),
                      blurRadius: 100 + 20 * _glowCtrl.value,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),
            ),

            // Behind phone — second screenshot slightly rotated
            Positioned(
              right: -28,
              top: 20,
              child: Transform.rotate(
                angle: 0.12,
                child: Opacity(
                  opacity: 0.55,
                  child: PhoneShowcase(
                    screenshots: AppAssets.starr.skip(3).toList(),
                    accentColor: AppColors.indigoAccent,
                    width: 150,
                    enableFloat: false,
                  ),
                ),
              ),
            ),

            // Main phone — STARR screenshots carousel
            PhoneShowcase(
              screenshots: AppAssets.starr,
              accentColor: AppColors.primaryBlue,
              width: 200,
            ),

            // Floating metric badges with parallax
            Positioned(
              left: -20,
              top: 50,
              child: Transform.translate(
                offset: Offset(_mouse.dx * 18, _mouse.dy * 14),
                child: _metricBadge('3+', 'Apps\nShipped', AppColors.primaryBlue),
              ),
            ),
            Positioned(
              right: -10,
              top: 160,
              child: Transform.translate(
                offset: Offset(-_mouse.dx * 22, _mouse.dy * 16),
                child: _metricBadge('18+', 'Releases', AppColors.accentCyan),
              ),
            ),
            Positioned(
              left: 0,
              bottom: 70,
              child: Transform.translate(
                offset: Offset(_mouse.dx * 14, -_mouse.dy * 12),
                child: _metricBadge('2+', 'Years', AppColors.indigoAccent),
              ),
            ),

            // "PUBLISHED ON" badge
            Positioned(
              bottom: 20,
              right: 0,
              child: Transform.translate(
                offset: Offset(-_mouse.dx * 12, _mouse.dy * 9),
                child: _storeBadge(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBadge(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xE6160A2E),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 18),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: GoogleFonts.playfairDisplay(
                color: color, fontSize: 22, fontWeight: FontWeight.w800,
              )),
          Text(label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 9, height: 1.3,
              )),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: -8, duration: 2600.ms, curve: Curves.easeInOut)
        .animate()
        .fadeIn(duration: 800.ms, delay: 700.ms);
  }

  Widget _storeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xCC160A2E),
        border: Border.all(color: AppColors.blueBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'PUBLISHED ON',
            style: AppTypography.labelS().copyWith(
              color: AppColors.textMuted, fontSize: 8, letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.android_rounded, color: Color(0xFF3DDC84), size: 14),
              const SizedBox(width: 4),
              Text('Play Store',
                  style: AppTypography.labelS().copyWith(color: Colors.white, fontSize: 10)),
              const SizedBox(width: 10),
              const Icon(Icons.apple_rounded, color: Colors.white, size: 14),
              const SizedBox(width: 4),
              Text('App Store',
                  style: AppTypography.labelS().copyWith(color: Colors.white, fontSize: 10)),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: 1200.ms)
        .slideX(begin: 0.2, end: 0);
  }

  // ── Cursor spotlight — soft radial blue glow follows mouse ─────────────────
  Widget _buildCursorSpotlight(Size size) {
    final cx = (_mouse.dx + 0.5) * size.width;
    final cy = (_mouse.dy + 0.5) * size.height;
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _glowCtrl,
          builder: (_, __) => CustomPaint(
            painter: _SpotlightPainter(
              center: Offset(cx, cy),
              pulse: _glowCtrl.value,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScrollIndicator(bool isDark) {
    return Positioned(
      bottom: 28, left: 0, right: 0,
      child: AnimatedBuilder(
        animation: _scrollCtrl,
        builder: (_, child) => Opacity(
          opacity: (0.35 + _scrollCtrl.value * 0.65).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, _scrollCtrl.value * 8),
            child: child,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Scroll to explore',
              style: AppTypography.labelS().copyWith(
                color: isDark ? AppColors.textMuted : AppColors.lightTextMuted,
                letterSpacing: 2, fontSize: 10,
              ),
            ),
            const SizedBox(height: 6),
            Icon(Icons.keyboard_arrow_down_rounded,
                color: AppColors.primaryBlue, size: 22),
          ],
        ),
      ).animate().fadeIn(duration: 800.ms, delay: 1700.ms),
    );
  }

  Widget _buildStatusBadge() {
    return Positioned(
      top: 110, right: 28,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: const Color(0xE6160A2E),
          border: Border.all(color: AppColors.blueBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.accentCyan, size: 14),
            const SizedBox(width: 6),
            Text('Open to Work',
                style: AppTypography.labelS().copyWith(
                  color: AppColors.accentCyan, fontSize: 11, letterSpacing: 0.5,
                )),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 600.ms, delay: 1500.ms)
          .slideX(begin: 0.2, end: 0),
    );
  }
}

// ── Social button ─────────────────────────────────────────────────────────────

class _SocialBtn extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isDark;
  const _SocialBtn({required this.icon, required this.tooltip, required this.onTap, required this.isDark});

  @override
  State<_SocialBtn> createState() => _SocialBtnState();
}

class _SocialBtnState extends State<_SocialBtn> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hov = true),
        onExit: (_) => setState(() => _hov = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hov ? AppColors.blueTintGlass : AppColors.darkGlass,
              border: Border.all(
                color: _hov ? AppColors.neonBlue : AppColors.darkGlassBorder,
              ),
              boxShadow: _hov
                  ? [BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.2), blurRadius: 12)]
                  : [],
            ),
            child: Icon(
              widget.icon,
              color: _hov ? AppColors.neonBlue : AppColors.textSecondary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Cursor spotlight painter ──────────────────────────────────────────────────

class _SpotlightPainter extends CustomPainter {
  final Offset center;
  final double pulse; // 0..1 from _glowCtrl

  const _SpotlightPainter({required this.center, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = 320.0 + 60.0 * pulse;

    final gradient = RadialGradient(
      colors: [
        const Color(0x1A3D156B), // purple 10%
        const Color(0x0D3D156B), // purple 5%
        const Color(0x063D156B), // purple 2.4%
        Colors.transparent,
      ],
      stops: const [0.0, 0.35, 0.65, 1.0],
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()..shader = gradient.createShader(rect);

    canvas.drawCircle(center, radius, paint);

    // Subtle bright core
    final corePaint = Paint()
      ..color = Color.fromRGBO(61, 21, 107, 0.04 + 0.03 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(center, 80, corePaint);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.center != center || old.pulse != pulse;
}
