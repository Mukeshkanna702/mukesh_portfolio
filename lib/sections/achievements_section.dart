import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/section_title.dart';
import '../responsive/responsive_builder.dart';
import '../data/portfolio_data.dart';
import '../responsive/device_type.dart';

class AchievementsSection extends StatefulWidget {
  const AchievementsSection({super.key});

  @override
  State<AchievementsSection> createState() => _AchievementsSectionState();
}

class _AchievementsSectionState extends State<AchievementsSection> {
  bool _visible = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.15) {
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('achievements-section'),
      onVisibilityChanged: _onVisibilityChanged,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.richBlack,
              AppColors.surfaceBlack,
              AppColors.richBlack,
            ],
          ),
        ),
        child: SectionWrapper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Section heading — animate on visibility
              AnimatedOpacity(
                duration: const Duration(milliseconds: 600),
                opacity: _visible ? 1.0 : 0.0,
                child: SectionTitle(
                  tag: 'IMPACT',
                  title: 'By The Numbers',
                  subtitle:
                      'Real metrics from real production applications shipped and maintained at scale.',
                  alignment: CrossAxisAlignment.center,
                  animate: false,
                ),
              ),
              const SizedBox(height: 56),
              // Responsive metrics grid
              ResponsiveBuilder(
                builder: (context, deviceType, size) {
                  final isDesktop = deviceType == DeviceType.laptop ||
                      deviceType == DeviceType.desktop ||
                      deviceType == DeviceType.ultraWide ||
                      deviceType == DeviceType.tv;

                  if (isDesktop) {
                    // 3 x 2 grid for desktop
                    return _DesktopGrid(
                      achievements: PortfolioData.achievements,
                      visible: _visible,
                    );
                  }
                  // 2 x 3 grid for tablet & mobile
                  return _CompactGrid(
                    achievements: PortfolioData.achievements,
                    visible: _visible,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Desktop: 3-column x 2-row ────────────────────────────────────────────────

class _DesktopGrid extends StatelessWidget {
  final List achievements;
  final bool visible;

  const _DesktopGrid({required this.achievements, required this.visible});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < 3; i++) ...[
              Expanded(
                child: _AchievementCard(
                  achievement: achievements[i],
                  index: i,
                  visible: visible,
                ),
              ),
              if (i < 2) const SizedBox(width: 20),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 3; i < 6; i++) ...[
              Expanded(
                child: _AchievementCard(
                  achievement: achievements[i],
                  index: i,
                  visible: visible,
                ),
              ),
              if (i < 5) const SizedBox(width: 20),
            ],
          ],
        ),
      ],
    );
  }
}

// ── Compact: 2-column x 3-row (tablet & mobile) ──────────────────────────────

class _CompactGrid extends StatelessWidget {
  final List achievements;
  final bool visible;

  const _CompactGrid({required this.achievements, required this.visible});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int row = 0; row < 3; row++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int col = 0; col < 2; col++) ...[
                Expanded(
                  child: _AchievementCard(
                    achievement: achievements[row * 2 + col],
                    index: row * 2 + col,
                    visible: visible,
                  ),
                ),
                if (col == 0) const SizedBox(width: 16),
              ],
            ],
          ),
          if (row < 2) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

// ── Single achievement metric card ───────────────────────────────────────────

class _AchievementCard extends StatefulWidget {
  final dynamic achievement;
  final int index;
  final bool visible;

  const _AchievementCard({
    required this.achievement,
    required this.index,
    required this.visible,
  });

  @override
  State<_AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<_AchievementCard> {
  Timer? _timer;
  double _countProgress = 0.0; // 0.0 → 1.0

  @override
  void didUpdateWidget(_AchievementCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.visible && widget.visible) {
      _startCountUp();
    }
  }

  void _startCountUp() {
    _timer?.cancel();
    final delay = Duration(milliseconds: 100 + widget.index * 150);
    Future.delayed(delay, () {
      if (!mounted) return;
      const totalDuration = Duration(milliseconds: 1200);
      const steps = 40;
      final stepDuration = totalDuration ~/ steps;
      int step = 0;
      _timer = Timer.periodic(stepDuration, (t) {
        step++;
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() {
          _countProgress = step / steps;
        });
        if (step >= steps) {
          t.cancel();
          setState(() => _countProgress = 1.0);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _displayValue() {
    final raw = int.tryParse(widget.achievement.value) ?? 0;
    final current = (raw * _countProgress).round();
    return current.toString();
  }

  @override
  Widget build(BuildContext context) {
    final delay = Duration(milliseconds: 200 + widget.index * 100);

    Widget card = GlassCard(
      padding: const EdgeInsets.all(28),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Metric row: animated number + suffix
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.luxuryGradient.createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: Text(
                  _displayValue(),
                  style: AppTypography.metricValue(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 2),
                child: ShaderMask(
                  shaderCallback: (bounds) =>
                      AppColors.luxuryGradient.createShader(bounds),
                  blendMode: BlendMode.srcIn,
                  child: Text(
                    widget.achievement.suffix,
                    style: AppTypography.metricValue().copyWith(fontSize: 32),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Gold accent divider
          Container(
            width: 40,
            height: 2,
            decoration: const BoxDecoration(
              gradient: AppColors.goldGradient,
            ),
          ),
          const SizedBox(height: 10),
          // Label
          Text(
            widget.achievement.label,
            style: AppTypography.headlineS().copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
          const SizedBox(height: 6),
          // Description
          Text(
            widget.achievement.description,
            style: AppTypography.bodyS().copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );

    if (!widget.visible) {
      return Opacity(opacity: 0.0, child: card);
    }

    return card
        .animate(delay: delay)
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: 0.25, end: 0, duration: 600.ms, curve: Curves.easeOut)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          duration: 600.ms,
          curve: Curves.easeOut,
        );
  }
}
