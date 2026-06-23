import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../core/constants/app_assets.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/section_title.dart';
import '../widgets/effects/section_connector.dart';
import '../responsive/device_type.dart';
import '../responsive/responsive_builder.dart';
import '../core/constants/app_constants.dart';

class _Stat {
  final String value;
  final String label;
  final IconData icon;
  const _Stat({required this.value, required this.label, required this.icon});
}

class _Trait {
  final IconData icon;
  final String label;
  const _Trait({required this.icon, required this.label});
}

// ─── About Section ────────────────────────────────────────────────────────────

class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> with TickerProviderStateMixin {
  bool _visible = false;

  static const List<_Stat> _stats = [
    _Stat(value: '2+',  label: 'Years Experience',    icon: Icons.workspace_premium_rounded),
    _Stat(value: '3',   label: 'Live Apps',            icon: Icons.phone_iphone_rounded),
    _Stat(value: '18+', label: 'Releases',             icon: Icons.rocket_launch_rounded),
    _Stat(value: '98%', label: 'Crash-Free Sessions',  icon: Icons.shield_rounded),
  ];

  static const List<_Trait> _traits = [
    _Trait(icon: Icons.architecture_rounded,    label: 'Clean Architecture'),
    _Trait(icon: Icons.speed_rounded,           label: 'Performance Focused'),
    _Trait(icon: Icons.palette_rounded,         label: 'UI/UX Passionate'),
    _Trait(icon: Icons.store_rounded,           label: 'App Store Experienced'),
    _Trait(icon: Icons.diversity_3_rounded,     label: 'Team Collaborator'),
    _Trait(icon: Icons.auto_awesome_rounded,    label: 'Continuous Learner'),
  ];

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.12) {
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return VisibilityDetector(
      key: const Key('about-section'),
      onVisibilityChanged: _onVisibilityChanged,
      child: Container(
        color: isDark ? AppColors.primaryBlack : AppColors.lightBg,
        child: Column(
          children: [
            SectionWrapper(
              child: ResponsiveBuilder(
                builder: (context, deviceType, size) {
                  final isTabletOrBelow = DeviceTypeHelper.isTabletOrBelow(context);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: SectionTitle(
                          tag: 'ABOUT ME',
                          title: 'The Engineer Behind the Apps',
                          alignment: CrossAxisAlignment.center,
                          animate: _visible,
                        ),
                      ),
                      const SizedBox(height: 64),
                      if (isTabletOrBelow)
                        _MobileLayout(visible: _visible, stats: _stats, traits: _traits)
                      else
                        _DesktopLayout(visible: _visible, stats: _stats, traits: _traits),
                    ],
                  );
                },
              ),
            ),
            const SectionConnector(height: 120),
          ],
        ),
      ),
    );
  }
}

// ─── Desktop Layout ───────────────────────────────────────────────────────────

class _DesktopLayout extends StatelessWidget {
  final bool visible;
  final List<_Stat> stats;
  final List<_Trait> traits;
  const _DesktopLayout({required this.visible, required this.stats, required this.traits});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: Photo + Bio + Traits + Education
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfilePhoto(visible: visible),
              const SizedBox(height: 36),
              _BioBlock(visible: visible),
              const SizedBox(height: 36),
              _TraitsGrid(visible: visible, traits: traits),
              const SizedBox(height: 36),
              _EducationCard(visible: visible),
            ],
          ),
        ),
        const SizedBox(width: 64),
        // Right: Stats
        Expanded(
          flex: 4,
          child: _StatsGrid(visible: visible, stats: stats),
        ),
      ],
    );
  }
}

// ─── Mobile Layout ────────────────────────────────────────────────────────────

class _MobileLayout extends StatelessWidget {
  final bool visible;
  final List<_Stat> stats;
  final List<_Trait> traits;
  const _MobileLayout({required this.visible, required this.stats, required this.traits});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _ProfilePhoto(visible: visible, centered: true),
        const SizedBox(height: 36),
        _BioBlock(visible: visible),
        const SizedBox(height: 36),
        _StatsGrid(visible: visible, stats: stats),
        const SizedBox(height: 36),
        _TraitsGrid(visible: visible, traits: traits),
        const SizedBox(height: 36),
        _EducationCard(visible: visible),
      ],
    );
  }
}

// ─── Profile Photo ────────────────────────────────────────────────────────────

class _ProfilePhoto extends StatefulWidget {
  final bool visible;
  final bool centered;
  const _ProfilePhoto({required this.visible, this.centered = false});

