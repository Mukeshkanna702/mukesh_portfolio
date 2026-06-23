import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/section_title.dart';
import '../widgets/common/premium_chip.dart';
import '../widgets/effects/section_connector.dart';
import '../responsive/device_type.dart';
import '../responsive/responsive_builder.dart';
import '../data/portfolio_data.dart';

// ── Featured skills shown in the top row ──────────────────────────────────────
const List<_FeaturedSkill> _featuredSkills = [
  _FeaturedSkill(label: 'Flutter', icon: Icons.flutter_dash_rounded, level: 0.95),
  _FeaturedSkill(label: 'Dart', icon: Icons.code_rounded, level: 0.95),
  _FeaturedSkill(label: 'BLoC', icon: Icons.account_tree_rounded, level: 0.92),
  _FeaturedSkill(label: 'Clean Architecture', icon: Icons.architecture_rounded, level: 0.90),
];

class _FeaturedSkill {
  final String label;
  final IconData icon;
  final double level;
  const _FeaturedSkill({required this.label, required this.icon, required this.level});
}

// ── Main widget ───────────────────────────────────────────────────────────────
class SkillsSection extends StatefulWidget {
  const SkillsSection({super.key});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection>
    with TickerProviderStateMixin {
  // Visibility flags
  bool _headerVisible = false;
  bool _featuredVisible = false;
  final List<bool> _cardVisible = List.filled(6, false);

  // Progress bar animation controllers per featured skill
  late final List<AnimationController> _featuredBarCtrl;
  late final List<Animation<double>> _featuredBarAnim;

  // Progress bar animation controllers per skill category (for top skill in each)
  late final List<List<AnimationController>> _catBarCtrl;
  late final List<List<Animation<double>>> _catBarAnim;

  @override
  void initState() {
    super.initState();

    // Featured bars
    _featuredBarCtrl = List.generate(
      _featuredSkills.length,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 900 + i * 120),
      ),
    );
    _featuredBarAnim = List.generate(
      _featuredSkills.length,
      (i) => CurvedAnimation(
        parent: _featuredBarCtrl[i],
        curve: Curves.easeOutCubic,
      ),
    );

    // Category bars — one bar per skill in category
    _catBarCtrl = List.generate(
      PortfolioData.skillCategories.length,
      (ci) => List.generate(
        PortfolioData.skillCategories[ci].skills.length,
        (si) => AnimationController(
          vsync: this,
          duration: Duration(milliseconds: 800 + si * 100),
        ),
      ),
    );
    _catBarAnim = List.generate(
      _catBarCtrl.length,
      (ci) => List.generate(
        _catBarCtrl[ci].length,
        (si) => CurvedAnimation(
          parent: _catBarCtrl[ci][si],
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _featuredBarCtrl) {
      c.dispose();
    }
    for (final row in _catBarCtrl) {
      for (final c in row) {
        c.dispose();
      }
    }
    super.dispose();
  }

  void _onFeaturedVisible(double fraction) {
    if (fraction > 0.25 && !_featuredVisible) {
      setState(() => _featuredVisible = true);
      for (var i = 0; i < _featuredBarCtrl.length; i++) {
        Future.delayed(Duration(milliseconds: i * 150), () {
          if (mounted) _featuredBarCtrl[i].forward();
        });
      }
    }
  }

  void _onCardVisible(int index, double fraction) {
    if (fraction > 0.2 && !_cardVisible[index]) {
      setState(() => _cardVisible[index] = true);
      for (var si = 0; si < _catBarCtrl[index].length; si++) {
        Future.delayed(Duration(milliseconds: 200 + si * 120), () {
          if (mounted) _catBarCtrl[index][si].forward();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, deviceType, size) {
        final isDesktop = DeviceTypeHelper.isDesktop(context);
        final isMobile = DeviceTypeHelper.isMobile(context);
        final hPad = isMobile ? 24.0 : 64.0;
        final maxWidth = DeviceTypeHelper.contentMaxWidth(context);

        return Column(
          children: [
            // ── Section header ────────────────────────────────────────────────
            VisibilityDetector(
              key: const Key('skills-header'),
              onVisibilityChanged: (info) {
                if (info.visibleFraction > 0.2 && !_headerVisible) {
                  setState(() => _headerVisible = true);
                }
              },
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 80, hPad, 48),
                    child: SectionTitle(
                      tag: 'EXPERTISE',
                      title: 'Technical Arsenal',
                      subtitle:
                          'A curated set of technologies and patterns I\'ve mastered '
                          'through building production-grade, enterprise Flutter applications.',
                      alignment: CrossAxisAlignment.center,
                      animate: _headerVisible,
                    ),
                  ),
                ),
              ),
            ),

            // ── Featured skills row ───────────────────────────────────────────
            VisibilityDetector(
              key: const Key('skills-featured'),
              onVisibilityChanged: (info) => _onFeaturedVisible(info.visibleFraction),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 56),
                    child: _FeaturedSkillsRow(
                      skills: _featuredSkills,
                      barAnimations: _featuredBarAnim,
                      isVisible: _featuredVisible,
                      isMobile: isMobile,
                    ),
                  ),
                ),
              ),
            ),

