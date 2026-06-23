import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/section_title.dart';
import '../responsive/device_type.dart';
import '../responsive/responsive_builder.dart';

// ── Testimonial data model ────────────────────────────────────────────────────

class _Testimonial {
  final String quote;
  final String author;
  final String role;
  final String company;
  final String initials;
  final Color avatarColor;
  final int stars;

  const _Testimonial({
    required this.quote,
    required this.author,
    required this.role,
    required this.company,
    required this.initials,
    required this.avatarColor,
    this.stars = 5,
  });
}

const List<_Testimonial> _testimonials = [
  _Testimonial(
    quote:
        '"Mukesh has been instrumental in building our flagship products — STARR BOARD and FABINOS. '
        'His deep Flutter expertise, clean architecture approach, and ownership mindset made our '
        'enterprise mobile suite possible. 18+ production releases and zero critical incidents. '
        'Exactly the kind of developer every team needs."',
    author: 'Prithviraj Guntha',
    role: 'CEO & Founder',
    company: 'Tectalik – From Human to AI',
    initials: 'PG',
    avatarColor: Color(0xFF3D156B),
    stars: 5,
  ),
  _Testimonial(
    quote:
        '"The quality of Mukesh\'s Flutter code is consistently production-grade. '
        'His BLoC implementation and Clean Architecture patterns made onboarding '
        'new team members effortless. A developer who doesn\'t just ship features — '
        'he ships maintainable, scalable solutions."',
    author: 'Senior Developer',
    role: 'Lead Engineer',
    company: 'Tectalik',
    initials: 'SD',
    avatarColor: Color(0xFF7B1FA2),
    stars: 5,
  ),
  _Testimonial(
    quote:
        '"STARR BOARD transformed how we manage team performance. The app is fast, '
        'intuitive, and the data visualizations are beautiful. From KPI dashboards '
        'to attendance tracking — everything works flawlessly. Outstanding product."',
    author: 'Enterprise Client',
    role: 'Operations Manager',
    company: 'STARR BOARD User',
    initials: 'EC',
    avatarColor: Color(0xFFDF3562),
    stars: 5,
  ),
];

// ── TestimonialsSection ───────────────────────────────────────────────────────

class TestimonialsSection extends StatefulWidget {
  const TestimonialsSection({super.key});

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  bool _visible = false;
  int _activeIndex = 0;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.12) {
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return VisibilityDetector(
      key: const Key('testimonials-section'),
      onVisibilityChanged: _onVisibilityChanged,
      child: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF020817), Color(0xFF030B1F), Color(0xFF020817)],
                )
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.lightBg,
                    AppColors.lightBg2,
                    AppColors.lightBg,
                  ],
                ),
        ),
        child: ResponsiveBuilder(
          builder: (context, deviceType, size) {
            final isMobile = DeviceTypeHelper.isMobile(context);
            final isDesktop = DeviceTypeHelper.isDesktop(context);
            final hPad = isMobile ? 24.0 : 64.0;
            final maxWidth = DeviceTypeHelper.contentMaxWidth(context);

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 80, hPad, 80),
                  child: Column(
                    children: [
                      // Section title
                      SectionTitle(
                        tag: 'TESTIMONIALS',
                        title: 'What People Say',
                        subtitle:
                            'Feedback from the team, clients, and colleagues '
                            'who\'ve experienced the work first-hand.',
                        alignment: CrossAxisAlignment.center,
                        animate: _visible,
                      ),
                      const SizedBox(height: 56),

                      // Cards
                      if (isMobile)
                        _MobileTestimonials(
                          visible: _visible,
                          activeIndex: _activeIndex,
                          onDotTap: (i) => setState(() => _activeIndex = i),
                        )
                      else
                        _DesktopTestimonials(
                          visible: _visible,
                          isDesktop: isDesktop,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Desktop: 3-column row ────────────────────────────────────────────────────

class _DesktopTestimonials extends StatelessWidget {
  final bool visible;
  final bool isDesktop;

  const _DesktopTestimonials({
    required this.visible,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _testimonials.asMap().entries.map((entry) {
          final i = entry.key;
          final t = entry.value;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: i == 0 ? 0 : 12,
                right: i == _testimonials.length - 1 ? 0 : 12,
              ),
              child: _TestimonialCard(
                testimonial: t,
                index: i,
                visible: visible,
                featured: i == 0,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Mobile: single card + dot indicators ────────────────────────────────────

class _MobileTestimonials extends StatefulWidget {
  final bool visible;
  final int activeIndex;
  final void Function(int) onDotTap;

  const _MobileTestimonials({
    required this.visible,
    required this.activeIndex,
    required this.onDotTap,
  });

  @override
  State<_MobileTestimonials> createState() => _MobileTestimonialsState();
}

class _MobileTestimonialsState extends State<_MobileTestimonials> {
  late final PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 340,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _testimonials.length,
            onPageChanged: widget.onDotTap,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _TestimonialCard(
                testimonial: _testimonials[i],
                index: i,
                visible: widget.visible,
                featured: i == 0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_testimonials.length, (i) {
            final active = i == widget.activeIndex;
            return GestureDetector(
              onTap: () {
                _pageCtrl.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: active
                      ? AppColors.primaryBlue
                      : AppColors.darkGlassBorder,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ─── Single Testimonial Card ──────────────────────────────────────────────────

class _TestimonialCard extends StatelessWidget {
  final _Testimonial testimonial;
  final int index;
  final bool visible;
  final bool featured;

  const _TestimonialCard({
    required this.testimonial,
    required this.index,
    required this.visible,
    required this.featured,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final delay = Duration(milliseconds: 100 + index * 150);

    Widget card = GlassCard(
      padding: const EdgeInsets.all(28),
      glowColor: testimonial.avatarColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Star rating
          Row(
            children: List.generate(testimonial.stars, (_) {
              return const Padding(
                padding: EdgeInsets.only(right: 3),
                child: Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: Color(0xFFFBBF24),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),

          // Decorative quote mark
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                testimonial.avatarColor.withValues(alpha: 0.6),
                testimonial.avatarColor.withValues(alpha: 0.2),
              ],
            ).createShader(bounds),
            blendMode: BlendMode.srcIn,
            child: const Text(
              '"',
              style: TextStyle(
                fontSize: 64,
                height: 0.6,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quote text
          Text(
            testimonial.quote,
            style: AppTypography.bodyS().copyWith(
              color: isDark
                  ? AppColors.textSecondary
                  : AppColors.lightTextSecondary,
              height: 1.7,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 24),

          // Divider
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  testimonial.avatarColor.withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Author row
          Row(
            children: [
              // Avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      testimonial.avatarColor,
                      testimonial.avatarColor.withValues(alpha: 0.6),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: testimonial.avatarColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    testimonial.initials,
                    style: AppTypography.labelL().copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      testimonial.author,
                      style: AppTypography.headlineS().copyWith(
                        fontSize: 15,
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${testimonial.role} · ${testimonial.company}',
                      style: AppTypography.labelS().copyWith(
                        color: isDark
                            ? AppColors.textMuted
                            : AppColors.lightTextMuted,
                        fontSize: 11,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!visible) return Opacity(opacity: 0, child: card);

    return card
        .animate(delay: delay)
        .fadeIn(duration: 700.ms, curve: Curves.easeOut)
        .slideY(begin: 0.15, end: 0, duration: 700.ms, curve: Curves.easeOut);
  }
}