  @override
  State<_ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<_ProfilePhoto> with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
    _float = CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget photo = AnimatedBuilder(
      animation: _float,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -6 + _float.value * 6),
        child: child,
      ),
      child: _buildPhoto(context),
    );

    if (!widget.visible) return photo;

    return photo
        .animate()
        .fadeIn(duration: 800.ms, delay: 100.ms)
        .slideX(begin: -0.1, end: 0, duration: 700.ms, curve: Curves.easeOut);
  }

  Widget _buildPhoto(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: widget.centered ? Alignment.center : Alignment.centerLeft,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Outer glow ring
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.25),
                  blurRadius: 48,
                  spreadRadius: 8,
                ),
                BoxShadow(
                  color: AppColors.accentCyan.withValues(alpha: 0.10),
                  blurRadius: 80,
                  spreadRadius: 16,
                ),
              ],
            ),
          ),

          // Animated gradient border ring
          _AnimatedRing(size: 180),

          // Inner photo
          Positioned(
            top: 4, left: 4,
            child: Container(
              width: 172,
              height: 172,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: ClipOval(
                child: Image.asset(
                  AppAssets.profilePic,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.darkSurface,
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.primaryBlue, size: 64),
                  ),
                ),
              ),
            ),
          ),

          // Glass sheen overlay
          Positioned(
            top: 4, left: 4,
            child: Container(
              width: 172,
              height: 172,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.center,
                  colors: [
                    Colors.white.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // "Flutter Developer" badge
          Positioned(
            bottom: -10, right: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: isDark ? const Color(0xE60F172A) : Colors.white,
                border: Border.all(color: AppColors.blueBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accentCyan,
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.3, 1.3),
                        duration: 1200.ms,
                      ),
                  const SizedBox(width: 7),
                  Text(
                    'Flutter Dev',
                    style: AppTypography.labelS().copyWith(
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Gradient ring that slowly rotates
class _AnimatedRing extends StatefulWidget {
  final double size;
  const _AnimatedRing({required this.size});

  @override
  State<_AnimatedRing> createState() => _AnimatedRingState();
}

class _AnimatedRingState extends State<_AnimatedRing> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.rotate(
        angle: _ctrl.value * 6.28,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const SweepGradient(
              colors: [
                Color(0xFF3B82F6),
                Color(0xFF22D3EE),
                Color(0xFF6366F1),
                Color(0xFF3B82F6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Bio Block ────────────────────────────────────────────────────────────────

class _BioBlock extends StatelessWidget {
  final bool visible;
  const _BioBlock({required this.visible});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40, height: 3,
          decoration: const BoxDecoration(gradient: AppColors.blueGradient),
        ),
        const SizedBox(height: 24),
        Text(
          'Crafting Experiences, Not Just Code',
          style: AppTypography.headlineM().copyWith(
            color: isDark ? AppColors.textWhite : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          AppConstants.summary,
          style: AppTypography.bodyL().copyWith(
            color: isDark ? AppColors.textSecondary : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Based in ${AppConstants.location}, I specialize in building scalable, '
          'high-performance Flutter applications for Android and iOS. '
          'My engineering philosophy centers on clean architecture, pixel-perfect UI, '
          'and delivering a crash-free experience — backed by real production metrics '
          'from apps on both Google Play and the Apple App Store.',
          style: AppTypography.bodyM().copyWith(
            color: isDark ? AppColors.textMuted : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Currently engineering premium mobile solutions at ${AppConstants.company}, '
          'contributing across the full mobile development lifecycle — '
          'from architecture decisions and CI/CD pipelines to App Store submissions '
          'and post-launch monitoring.',
          style: AppTypography.bodyM().copyWith(
            color: isDark ? AppColors.textMuted : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );

    if (!visible) return content;
    return content
        .animate()
        .fadeIn(delay: 200.ms, duration: 700.ms, curve: Curves.easeOut)
        .slideX(begin: -0.08, end: 0, delay: 200.ms, duration: 700.ms, curve: Curves.easeOut);
  }
}

// ─── Traits Grid ─────────────────────────────────────────────────────────────

class _TraitsGrid extends StatelessWidget {
  final bool visible;
  final List<_Trait> traits;
  const _TraitsGrid({required this.visible, required this.traits});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(traits.length, (i) {
        Widget chip = _TraitChip(icon: traits[i].icon, label: traits[i].label);
        if (!visible) return chip;
        return chip
            .animate()
            .fadeIn(delay: Duration(milliseconds: 300 + i * 80), duration: 500.ms)
            .scale(
              begin: const Offset(0.85, 0.85),
              end: const Offset(1.0, 1.0),
              delay: Duration(milliseconds: 300 + i * 80),
              duration: 500.ms,
            );
      }),
    );
  }
}

class _TraitChip extends StatefulWidget {
  final IconData icon;
  final String label;
  const _TraitChip({required this.icon, required this.label});

  @override
  State<_TraitChip> createState() => _TraitChipState();
}

class _TraitChipState extends State<_TraitChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: _hovered
              ? AppColors.blueTintGlass
              : (isDark ? AppColors.darkGlass : AppColors.lightSurface),
          border: Border.all(
            color: _hovered ? AppColors.neonBlue : AppColors.darkGlassBorder,
          ),
          boxShadow: _hovered
              ? [BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.15), blurRadius: 12)]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, size: 15,
                color: _hovered ? AppColors.neonBlue : AppColors.primaryBlue),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: AppTypography.labelM().copyWith(
                color: _hovered
                    ? Colors.white
                    : (isDark ? AppColors.textSecondary : AppColors.lightTextSecondary),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Education Card ───────────────────────────────────────────────────────────

class _EducationCard extends StatelessWidget {
  final bool visible;
  const _EducationCard({required this.visible});

  @override
  Widget build(BuildContext context) {
    Widget card = GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blueTintGlass,
                  border: Border.all(color: AppColors.darkGlassBorder),
                ),
                child: const Icon(Icons.school_rounded, color: AppColors.primaryBlue, size: 20),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EDUCATION',
                      style: AppTypography.labelS().copyWith(
                        color: AppColors.neonBlue,
                        letterSpacing: 2,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      )),
                  const SizedBox(height: 2),
                  Text(AppConstants.eduYear,
                      style: AppTypography.labelM().copyWith(
                        color: AppColors.textMuted, letterSpacing: 1,
                      )),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: AppColors.blueGradient,
                ),
                child: Text(
                  'CGPA ${AppConstants.cgpa}',
                  style: AppTypography.labelS().copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.blueBorder, Colors.transparent],
                ),
              )),
          const SizedBox(height: 20),
          Text(AppConstants.degree, style: AppTypography.headlineS().copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.accentCyan, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${AppConstants.college} · ${AppConstants.university}',
                  style: AppTypography.bodyS().copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!visible) return card;
    return card
        .animate()
        .fadeIn(delay: 600.ms, duration: 700.ms)
        .slideY(begin: 0.1, end: 0, delay: 600.ms, duration: 700.ms);
  }
}

// ─── Stats Grid ───────────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  final bool visible;
  final List<_Stat> stats;
  const _StatsGrid({required this.visible, required this.stats});

  @override
  Widget build(BuildContext context) {
    final isMobile = DeviceTypeHelper.isMobile(context);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isMobile ? 1.4 : 1.1,
      children: List.generate(stats.length, (i) {
        Widget card = _StatCard(stat: stats[i]);
        if (!visible) return card;
        return card
            .animate()
            .fadeIn(delay: Duration(milliseconds: 200 + i * 120), duration: 600.ms)
            .slideY(begin: 0.15, end: 0, delay: Duration(milliseconds: 200 + i * 120), duration: 600.ms)
            .scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1.0, 1.0),
              delay: Duration(milliseconds: 200 + i * 120),
              duration: 600.ms,
            );
      }),
    );
  }
}

