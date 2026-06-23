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

// ── Data Models ───────────────────────────────────────────────────────────────

class _ProjectCard {
  final String name;
  final String description;
  final String status;
  final bool isLive;
  final String placeholder;

  const _ProjectCard({
    required this.name,
    required this.description,
    required this.status,
    required this.isLive,
    required this.placeholder,
  });
}

// ── ExperienceSection ─────────────────────────────────────────────────────────

class ExperienceSection extends StatefulWidget {
  const ExperienceSection({super.key});

  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

class _ExperienceSectionState extends State<ExperienceSection>
    with TickerProviderStateMixin {
  bool _visible = false;

  late AnimationController _timelineDotCtrl;
  late AnimationController _pulseCtrl;

  late Animation<double> _dotScale;
  late Animation<double> _pulse;

  static const List<_ProjectCard> _projects = [
    _ProjectCard(
      name: 'STARR BOARD',
      description: 'Employee Performance Management System – 8-module enterprise platform '
          'with KPI dashboards, attendance tracking, and data visualizations.',
      status: 'Live on Play Store & App Store',
      isLive: true,
      placeholder: 'SB',
    ),
    _ProjectCard(
      name: 'FABINOS',
      description: 'Board Member Collaboration & Governance Platform with real-time '
          'WebSocket messaging, digital meeting management, and AI-powered assistant.',
      status: 'Live on Play Store & App Store',
      isLive: true,
      placeholder: 'FB',
    ),
    _ProjectCard(
      name: 'JEWELL APP',
      description: 'Jewellery ERP Mobile Application with QR/barcode scanning, product '
          'cataloguing, REST API sync, and full production build pipeline.',
      status: 'Production Ready – Deployment Pending',
      isLive: false,
      placeholder: 'JA',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _timelineDotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _dotScale = CurvedAnimation(parent: _timelineDotCtrl, curve: Curves.elasticOut);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _timelineDotCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (info.visibleFraction > 0.12 && !_visible) {
      setState(() => _visible = true);
      _timelineDotCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('experience-section'),
      onVisibilityChanged: _onVisibilityChanged,
      child: ResponsiveBuilder(
        builder: (context, deviceType, size) {
          final isMobile = DeviceTypeHelper.isMobile(context);
          final isTabletOrBelow = DeviceTypeHelper.isTabletOrBelow(context);
          final maxWidth = DeviceTypeHelper.contentMaxWidth(context);

          return Container(
            width: double.infinity,
            color: AppColors.richBlack,
            child: Column(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 24 : 64,
                        vertical: 80,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Section Title ────────────────────────────────
                          if (_visible)
                            const SectionTitle(
                              tag: 'CAREER',
                              title: 'Professional Journey',
                              animate: true,
                            )
                          else
                            const SectionTitle(
                              tag: 'CAREER',
                              title: 'Professional Journey',
                              animate: false,
                            ),

                          const SizedBox(height: 56),

                          // ── Timeline ─────────────────────────────────────
                          _buildTimeline(isMobile, isTabletOrBelow),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Section Connector ─────────────────────────────────────
                const SectionConnector(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Timeline Layout ──────────────────────────────────────────────────────────

  Widget _buildTimeline(bool isMobile, bool isTabletOrBelow) {
    if (isMobile) {
      return _buildMobileTimeline();
    }
    return _buildDesktopTimeline();
  }

  Widget _buildDesktopTimeline() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: timeline line + dot
          _buildTimelineTrack(isDesktop: true),
          const SizedBox(width: 32),
          // Right: card
          Expanded(child: _buildExperienceCard(isMobile: false)),
        ],
      ),
    );
  }

  Widget _buildMobileTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dot + header row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimelineTrack(isDesktop: false),
            const SizedBox(width: 20),
            Expanded(child: _buildExperienceCard(isMobile: true)),
          ],
        ),
      ],
    );
  }

  // ── Timeline Track (line + animated dot) ────────────────────────────────────