            // ── Category cards grid ───────────────────────────────────────────
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 80),
                  child: _SkillCategoryGrid(
                    isDesktop: isDesktop,
                    isMobile: isMobile,
                    cardVisible: _cardVisible,
                    catBarAnim: _catBarAnim,
                    onCardVisible: _onCardVisible,
                  ),
                ),
              ),
            ),

            // ── Section connector ─────────────────────────────────────────────
            const SectionConnector(height: 100),
          ],
        );
      },
    );
  }
}

// ── Radial arc painter ────────────────────────────────────────────────────────

class _ArcPainter extends CustomPainter {
  final double progress;   // 0.0 → 1.0 (animated value * target)
  final double trackAlpha;
  final bool isDark;

  const _ArcPainter({
    required this.progress,
    required this.trackAlpha,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const strokeW = 9.0;
    final radius = size.shortestSide / 2 - strokeW / 2;
    const startAngle = -math.pi / 2;          // top
    const fullSweep = 2 * math.pi;

    // Track circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = (isDark ? Colors.white : Colors.black)
            .withValues(alpha: trackAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0) return;

    // Progress arc with gradient
    final sweepRect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [
          AppColors.primaryBlue,
          AppColors.accentCyan,
          AppColors.primaryBlue,
        ],
        stops: [0.0, 0.6, 1.0],
      ).createShader(sweepRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      sweepRect,
      startAngle,
      fullSweep * progress,
      false,
      progressPaint,
    );

    // Glow dot at tip
    final tipAngle = startAngle + fullSweep * progress;
    final tipX = center.dx + radius * math.cos(tipAngle);
    final tipY = center.dy + radius * math.sin(tipAngle);
    canvas.drawCircle(
      Offset(tipX, tipY),
      strokeW / 2 + 2,
      Paint()
        ..color = AppColors.accentCyan.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(tipX, tipY),
      strokeW / 2 - 1,
      Paint()..color = AppColors.accentCyan,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.isDark != isDark;
}

// ── Featured skills row widget ────────────────────────────────────────────────
class _FeaturedSkillsRow extends StatelessWidget {
  final List<_FeaturedSkill> skills;
  final List<Animation<double>> barAnimations;
  final bool isVisible;
  final bool isMobile;

  const _FeaturedSkillsRow({
    required this.skills,
    required this.barAnimations,
    required this.isVisible,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final cards = List.generate(skills.length, (i) {
      return _RadialSkillCard(
        skill: skills[i],
        arcAnim: barAnimations[i],
        delay: Duration(milliseconds: 80 + i * 130),
        isVisible: isVisible,
      );
    });

    if (isMobile) {
      // 2×2 grid on mobile
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 16),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: 16),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    return Row(
      children: cards
          .asMap()
          .entries
          .map((e) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: e.key < cards.length - 1 ? 16 : 0,
                  ),
                  child: e.value,
                ),
              ))
          .toList(),
    );
  }
}

// ── Radial skill card — the Awwwards-level replacement for progress bars ───────

class _RadialSkillCard extends StatelessWidget {
  final _FeaturedSkill skill;
  final Animation<double> arcAnim;
  final Duration delay;
  final bool isVisible;

  const _RadialSkillCard({
    required this.skill,
    required this.arcAnim,
    required this.delay,
    required this.isVisible,
  });

