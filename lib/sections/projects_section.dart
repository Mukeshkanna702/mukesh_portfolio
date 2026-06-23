import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/section_title.dart';
import '../widgets/common/premium_chip.dart';
import '../widgets/effects/section_connector.dart';
import '../widgets/effects/phone_mockup.dart';
import '../responsive/device_type.dart';
import '../responsive/responsive_builder.dart';
import '../data/portfolio_data.dart';
import '../models/project_model.dart';
import '../core/constants/app_assets.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection>
    with TickerProviderStateMixin {
  bool _visible = false;
  final List<bool> _cardExpanded = [false, false, false];

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.08) {
      setState(() => _visible = true);
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = PortfolioData.projects;

    return VisibilityDetector(
      key: const Key('projects-section'),
      onVisibilityChanged: _onVisibilityChanged,
      child: Column(
        children: [
          const SectionConnector(height: 100),
          SectionWrapper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Section Title ──────────────────────────────────────────
                SectionTitle(
                  tag: 'PORTFOLIO',
                  title: 'Featured Projects',
                  subtitle:
                      'Enterprise-grade mobile applications built with Flutter — '
                      'shipped on Play Store & App Store with full lifecycle ownership.',
                  alignment: CrossAxisAlignment.center,
                  animate: _visible,
                ),
                const SizedBox(height: 56),

                // ── Project Cards Grid ─────────────────────────────────────
                ResponsiveBuilder(
                  builder: (context, deviceType, size) {
                    final isMobile = deviceType == DeviceType.mobileSmall ||
                        deviceType == DeviceType.mobileLarge;
                    final isTablet = deviceType == DeviceType.tablet;

                    if (isMobile) {
                      return Column(
                        children: List.generate(projects.length, (i) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i < projects.length - 1 ? 24 : 0,
                            ),
                            child: _AnimatedProjectCard(
                              project: projects[i],
                              index: i,
                              visible: _visible,
                              expanded: _cardExpanded[i],
                              onToggleExpand: () =>
                                  setState(() => _cardExpanded[i] = !_cardExpanded[i]),
                              onLaunchUrl: _launchUrl,
                            ),
                          );
                        }),
                      );
                    }

                    // Desktop / Tablet: 2-column top row + 1 centered bottom
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _AnimatedProjectCard(
                                project: projects[0],
                                index: 0,
                                visible: _visible,
                                expanded: _cardExpanded[0],
                                onToggleExpand: () => setState(
                                    () => _cardExpanded[0] = !_cardExpanded[0]),
                                onLaunchUrl: _launchUrl,
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: _AnimatedProjectCard(
                                project: projects[1],
                                index: 1,
                                visible: _visible,
                                expanded: _cardExpanded[1],
                                onToggleExpand: () => setState(
                                    () => _cardExpanded[1] = !_cardExpanded[1]),
                                onLaunchUrl: _launchUrl,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Third card: centered at ~50% width on desktop
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isTablet ? double.infinity : size.width * 0.52,
                            ),
                            child: _AnimatedProjectCard(
                              project: projects[2],
                              index: 2,
                              visible: _visible,
                              expanded: _cardExpanded[2],
                              onToggleExpand: () => setState(
                                  () => _cardExpanded[2] = !_cardExpanded[2]),
                              onLaunchUrl: _launchUrl,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated wrapper with stagger
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedProjectCard extends StatelessWidget {
  final ProjectModel project;
  final int index;
  final bool visible;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final Future<void> Function(String) onLaunchUrl;

  const _AnimatedProjectCard({
    required this.project,
    required this.index,
    required this.visible,
    required this.expanded,
    required this.onToggleExpand,
    required this.onLaunchUrl,
  });

  @override
  Widget build(BuildContext context) {
    final delay = Duration(milliseconds: 200 + index * 150);

    final card = _ProjectCard(
      project: project,
      expanded: expanded,
      onToggleExpand: onToggleExpand,
      onLaunchUrl: onLaunchUrl,
    );

    if (!visible) return Opacity(opacity: 0, child: card);

    // Cinematic 3D perspective entrance — card tilts forward then flattens
    return card
        .animate()
        .fadeIn(delay: delay, duration: 700.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.14,
          end: 0,
          delay: delay,
          duration: 750.ms,
          curve: const Cubic(0.16, 1.0, 0.3, 1.0),
        )
        .scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          delay: delay,
          duration: 700.ms,
          curve: const Cubic(0.16, 1.0, 0.3, 1.0),
        )
        .custom(
          delay: delay,
          duration: 900.ms,
          curve: const Cubic(0.16, 1.0, 0.3, 1.0),
          builder: (ctx, value, child) => Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0008)
              ..rotateX(0.12 * (1.0 - value)),
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Project Card
// ─────────────────────────────────────────────────────────────────────────────

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final Future<void> Function(String) onLaunchUrl;

  const _ProjectCard({
    required this.project,
    required this.expanded,
    required this.onToggleExpand,
    required this.onLaunchUrl,
  });

  static Color _accentFor(String placeholder) {
    return switch (placeholder) {
      'SB' => AppColors.primaryBlue,
      'FB' => AppColors.accentCyan,
      _ => AppColors.indigoAccent,
    };
  }

  static List<String> _screenshotsFor(String placeholder) {
    return switch (placeholder) {
      'SB' => AppAssets.starr,
      'FB' => AppAssets.fabinos,
      _    => AppAssets.jewell,
    };
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _CardHeader(project: project),
        const SizedBox(height: 20),
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                _accentFor(project.imagePlaceholder).withValues(alpha: 0.4),
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          project.longDescription,
          style: AppTypography.bodyS().copyWith(height: 1.65),
        ),
        const SizedBox(height: 20),
        _TechChips(technologies: project.technologies),
        const SizedBox(height: 24),
        _ResponsibilitiesSection(
          responsibilities: project.responsibilities,
          expanded: expanded,
          onToggle: onToggleExpand,
        ),
        const SizedBox(height: 24),
        _StoreLinks(project: project, onLaunchUrl: onLaunchUrl),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = DeviceTypeHelper.isDesktop(context);
    final accent = _accentFor(project.imagePlaceholder);

    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 20,
      glowColor: accent,
      enableTilt: isDesktop,
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 28, 8, 28),
                  child: PhoneShowcase(
                    screenshots: _screenshotsFor(project.imagePlaceholder),
                    accentColor: accent,
                    width: 140,
                    autoRotateDuration: const Duration(seconds: 4),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: _buildInfo(context),
                  ),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(28),
              child: _buildInfo(context),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card Header
// ─────────────────────────────────────────────────────────────────────────────

class _CardHeader extends StatelessWidget {
  final ProjectModel project;

  const _CardHeader({required this.project});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gold gradient circle avatar
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryGold, AppColors.luxuryGold],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGold.withOpacity(0.35),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Text(
              project.imagePlaceholder,
              style: AppTypography.labelL().copyWith(
                fontSize: 15,
                color: AppColors.richBlack,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),

        // Name + status
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppColors.luxuryGradient.createShader(bounds),
                blendMode: BlendMode.srcIn,
                child: Text(
                  project.name,
                  style: AppTypography.headlineS().copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                project.shortDescription,
                style: AppTypography.bodyS().copyWith(
                  color: AppColors.textSecondary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              _StatusBadge(isLive: project.isLive, releases: project.releases),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Badge
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool isLive;
  final String releases;

  const _StatusBadge({required this.isLive, required this.releases});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: isLive
                ? AppColors.primaryGold.withOpacity(0.12)
                : AppColors.glassSurface,
            border: Border.all(
              color: isLive
                  ? AppColors.primaryGold.withOpacity(0.5)
                  : AppColors.glassBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLive) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryGold,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                isLive ? 'Live' : 'Production Ready',
                style: AppTypography.labelS().copyWith(
                  color: isLive ? AppColors.primaryGold : AppColors.royalGold,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (releases.isNotEmpty) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: AppColors.glassSurface,
              border: Border.all(color: AppColors.glassBorder, width: 1),
            ),
            child: Text(
              releases,
              style: AppTypography.labelS().copyWith(
                color: AppColors.textMuted,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tech Chips — show first 6, label others
// ─────────────────────────────────────────────────────────────────────────────

class _TechChips extends StatelessWidget {
  final List<String> technologies;

  const _TechChips({required this.technologies});

  @override
  Widget build(BuildContext context) {
    final display = technologies.take(6).toList();
    final overflow = technologies.length - display.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TECHNOLOGIES',
          style: AppTypography.goldLabel().copyWith(fontSize: 10),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...display.map((tech) => PremiumChip(label: tech)),
            if (overflow > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: AppColors.glassSurface,
                  border: Border.all(color: AppColors.glassBorder, width: 1),
                ),
                child: Text(
                  '+$overflow more',
                  style: AppTypography.chipText().copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Responsibilities — collapsible
// ─────────────────────────────────────────────────────────────────────────────

class _ResponsibilitiesSection extends StatelessWidget {
  final List<String> responsibilities;
  final bool expanded;
  final VoidCallback onToggle;

  const _ResponsibilitiesSection({
    required this.responsibilities,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final preview = responsibilities.take(3).toList();
    final extra = responsibilities.skip(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with toggle
        GestureDetector(
          onTap: onToggle,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Row(
              children: [
                Text(
                  'RESPONSIBILITIES',
                  style: AppTypography.goldLabel().copyWith(fontSize: 10),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.luxuryGold,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  expanded ? 'Show less' : 'Show all',
                  style: AppTypography.labelS().copyWith(
                    color: AppColors.luxuryGold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Always-visible preview items
        ...preview.map((r) => _ResponsibilityItem(text: r)),

        // Expandable extra items
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: extra.map((r) => _ResponsibilityItem(text: r)).toList(),
          ),
          crossFadeState:
              expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
          sizeCurve: Curves.easeInOut,
        ),
      ],
    );
  }
}

class _ResponsibilityItem extends StatelessWidget {
  final String text;
  const _ResponsibilityItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyS().copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Store Links
// ─────────────────────────────────────────────────────────────────────────────

class _StoreLinks extends StatelessWidget {
  final ProjectModel project;
  final Future<void> Function(String) onLaunchUrl;

  const _StoreLinks({required this.project, required this.onLaunchUrl});

  @override
  Widget build(BuildContext context) {
    if (!project.isLive) {
      // Production Ready badge
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.glassSurface,
          border: Border.all(color: AppColors.glassBorder, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_rounded,
              color: AppColors.royalGold,
              size: 18,
            ),
            const SizedBox(width: 10),
            Text(
              'Production Ready – Deployment Pending',
              style: AppTypography.bodyS().copyWith(
                color: AppColors.royalGold,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (project.playStoreUrl != null)
          _StoreButton(
            icon: Icons.android_rounded,
            label: 'Play Store',
            onTap: () => onLaunchUrl(project.playStoreUrl!),
          ),
        if (project.appStoreUrl != null)
          _StoreButton(
            icon: Icons.apple_rounded,
            label: 'App Store',
            onTap: () => onLaunchUrl(project.appStoreUrl!),
          ),
      ],
    );
  }
}

class _StoreButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _StoreButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_StoreButton> createState() => _StoreButtonState();
}

class _StoreButtonState extends State<_StoreButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: _hovered
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryGold, AppColors.luxuryGold],
                  )
                : null,
            color: _hovered ? null : AppColors.glassSurface,
            border: Border.all(
              color: _hovered
                  ? AppColors.primaryGold
                  : AppColors.glassBorder,
              width: 1,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppColors.primaryGold.withOpacity(0.25),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: _hovered ? AppColors.richBlack : AppColors.royalGold,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: AppTypography.labelL().copyWith(
                  fontSize: 12,
                  color: _hovered ? AppColors.richBlack : AppColors.royalGold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