  Widget _buildTimelineTrack({required bool isDesktop}) {
    return SizedBox(
      width: 32,
      child: Column(
        children: [
          // Animated timeline dot
          AnimatedBuilder(
            animation: Listenable.merge([_dotScale, _pulse]),
            builder: (_, __) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Pulse ring
                  Transform.scale(
                    scale: 1.0 + 0.5 * _pulse.value * _dotScale.value,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryGold
                              .withValues(alpha: (0.25 * _pulse.value).clamp(0.0, 1.0)),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  // Outer glow
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryGold
                          .withValues(alpha: (0.12 * _dotScale.value).clamp(0.0, 1.0)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGold
                              .withValues(alpha: (0.4 * _dotScale.value).clamp(0.0, 1.0)),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  // Core dot
                  Transform.scale(
                    scale: _dotScale.value,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldGradient,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          // Gold vertical line extending downward
          Expanded(
            child: AnimatedBuilder(
              animation: _dotScale,
              builder: (_, __) => Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.primaryGold.withValues(alpha: _dotScale.value.clamp(0.0, 1.0)),
                        AppColors.luxuryGold.withValues(alpha: (0.4 * _dotScale.value).clamp(0.0, 1.0)),
                        AppColors.primaryGold.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Experience Card ──────────────────────────────────────────────────────────

  Widget _buildExperienceCard({required bool isMobile}) {
    final exp = PortfolioData.experience.first;

    final card = GlassCard(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: logo + role info ─────────────────────────────────────
          _buildCardHeader(exp, isMobile),

          const SizedBox(height: 24),
          _buildDivider(),
          const SizedBox(height: 24),

          // ── Description ──────────────────────────────────────────────────
          Text(
            exp['description'] as String,
            style: AppTypography.bodyM(),
          ),

          const SizedBox(height: 24),

          // ── Highlights ───────────────────────────────────────────────────
          _buildHighlights(exp['highlights'] as List<dynamic>),

          const SizedBox(height: 32),
          _buildDivider(),
          const SizedBox(height: 24),

          // ── Projects sub-label ───────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'KEY PROJECTS',
                style: AppTypography.goldLabel(),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Project sub-cards ────────────────────────────────────────────
          _buildProjectCards(isMobile),
        ],
      ),
    );

    if (!_visible) return card;
    return card
        .animate()
        .fadeIn(duration: 700.ms, delay: 200.ms, curve: Curves.easeOut)
        .slideX(begin: 0.05, end: 0, duration: 700.ms, delay: 200.ms, curve: Curves.easeOut);
  }

  // ── Card Header ──────────────────────────────────────────────────────────────

  Widget _buildCardHeader(Map<String, dynamic> exp, bool isMobile) {
    final logo = _buildCompanyLogo();
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Role
        Text(
          exp['role'] as String,
          style: AppTypography.headlineM(),
        ),
        const SizedBox(height: 6),
        // Company
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.luxuryGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Text(
            exp['company'] as String,
            style: AppTypography.headlineS(),
          ),
        ),
        const SizedBox(height: 12),
        // Period + location chips
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _buildMetaChip(
              Icons.calendar_today_outlined,
              exp['period'] as String,
            ),
            _buildMetaChip(
              Icons.location_on_outlined,
              exp['location'] as String,
            ),
            _buildMetaChip(
              Icons.timer_outlined,
              exp['duration'] as String,
            ),
          ],
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [logo, const SizedBox(height: 16), info],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        logo,
        const SizedBox(width: 20),
        Expanded(child: info),
      ],
    );
  }

  Widget _buildCompanyLogo() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.goldGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGold.withOpacity(0.3),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          'T',
          style: AppTypography.headlineM().copyWith(
            color: AppColors.primaryBlack,
            fontWeight: FontWeight.w900,
            fontSize: 26,
          ),
        ),
      ),
    );
  }