class _StatCard extends StatefulWidget {
  final _Stat stat;
  const _StatCard({required this.stat});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> with SingleTickerProviderStateMixin {
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _glowAnim = CurvedAnimation(parent: _glowCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => _glowCtrl.forward(),
      onExit:  (_) => _glowCtrl.reverse(),
      child: AnimatedBuilder(
        animation: _glowAnim,
        builder: (_, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            // Dark: deep navy gradient. Light: white → very light blue tint
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(AppColors.darkSurface, const Color(0xFF0F1629), _glowAnim.value)!,
                      Color.lerp(AppColors.darkBg2, const Color(0xFF060B1A), _glowAnim.value)!,
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(const Color(0xFFFFFFFF), const Color(0xFFEFF6FF), _glowAnim.value)!,
                      Color.lerp(const Color(0xFFF8FBFF), const Color(0xFFDBEAFE), _glowAnim.value)!,
                    ],
                  ),
            border: Border.all(
              color: isDark
                  ? Color.lerp(AppColors.darkGlassBorder, AppColors.primaryBlue, _glowAnim.value * 0.8)!
                  : Color.lerp(const Color(0x1A2563EB), AppColors.primaryBlue, _glowAnim.value * 0.5)!,
              width: 1.0 + _glowAnim.value * 0.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withValues(
                  alpha: isDark
                      ? (0.05 + 0.18 * _glowAnim.value)
                      : (0.04 + 0.10 * _glowAnim.value),
                ),
                blurRadius: isDark
                    ? (12 + 24 * _glowAnim.value)
                    : (8 + 16 * _glowAnim.value),
                spreadRadius: _glowAnim.value,
                offset: isDark ? Offset.zero : const Offset(0, 4),
              ),
              if (!isDark)
                BoxShadow(
                  color: const Color(0x0A000000),
                  blurRadius: 12 + 4 * _glowAnim.value,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryBlue.withValues(alpha: 0.12),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
                ),
                child: Icon(widget.stat.icon, color: AppColors.primaryBlue, size: 18),
              ),
              const Spacer(),
              ShaderMask(
                shaderCallback: (bounds) => AppColors.cosmicGradient.createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: Text(
                  widget.stat.value,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 42, fontWeight: FontWeight.w800, color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.stat.label,
                style: AppTypography.labelM().copyWith(
                  color: isDark ? AppColors.textMuted : AppColors.lightTextSecondary,
                  letterSpacing: 0.8, fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
