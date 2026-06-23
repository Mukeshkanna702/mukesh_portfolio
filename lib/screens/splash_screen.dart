import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../widgets/effects/particle_field.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  bool _navigated = false;

  late AnimationController _masterCtrl;
  late AnimationController _ambientCtrl;
  late AnimationController _glowCtrl;

  late Animation<double> _bgFade;
  late Animation<double> _ringScale;
  late Animation<double> _logoFade;
  late Animation<double> _nameReveal;
  late Animation<double> _shimmer;
  late Animation<double> _tagReveal;
  late Animation<double> _badgesReveal;
  late Animation<double> _progressFill;
  late Animation<double> _exitFade;

  @override
  void initState() {
    super.initState();

    _masterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _bgFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.00, 0.12, curve: Curves.easeOut),
    );
    _ringScale = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.10, 0.42, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.22, 0.50, curve: Curves.easeOut),
    );
    _nameReveal = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.38, 0.62, curve: Curves.easeOutCubic),
    );
    _shimmer = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.50, 0.68, curve: Curves.easeInOut),
    );
    _tagReveal = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.58, 0.76, curve: Curves.easeOut),
    );
    _badgesReveal = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.70, 0.86, curve: Curves.easeOut),
    );
    _progressFill = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.03, 0.90, curve: Curves.easeInOut),
    );
    _exitFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.85, 1.0, curve: Curves.easeIn),
    );

    _masterCtrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _navigate();
    });
    _masterCtrl.forward();
  }

  void _navigate() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  void _skip() {
    if (_navigated) return;
    _masterCtrl.stop();
    _navigate();
  }

  @override
  void dispose() {
    _masterCtrl.dispose();
    _ambientCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 1024;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: GestureDetector(
        onTap: _skip,
        child: AnimatedBuilder(
          animation: Listenable.merge([_masterCtrl, _ambientCtrl, _glowCtrl]),
          builder: (context, _) {
            final exitOpacity = (1.0 - _exitFade.value).clamp(0.0, 1.0);
            return Opacity(
              opacity: exitOpacity,
              child: SizedBox.expand(
                child: Stack(
                  children: [
                    // Aurora background
                    const Positioned.fill(child: ColoredBox(color: AppColors.darkBg)),
                    Positioned.fill(
                      child: Opacity(
                        opacity: _bgFade.value,
                        child: CustomPaint(
                          painter: _SplashBgPainter(t: _ambientCtrl.value),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                    // Particle field
                    Positioned.fill(
                      child: Opacity(
                        opacity: (_bgFade.value * 0.28).clamp(0.0, 1.0),
                        child: const ParticleField(),
                      ),
                    ),
                    // Central content
                    Center(child: _buildContent(isDesktop)),
                    // Progress bar
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      child: _buildProgressBar(),
                    ),
                    // Skip hint
                    Positioned(
                      bottom: 22, right: 28,
                      child: Opacity(
                        opacity: (_badgesReveal.value * 0.6).clamp(0.0, 1.0),
                        child: Text(
                          'TAP TO SKIP',
                          style: AppTypography.sectionTag().copyWith(
                            color: AppColors.textMuted.withValues(alpha: 0.4),
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ),
                    // Studio label
                    Positioned(
                      bottom: 22, left: 28,
                      child: Opacity(
                        opacity: (_badgesReveal.value * 0.5).clamp(0.0, 1.0),
                        child: Text(
                          'TECTALIK STUDIO',
                          style: AppTypography.monoLabel().copyWith(
                            color: AppColors.textMuted.withValues(alpha: 0.35),
                            fontSize: 9,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Content column ───────────────────────────────────────────────────────────

  Widget _buildContent(bool isDesktop) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLogoSection(isDesktop),
        SizedBox(height: isDesktop ? 36 : 28),
        _buildNameSection(isDesktop),
        const SizedBox(height: 14),
        _buildTaglineSection(),
        SizedBox(height: isDesktop ? 28 : 22),
        _buildBadgesSection(),
      ],
    );
  }

  // ── Logo mark with orbit + glow ───────────────────────────────────────────

  Widget _buildLogoSection(bool isDesktop) {
    final logoSize = isDesktop ? 160.0 : 130.0;
    final orbitSize = logoSize + 120.0;

    return SizedBox(
      width: orbitSize,
      height: orbitSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Breathing glow behind everything
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(
                      alpha: (0.20 + 0.14 * _glowCtrl.value) *
                          _logoFade.value.clamp(0.0, 1.0),
                    ),
                    blurRadius: 90 + 45 * _glowCtrl.value,
                    spreadRadius: 12 * _glowCtrl.value,
                  ),
                  BoxShadow(
                    color: AppColors.indigoAccent.withValues(
                      alpha: (0.12 + 0.08 * _glowCtrl.value) *
                          _logoFade.value.clamp(0.0, 1.0),
                    ),
                    blurRadius: 130 + 24 * _glowCtrl.value,
                  ),
                ],
              ),
            ),
          ),
          // Orbiting particles
          CustomPaint(
            size: Size(orbitSize, orbitSize),
            painter: _OrbitPainter(
              t: _ambientCtrl.value,
              opacity: _logoFade.value.clamp(0.0, 1.0),
            ),
          ),
          // Logo ring
          Transform.scale(
            scale: _ringScale.value.clamp(0.0, 1.05),
            child: Opacity(
              opacity: _logoFade.value.clamp(0.0, 1.0),
              child: _buildLogoRing(logoSize, isDesktop ? 52.0 : 42.0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoRing(double size, double fontSize) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.indigoAccent,
            AppColors.primaryBlue,
            AppColors.accentCyan,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x553D156B),
            blurRadius: 28,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(3.5),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.darkBg2,
          ),
          child: Center(
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.indigoAccent,
                  AppColors.primaryBlue,
                  AppColors.accentCyan,
                ],
              ).createShader(bounds),
              blendMode: BlendMode.srcIn,
              child: Text(
                'MK',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -2.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Name with cosmic gradient + shimmer sweep ─────────────────────────────

  Widget _buildNameSection(bool isDesktop) {
    final nameStyle = GoogleFonts.spaceGrotesk(
      fontSize: isDesktop ? 58.0 : 40.0,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      letterSpacing: -2.0,
      height: 1.0,
    );

    return ClipRect(
      child: Transform.translate(
        offset: Offset(0, (1.0 - _nameReveal.value) * 72),
        child: Opacity(
          opacity: _nameReveal.value.clamp(0.0, 1.0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Base: cosmic gradient text
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.cosmicGradient.createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: Text('Mukesh Kanna G', style: nameStyle),
              ),
              // Shimmer sweep
              ShaderMask(
                shaderCallback: (bounds) {
                  final pos = -1.5 + 3.0 * _shimmer.value;
                  return LinearGradient(
                    begin: Alignment(pos - 0.7, 0),
                    end: Alignment(pos + 0.7, 0),
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcATop,
                child: Text(
                  'Mukesh Kanna G',
                  style: nameStyle.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Role tagline ──────────────────────────────────────────────────────────

  Widget _buildTaglineSection() {
    return Opacity(
      opacity: _tagReveal.value.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1.0 - _tagReveal.value) * 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20, height: 1.5,
              decoration:
                  const BoxDecoration(gradient: AppColors.blueGradient),
            ),
            const SizedBox(width: 12),
            Text(
              'FLUTTER DEVELOPER & MOBILE ARCHITECT',
              style: AppTypography.sectionTag().copyWith(fontSize: 10),
            ),
            const SizedBox(width: 12),
            Container(
              width: 20, height: 1.5,
              decoration:
                  const BoxDecoration(gradient: AppColors.blueGradient),
            ),
          ],
        ),
      ),
    );
  }

  // ── Status badges ─────────────────────────────────────────────────────────

  Widget _buildBadgesSection() {
    final v = _badgesReveal.value.clamp(0.0, 1.0);
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, (1.0 - v) * 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _availableBadge(),
            const SizedBox(width: 10),
            _techBadge('Flutter', AppColors.accentCyan),
            const SizedBox(width: 8),
            _techBadge('Dart', AppColors.primaryBlue),
            const SizedBox(width: 8),
            _techBadge('BLoC', AppColors.indigoAccent),
          ],
        ),
      ),
    );
  }

  Widget _availableBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.accentCyan.withValues(alpha: 0.10),
        border: Border.all(
          color: AppColors.accentCyan.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentCyan,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentCyan
                      .withValues(alpha: 0.5 + 0.4 * _glowCtrl.value),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Available for opportunities',
            style: AppTypography.labelS().copyWith(
              color: AppColors.accentCyan,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _techBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        label,
        style: AppTypography.monoLabel().copyWith(color: color, fontSize: 10),
      ),
    );
  }

  // ── Progress bar ──────────────────────────────────────────────────────────

  Widget _buildProgressBar() {
    return LayoutBuilder(
      builder: (_, constraints) => SizedBox(
        height: 2,
        child: Stack(
          children: [
            Container(color: Colors.transparent, width: double.infinity),
            Container(
              width: constraints.maxWidth * _progressFill.value,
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

// ── Aurora + beam background painter ─────────────────────────────────────────

class _SplashBgPainter extends CustomPainter {
  final double t;

  const _SplashBgPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    _blob(canvas, size,
        cx: size.width * (0.12 + 0.06 * math.sin(t * math.pi * 2)),
        cy: size.height * (0.22 + 0.05 * math.cos(t * math.pi * 2 * 0.7)),
        r: size.width * 0.44,
        color: const Color(0xFF3D156B),
        opacity: 0.14);
    _blob(canvas, size,
        cx: size.width * (0.82 + 0.04 * math.cos(t * math.pi * 2 * 1.3)),
        cy: size.height * (0.20 + 0.07 * math.sin(t * math.pi * 2 * 0.9)),
        r: size.width * 0.36,
        color: const Color(0xFFDF3562),
        opacity: 0.10);
    _blob(canvas, size,
        cx: size.width * (0.48 + 0.07 * math.sin(t * math.pi * 2 * 0.8)),
        cy: size.height * (0.70 + 0.06 * math.cos(t * math.pi * 2 * 1.1)),
        r: size.width * 0.30,
        color: const Color(0xFFFEB97E),
        opacity: 0.08);
    _blob(canvas, size,
        cx: size.width * 0.88,
        cy: size.height * 0.82,
        r: size.width * 0.22,
        color: const Color(0xFF7B1FA2),
        opacity: 0.06);

    _beam(canvas, size,
        progress: (t * 0.22) % 1.0, opacity: 0.022, angle: 0.35, width: 90);
    _beam(canvas, size,
        progress: (t * 0.14 + 0.55) % 1.0,
        opacity: 0.016,
        angle: -0.28,
        width: 65);
  }

  void _blob(Canvas canvas, Size size,
      {required double cx,
      required double cy,
      required double r,
      required Color color,
      required double opacity}) {
    final pulse = 0.85 + 0.15 * math.sin(t * math.pi * 2);
    final er = r * pulse;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
        stops: const [0, 1],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: er));
    canvas.drawCircle(Offset(cx, cy), er, paint);
  }

  void _beam(Canvas canvas, Size size,
      {required double progress,
      required double opacity,
      required double angle,
      required double width}) {
    final sweepX = size.width * -0.2 + size.width * 1.4 * progress;
    canvas.save();
    canvas.translate(sweepX, size.height * 0.5);
    canvas.rotate(angle);
    final rect = Rect.fromLTWH(-width / 2, -size.height, width, size.height * 2);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: opacity),
          Colors.white.withValues(alpha: opacity),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SplashBgPainter old) => old.t != t;
}

// ── Orbiting particles painter ────────────────────────────────────────────────

class _OrbitPainter extends CustomPainter {
  final double t;
  final double opacity;

  const _OrbitPainter({required this.t, required this.opacity});

  static const _colors = [
    Color(0xFF3D156B),
    Color(0xFFDF3562),
    Color(0xFF7B1FA2),
    Color(0xFFC084FC),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.01) return;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final orbitR = size.width * 0.395;

    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2) + t * math.pi * 2;
      final x = cx + math.cos(angle) * orbitR;
      final y = cy + math.sin(angle) * orbitR;
      final color = _colors[i];
      final dotR = i.isEven ? 3.0 : 2.0;

      canvas.drawCircle(
        Offset(x, y),
        dotR * 2.5,
        Paint()
          ..color = color.withValues(alpha: 0.28 * opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        Offset(x, y),
        dotR,
        Paint()..color = color.withValues(alpha: 0.90 * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.t != t || old.opacity != opacity;
}
