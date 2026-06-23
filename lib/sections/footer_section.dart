import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_assets.dart';
import '../responsive/device_type.dart';
import '../responsive/responsive_builder.dart';

class FooterSection extends StatelessWidget {
  final List<String> navLabels;
  final List<VoidCallback> navCallbacks;

  const FooterSection({
    super.key,
    required this.navLabels,
    required this.navCallbacks,
  });

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF020817) : const Color(0xFFF1F5F9),
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkGlassBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // ── Top gradient accent line ────────────────────────────────────────
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.primaryBlue,
                  AppColors.accentCyan,
                  AppColors.indigoAccent,
                  Colors.transparent,
                ],
                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
              ),
            ),
          ),

          ResponsiveBuilder(
            builder: (context, deviceType, size) {
              final isMobile = DeviceTypeHelper.isMobile(context);
              final isTablet = DeviceTypeHelper.isTabletOrBelow(context);
              final hPad = isMobile ? 24.0 : 64.0;
              final maxWidth = DeviceTypeHelper.contentMaxWidth(context);

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 64, hPad, 0),
                    child: isMobile || isTablet
                        ? _MobileFooterBody(
                            isDark: isDark,
                            navLabels: navLabels,
                            navCallbacks: navCallbacks,
                            onLaunch: _launch,
                          )
                        : _DesktopFooterBody(
                            isDark: isDark,
                            navLabels: navLabels,
                            navCallbacks: navCallbacks,
                            onLaunch: _launch,
                          ),
                  ),
                ),
              );
            },
          ),

          // ── Bottom copyright bar ────────────────────────────────────────────
          _FooterBottomBar(isDark: isDark),
        ],
      ),
    );
  }
}

// ─── Desktop: 3-column layout ─────────────────────────────────────────────────

class _DesktopFooterBody extends StatelessWidget {
  final bool isDark;
  final List<String> navLabels;
  final List<VoidCallback> navCallbacks;
  final Future<void> Function(String) onLaunch;

  const _DesktopFooterBody({
    required this.isDark,
    required this.navLabels,
    required this.navCallbacks,
    required this.onLaunch,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Col 1: Brand
        Expanded(
          flex: 4,
          child: _BrandColumn(isDark: isDark, onLaunch: onLaunch),
        ),
        const SizedBox(width: 64),
        // Col 2: Quick Links
        Expanded(
          flex: 2,
          child: _LinksColumn(
            isDark: isDark,
            navLabels: navLabels,
            navCallbacks: navCallbacks,
          ),
        ),
        const SizedBox(width: 64),
        // Col 3: Connect
        Expanded(
          flex: 3,
          child: _ConnectColumn(isDark: isDark, onLaunch: onLaunch),
        ),
      ],
    );
  }
}

// ─── Mobile: stacked columns ──────────────────────────────────────────────────

class _MobileFooterBody extends StatelessWidget {
  final bool isDark;
  final List<String> navLabels;
  final List<VoidCallback> navCallbacks;
  final Future<void> Function(String) onLaunch;