  String get _levelLabel {
    if (skill.level >= 0.93) return 'Expert';
    if (skill.level >= 0.85) return 'Advanced';
    if (skill.level >= 0.75) return 'Proficient';
    return 'Skilled';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget card = GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      glowColor: AppColors.primaryBlue,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Radial arc ring with icon in center ─────────────────────────
          SizedBox(
            width: 110,
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background glow
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.12),
                        blurRadius: 32,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
                // Animated arc
                AnimatedBuilder(
                  animation: arcAnim,
                  builder: (_, __) => CustomPaint(
                    size: const Size(110, 110),
                    painter: _ArcPainter(
                      progress: arcAnim.value * skill.level,
                      trackAlpha: isDark ? 0.08 : 0.12,
                      isDark: isDark,
                    ),
                  ),
                ),
                // Icon in center
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryBlue, AppColors.electricBlue],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.35),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(skill.icon, color: Colors.white, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Percentage ──────────────────────────────────────────────────
          AnimatedBuilder(
            animation: arcAnim,
            builder: (_, __) => ShaderMask(
              shaderCallback: (bounds) =>
                  const LinearGradient(
                    colors: [AppColors.neonBlue, AppColors.accentCyan],
                  ).createShader(bounds),
              blendMode: BlendMode.srcIn,
              child: Text(
                '${(arcAnim.value * skill.level * 100).round()}%',
                style: AppTypography.metricValue().copyWith(
                  fontSize: 30,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // ── Skill name ──────────────────────────────────────────────────
          Text(
            skill.label,
            style: AppTypography.headlineS().copyWith(
              fontSize: 15,
              color: isDark
                  ? AppColors.textPrimary
                  : AppColors.lightTextPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),

          // ── Level badge ─────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Text(
              _levelLabel,
              style: AppTypography.monoLabel().copyWith(
                color: AppColors.neonBlue,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );

    if (!isVisible) return card;
    return card
        .animate(delay: delay)
        .fadeIn(duration: 700.ms, curve: Curves.easeOut)
        .scale(
          begin: const Offset(0.88, 0.88),
          end: const Offset(1, 1),
          duration: 700.ms,
          curve: Curves.easeOutBack,
        );
  }
}

// ── Animated progress bar ─────────────────────────────────────────────────────
class _AnimatedProgressBar extends StatelessWidget {
  final Animation<double> animation;
  final double targetValue;
  final double height;

  const _AnimatedProgressBar({
    required this.animation,
    required this.targetValue,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final current = animation.value * targetValue;
        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(height / 2),
              child: SizedBox(
                height: height,
                child: Stack(
                  children: [
                    // Track
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.glassBorder,
                        borderRadius: BorderRadius.circular(height / 2),
                      ),
                    ),
                    // Fill
                    FractionallySizedBox(
                      widthFactor: current,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.luxuryGold, AppColors.primaryGold, AppColors.champagneGold],
                          ),
                          borderRadius: BorderRadius.circular(height / 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGold.withOpacity(0.4),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Category grid ─────────────────────────────────────────────────────────────
class _SkillCategoryGrid extends StatelessWidget {
  final bool isDesktop;
  final bool isMobile;
  final List<bool> cardVisible;
  final List<List<Animation<double>>> catBarAnim;
  final void Function(int index, double fraction) onCardVisible;

  const _SkillCategoryGrid({
    required this.isDesktop,
    required this.isMobile,
    required this.cardVisible,
    required this.catBarAnim,
    required this.onCardVisible,
  });

  @override
  Widget build(BuildContext context) {
    final categories = PortfolioData.skillCategories;

    if (isMobile) {
      return Column(
        children: List.generate(categories.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: VisibilityDetector(
              key: Key('skill-card-$i'),
              onVisibilityChanged: (info) => onCardVisible(i, info.visibleFraction),
              child: _SkillCategoryCard(
                index: i,
                category: categories[i],
                barAnims: catBarAnim[i],
                isVisible: cardVisible[i],
              ),
            ),
          );
        }),
      );
    }

    // 2-column grid for desktop/tablet
    final rows = <Widget>[];
    for (var i = 0; i < categories.length; i += 2) {
      final left = i;
      final right = i + 1 < categories.length ? i + 1 : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: VisibilityDetector(
                  key: Key('skill-card-$left'),
                  onVisibilityChanged: (info) => onCardVisible(left, info.visibleFraction),
                  child: _SkillCategoryCard(
                    index: left,
                    category: categories[left],
                    barAnims: catBarAnim[left],
                    isVisible: cardVisible[left],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: right != null
                    ? VisibilityDetector(
                        key: Key('skill-card-$right'),
                        onVisibilityChanged: (info) => onCardVisible(right, info.visibleFraction),
                        child: _SkillCategoryCard(
                          index: right,
                          category: categories[right],
                          barAnims: catBarAnim[right],
                          isVisible: cardVisible[right],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }
}

// ── Individual skill category card ────────────────────────────────────────────
class _SkillCategoryCard extends StatelessWidget {
  final int index;
  final dynamic category; // SkillCategory
  final List<Animation<double>> barAnims;
  final bool isVisible;

  const _SkillCategoryCard({
    required this.index,
    required this.category,
    required this.barAnims,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skills = category.skills as List;

    Widget card = GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryGold, AppColors.luxuryGold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGold.withValues(alpha: 0.3),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  category.icon as IconData,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  category.name as String,
                  style: AppTypography.headlineS().copyWith(
                    color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Divider
          Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryBlue, Colors.transparent],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Skill chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map<Widget>((skill) {
              return isVisible
                  ? PremiumChip(label: skill.name as String)
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 100 + skills.indexOf(skill) * 80),
                        duration: 400.ms,
                        curve: Curves.easeOut,
                      )
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.0, 1.0),
                        duration: 400.ms,
                        curve: Curves.easeOut,
                        delay: Duration(milliseconds: 100 + skills.indexOf(skill) * 80),
                      )
                  : PremiumChip(label: skill.name as String);
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Animated progress bars for each skill
          ...List.generate(skills.length, (si) {
            final skill = skills[si];
            final proficiency = skill.proficiency as double;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        skill.name as String,
                        style: AppTypography.bodyS().copyWith(
                          color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${(proficiency * 100).round()}%',
                        style: AppTypography.labelS().copyWith(
                          color: isDark ? AppColors.glowBlue : AppColors.electricBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _AnimatedProgressBar(
                    animation: si < barAnims.length
                        ? barAnims[si]
                        : const AlwaysStoppedAnimation(0),
                    targetValue: proficiency,
                    height: 4,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );

    if (!isVisible) return card;

    final delay = Duration(milliseconds: 80 * index);
    return card
        .animate(delay: delay)
        .fadeIn(duration: 700.ms, curve: Curves.easeOut)
        .slideY(begin: 0.18, end: 0, duration: 700.ms, curve: Curves.easeOut);
  }
}