  Widget _buildMetaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: AppColors.glassSurface,
        border: Border.all(color: AppColors.glassBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.royalGold),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.labelM()),
        ],
      ),
    );
  }

  // ── Highlights ───────────────────────────────────────────────────────────────

  Widget _buildHighlights(List<dynamic> highlights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text('HIGHLIGHTS', style: AppTypography.goldLabel()),
          ],
        ),
        const SizedBox(height: 16),
        ...highlights.asMap().entries.map((entry) {
          final index = entry.key;
          final text = entry.value as String;
          final delay = 300 + index * 80;
          return _buildHighlightRow(text, delay);
        }),
      ],
    );
  }

  Widget _buildHighlightRow(String text, int delayMs) {
    final row = Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gold dot
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: AppTypography.bodyS()),
          ),
        ],
      ),
    );

    if (!_visible) return row;
    return row
        .animate()
        .fadeIn(
          duration: 500.ms,
          delay: Duration(milliseconds: delayMs),
          curve: Curves.easeOut,
        )
        .slideX(
          begin: 0.05,
          end: 0,
          duration: 500.ms,
          delay: Duration(milliseconds: delayMs),
          curve: Curves.easeOut,
        );
  }

  // ── Project Sub-cards ────────────────────────────────────────────────────────

  Widget _buildProjectCards(bool isMobile) {
    if (isMobile) {
      return Column(
        children: _projects.asMap().entries.map((e) {
          return Padding(
            padding: EdgeInsets.only(bottom: e.key < _projects.length - 1 ? 12 : 0),
            child: _buildProjectSubCard(e.value, e.key),
          );
        }).toList(),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _projects.asMap().entries.map((e) {
        return SizedBox(
          width: 240,
          child: _buildProjectSubCard(e.value, e.key),
        );
      }).toList(),
    );
  }

  Widget _buildProjectSubCard(_ProjectCard project, int index) {
    final delayMs = 500 + index * 120;

    final card = _ProjectSubCard(project: project);

    if (!_visible) return card;
    return card
        .animate()
        .fadeIn(
          duration: 600.ms,
          delay: Duration(milliseconds: delayMs),
          curve: Curves.easeOut,
        )
        .slideY(
          begin: 0.08,
          end: 0,
          duration: 600.ms,
          delay: Duration(milliseconds: delayMs),
          curve: Curves.easeOut,
        );
  }

  // ── Divider ──────────────────────────────────────────────────────────────────

  Widget _buildDivider() {
    return Container(
      height: 1,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.dividerGold,
            AppColors.glassBorder,
            AppColors.dividerGold,
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

// ── Project Sub-Card Widget ───────────────────────────────────────────────────

class _ProjectSubCard extends StatefulWidget {
  final _ProjectCard project;

  const _ProjectSubCard({required this.project});

  @override
  State<_ProjectSubCard> createState() => _ProjectSubCardState();
}

class _ProjectSubCardState extends State<_ProjectSubCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.cardBlack,
          border: Border.all(
            color: _hovered
                ? AppColors.primaryGold.withOpacity(0.45)
                : AppColors.glassBorder,
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: [
            if (_hovered)
              BoxShadow(
                color: AppColors.primaryGold.withOpacity(0.12),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Logo + name row ──────────────────────────────────────────
            Row(
              children: [
                // Placeholder logo circle
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.goldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryGold
                            .withOpacity(_hovered ? 0.35 : 0.15),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.project.placeholder,
                      style: AppTypography.labelS().copyWith(
                        color: AppColors.primaryBlack,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.project.name,
                    style: AppTypography.labelL().copyWith(
                      fontSize: 12,
                      letterSpacing: 1.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Status badge ─────────────────────────────────────────────
            _StatusBadge(isLive: widget.project.isLive, label: widget.project.status),

            const SizedBox(height: 10),

            // ── Description ──────────────────────────────────────────────
            Text(
              widget.project.description,
              style: AppTypography.bodyS().copyWith(fontSize: 12, height: 1.5),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool isLive;
  final String label;

  const _StatusBadge({required this.isLive, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = isLive
        ? const Color(0xFF4CAF50)  // green for live
        : AppColors.royalGold;     // gold for pending

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: color.withOpacity(0.10),
        border: Border.all(color: color.withOpacity(0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelS().copyWith(
                color: color,
                fontSize: 10,
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