  const _MobileFooterBody({
    required this.isDark,
    required this.navLabels,
    required this.navCallbacks,
    required this.onLaunch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BrandColumn(isDark: isDark, onLaunch: onLaunch),
        const SizedBox(height: 40),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _LinksColumn(
                isDark: isDark,
                navLabels: navLabels,
                navCallbacks: navCallbacks,
              ),
            ),
            const SizedBox(width: 32),
            Expanded(
              child: _ConnectColumn(isDark: isDark, onLaunch: onLaunch),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Brand Column ─────────────────────────────────────────────────────────────

class _BrandColumn extends StatelessWidget {
  final bool isDark;
  final Future<void> Function(String) onLaunch;

  const _BrandColumn({required this.isDark, required this.onLaunch});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile photo + name row
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.5),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.25),
                    blurRadius: 16,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  AppAssets.profilePic,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.blueGradient,
                    ),
                    child: Center(
                      child: Text(
                        'MK',
                        style: AppTypography.labelL().copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.name,
                  style: AppTypography.headlineS().copyWith(
                    color: isDark
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppConstants.role,
                  style: AppTypography.monoLabel().copyWith(
                    color: AppColors.neonBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Tagline
        Text(
          'Building exceptional mobile experiences\nthat scale from startup to enterprise.',
          style: AppTypography.bodyS().copyWith(
            color: isDark
                ? AppColors.textSecondary
                : AppColors.lightTextSecondary,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 20),

        // Availability badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: const Color(0x1A22C55E),
            border: Border.all(
              color: const Color(0x4D22C55E),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulsingDot(color: const Color(0xFF22C55E)),
              const SizedBox(width: 8),
              Text(
                'Available for opportunities',
                style: AppTypography.labelS().copyWith(
                  color: const Color(0xFF22C55E),
                  fontSize: 12,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Built with Flutter badge
        GestureDetector(
          onTap: () => onLaunch('https://flutter.dev'),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isDark
                    ? AppColors.darkGlass
                    : const Color(0xFFE0F2FE),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkGlassBorder
                      : const Color(0xFF7DD3FC),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.flutter_dash_rounded,
                    size: 16,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Built with Flutter',
                    style: AppTypography.labelS().copyWith(
                      color: AppColors.primaryBlue,
                      fontSize: 11,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 700.ms, delay: 100.ms);
  }
}

// ─── Quick Links Column ───────────────────────────────────────────────────────

class _LinksColumn extends StatelessWidget {
  final bool isDark;
  final List<String> navLabels;
  final List<VoidCallback> navCallbacks;

  const _LinksColumn({
    required this.isDark,
    required this.navLabels,
    required this.navCallbacks,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NAVIGATE',
          style: AppTypography.goldLabel().copyWith(
            color: isDark
                ? AppColors.neonBlue
                : AppColors.electricBlue,
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(navLabels.length, (i) {
          return _FooterLink(
            label: navLabels[i],
            isDark: isDark,
            onTap: navCallbacks[i],
            delay: 100 + i * 60,
          );
        }),
      ],
    ).animate().fadeIn(duration: 700.ms, delay: 200.ms);
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  final bool isDark;
  final VoidCallback onTap;
  final int delay;

  const _FooterLink({
    required this.label,
    required this.isDark,
    required this.onTap,
    required this.delay,
  });

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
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
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: _hovered ? 16 : 0,
                height: 1.5,
                color: AppColors.primaryBlue,
              ),
              if (_hovered) const SizedBox(width: 6),
              Text(
                widget.label,
                style: AppTypography.bodyS().copyWith(
                  color: _hovered
                      ? AppColors.primaryBlue
                      : (widget.isDark
                          ? AppColors.textSecondary
                          : AppColors.lightTextSecondary),
                  fontWeight: _hovered ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: widget.delay))
        .fadeIn(duration: 400.ms)
        .slideX(begin: -0.05, end: 0, duration: 400.ms);
  }
}

// ─── Connect Column ───────────────────────────────────────────────────────────

class _ConnectColumn extends StatelessWidget {
  final bool isDark;
  final Future<void> Function(String) onLaunch;

  const _ConnectColumn({required this.isDark, required this.onLaunch});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONNECT',
          style: AppTypography.goldLabel().copyWith(
            color: isDark ? AppColors.neonBlue : AppColors.electricBlue,
          ),
        ),
        const SizedBox(height: 20),
        _ConnectItem(
          icon: Icons.email_outlined,
          label: AppConstants.email,
          isDark: isDark,
          onTap: () => onLaunch(
            'mailto:${AppConstants.email}?subject=Hello%20Mukesh',
          ),
          delay: 100,
        ),
        _ConnectItem(
          icon: Icons.business_center_outlined,
          label: 'LinkedIn Profile',
          isDark: isDark,
          onTap: () => onLaunch(AppConstants.linkedin),
          delay: 160,
        ),
        _ConnectItem(
          icon: Icons.code_rounded,
          label: 'GitHub · Mukeshkanna702',
          isDark: isDark,
          onTap: () => onLaunch(AppConstants.github),
          delay: 220,
        ),
        _ConnectItem(
          icon: Icons.android_rounded,
          label: 'STARR BOARD on Play Store',
          isDark: isDark,
          onTap: () => onLaunch(AppConstants.starrPlayStore),
          delay: 280,
        ),
        _ConnectItem(
          icon: Icons.apple_rounded,
          label: 'STARR BOARD on App Store',
          isDark: isDark,
          onTap: () => onLaunch(AppConstants.starrAppStore),
          delay: 340,
        ),
        const SizedBox(height: 24),
        // Location tag
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 14,
              color: isDark
                  ? AppColors.textMuted
                  : AppColors.lightTextMuted,
            ),
            const SizedBox(width: 6),
            Text(
              AppConstants.location,
              style: AppTypography.labelS().copyWith(
                color: isDark
                    ? AppColors.textMuted
                    : AppColors.lightTextMuted,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 700.ms, delay: 300.ms);
  }
}

class _ConnectItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;
  final int delay;

  const _ConnectItem({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
    required this.delay,
  });

  @override
  State<_ConnectItem> createState() => _ConnectItemState();
}

class _ConnectItemState extends State<_ConnectItem> {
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
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 15,
                color: _hovered
                    ? AppColors.primaryBlue
                    : (widget.isDark
                        ? AppColors.textMuted
                        : AppColors.lightTextMuted),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.label,
                  style: AppTypography.bodyS().copyWith(
                    color: _hovered
                        ? AppColors.primaryBlue
                        : (widget.isDark
                            ? AppColors.textSecondary
                            : AppColors.lightTextSecondary),
                    fontWeight: _hovered ? FontWeight.w500 : FontWeight.w400,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_hovered) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 12,
                  color: AppColors.primaryBlue,
                ),
              ],
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: widget.delay))
        .fadeIn(duration: 400.ms)
        .slideX(begin: -0.05, end: 0, duration: 400.ms);
  }
}

// ─── Bottom Copyright Bar ─────────────────────────────────────────────────────

class _FooterBottomBar extends StatelessWidget {
  final bool isDark;

  const _FooterBottomBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 48),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkGlassBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              '© 2025 Mukesh Kanna G  ·  All rights reserved  ·  Chennai, India',
              style: AppTypography.labelS().copyWith(
                color: isDark
                    ? AppColors.textMuted
                    : AppColors.lightTextMuted,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pulsing Dot ──────────────────────────────────────────────────────────────

class _PulsingDot extends StatefulWidget {
  final Color color;

  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.5 + 0.3 * _pulse.value),
              blurRadius: 4 + 4 * _pulse.value,
              spreadRadius: _pulse.value * 2,
            ),
          ],
        ),
      ),
    );
  }
}
