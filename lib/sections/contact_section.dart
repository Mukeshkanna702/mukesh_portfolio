import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/gold_button.dart';
import '../widgets/common/section_title.dart';
import '../core/background/background_config.dart';
import '../widgets/background/premium_background.dart';
import '../responsive/responsive_builder.dart';
import '../core/constants/app_constants.dart';
import '../responsive/device_type.dart';

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  bool _visible = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.1) {
      setState(() => _visible = true);
    }
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _sendEmail() =>
      _launch('mailto:${AppConstants.email}?subject=Hello%20Mukesh%20-%20Let\'s%20Connect');
  void _callPhone() => _launch('tel:${AppConstants.phone.replaceAll(' ', '')}');
  void _openLinkedIn() => _launch(AppConstants.linkedin);
  void _openGitHub() => _launch(AppConstants.github);

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('contact-section'),
      onVisibilityChanged: _onVisibilityChanged,
      child: PremiumBackground(
        config: BackgroundConfig.section,
        child: SectionWrapper(
          child: ResponsiveBuilder(
            builder: (context, deviceType, size) {
              final isDesktop = deviceType == DeviceType.laptop ||
                  deviceType == DeviceType.desktop ||
                  deviceType == DeviceType.ultraWide ||
                  deviceType == DeviceType.tv;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ── Heading ────────────────────────────────────────────
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 600),
                    opacity: _visible ? 1.0 : 0.0,
                    child: SectionTitle(
                      tag: 'CONNECT',
                      title: "Let's Build Something Great",
                      subtitle:
                          'Have a project in mind or want to explore how Flutter can transform '
                          'your product? I\'m ready to collaborate and craft something exceptional.',
                      alignment: CrossAxisAlignment.center,
                      animate: false,
                    ),
                  ),
                  const SizedBox(height: 56),
                  // ── Main contact card ──────────────────────────────────
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 760 : double.infinity,
                    ),
                    child: _buildContactCard(context, isDesktop),
                  ),
                  const SizedBox(height: 48),
                  // ── Social links row ───────────────────────────────────
                  _buildSocialRow(),
                  const SizedBox(height: 56),
                  // ── Footer ─────────────────────────────────────────────
                  _buildFooter(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ── Contact card ──────────────────────────────────────────────────────────

  Widget _buildContactCard(BuildContext context, bool isDesktop) {
    Widget card = GlassCard(
      padding: const EdgeInsets.all(40),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.handshake_rounded,
                  color: AppColors.primaryBlack,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Get In Touch',
                      style: AppTypography.headlineM().copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.textPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Typically responds within 24 hours',
                      style: AppTypography.labelM().copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.textSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Divider
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dividerGold,
                  AppColors.glassBorder,
                  AppColors.dividerGold.withOpacity(0),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Contact details
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _ContactItem(
                  icon: Icons.email_rounded,
                  label: 'Email',
                  value: AppConstants.email,
                  onTap: _sendEmail,
                )),
                const SizedBox(width: 24),
                Expanded(child: _ContactItem(
                  icon: Icons.phone_rounded,
                  label: 'Phone',
                  value: AppConstants.phone,
                  onTap: _callPhone,
                )),
              ],
            )
          else ...[
            _ContactItem(
              icon: Icons.email_rounded,
              label: 'Email',
              value: AppConstants.email,
              onTap: _sendEmail,
            ),
            const SizedBox(height: 16),
            _ContactItem(
              icon: Icons.phone_rounded,
              label: 'Phone',
              value: AppConstants.phone,
              onTap: _callPhone,
            ),
          ],
          const SizedBox(height: 16),
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _ContactItem(
                  icon: Icons.work_rounded,
                  label: 'LinkedIn',
                  value: 'linkedin.com/in/flutter-developer-mukesh-kanna',
                  onTap: _openLinkedIn,
                )),
                const SizedBox(width: 24),
                Expanded(child: _ContactItem(
                  icon: Icons.code_rounded,
                  label: 'GitHub',
                  value: 'github.com/Mukeshkanna702',
                  onTap: _openGitHub,
                )),
              ],
            )
          else ...[
            _ContactItem(
              icon: Icons.work_rounded,
              label: 'LinkedIn',
              value: 'linkedin.com/in/flutter-developer-mukesh-kanna',
              onTap: _openLinkedIn,
            ),
            const SizedBox(height: 16),
            _ContactItem(
              icon: Icons.code_rounded,
              label: 'GitHub',
              value: 'github.com/Mukeshkanna702',
              onTap: _openGitHub,
            ),
          ],
          const SizedBox(height: 36),
          // Divider
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dividerGold.withOpacity(0),
                  AppColors.glassBorder,
                  AppColors.dividerGold.withOpacity(0),
                ],
              ),
            ),
          ),
          const SizedBox(height: 36),
          // CTA buttons
          isDesktop
              ? Row(
                  children: [
                    GoldButton(
                      label: 'Send Email',
                      onPressed: _sendEmail,
                      variant: GoldButtonVariant.primary,
                      leading: const Icon(
                        Icons.send_rounded,
                        size: 18,
                        color: AppColors.primaryBlack,
                      ),
                      width: 200,
                    ),
                    const SizedBox(width: 16),
                    GoldButton(
                      label: 'View GitHub',
                      onPressed: _openGitHub,
                      variant: GoldButtonVariant.secondary,
                      leading: const Icon(
                        Icons.code_rounded,
                        size: 18,
                      ),
                      width: 200,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GoldButton(
                      label: 'Send Email',
                      onPressed: _sendEmail,
                      variant: GoldButtonVariant.primary,
                      leading: const Icon(
                        Icons.send_rounded,
                        size: 18,
                        color: AppColors.primaryBlack,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GoldButton(
                      label: 'View GitHub',
                      onPressed: _openGitHub,
                      variant: GoldButtonVariant.secondary,
                      leading: const Icon(
                        Icons.code_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );

    if (!_visible) return Opacity(opacity: 0.0, child: card);

    return card
        .animate(delay: 200.ms)
        .fadeIn(duration: 700.ms, curve: Curves.easeOut)
        .slideY(begin: 0.2, end: 0, duration: 700.ms, curve: Curves.easeOut);
  }

  // ── Social icon row ───────────────────────────────────────────────────────

  Widget _buildSocialRow() {
    final socials = [
      _SocialDef(
        icon: Icons.email_outlined,
        tooltip: 'Email',
        onTap: _sendEmail,
      ),
      _SocialDef(
        icon: Icons.phone_outlined,
        tooltip: 'Phone',
        onTap: _callPhone,
      ),
      _SocialDef(
        icon: Icons.work_outline_rounded,
        tooltip: 'LinkedIn',
        onTap: _openLinkedIn,
      ),
      _SocialDef(
        icon: Icons.code_rounded,
        tooltip: 'GitHub',
        onTap: _openGitHub,
      ),
    ];

    Widget row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < socials.length; i++) ...[
          _SocialIconButton(
            icon: socials[i].icon,
            tooltip: socials[i].tooltip,
            onTap: socials[i].onTap,
          ),
          if (i < socials.length - 1) const SizedBox(width: 16),
        ],
      ],
    );

    if (!_visible) return Opacity(opacity: 0.0, child: row);

    return row
        .animate(delay: 500.ms)
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: 0.15, end: 0, duration: 600.ms, curve: Curves.easeOut);
  }

  // ── Footer ────────────────────────────────────────────────────────────────

  Widget _buildFooter(BuildContext context) {
    Widget footer = Column(
      children: [
        // Gold divider line
        Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.dividerGold,
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          runSpacing: 12,
          children: [
            Text(
              '© 2024 Mukesh Kanna G. All rights reserved.',
              style: AppTypography.labelM().copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            // Separator dot
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.textMuted,
              ),
            ),
            // Powered by Flutter badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.glassBorder),
                color: AppColors.glassSurface,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.goldGradient,
                    ),
                    child: const Icon(
                      Icons.flutter_dash_rounded,
                      size: 10,
                      color: AppColors.primaryBlack,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Powered by Flutter',
                    style: AppTypography.labelS().copyWith(
                      color: AppColors.royalGold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );

    if (!_visible) return Opacity(opacity: 0.0, child: footer);

    return footer
        .animate(delay: 700.ms)
        .fadeIn(duration: 600.ms, curve: Curves.easeOut);
  }
}

// ── Contact item row ──────────────────────────────────────────────────────────

class _ContactItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  State<_ContactItem> createState() => _ContactItemState();
}

class _ContactItemState extends State<_ContactItem> {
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _hovered
                ? AppColors.primaryGold.withOpacity(0.06)
                : AppColors.glassSurface,
            border: Border.all(
              color: _hovered ? AppColors.glassBorder : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: _hovered
                      ? AppColors.primaryGold.withOpacity(0.15)
                      : AppColors.glassSurface,
                  border: Border.all(
                    color: _hovered
                        ? AppColors.glassBorder
                        : AppColors.dividerGold.withOpacity(0.3),
                  ),
                ),
                child: Icon(
                  widget.icon,
                  size: 18,
                  color: _hovered ? AppColors.primaryGold : AppColors.royalGold,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label.toUpperCase(),
                      style: AppTypography.goldLabel().copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.value,
                      style: AppTypography.bodyS().copyWith(
                        color: _hovered
                            ? AppColors.textWhite
                            : AppColors.textSecondary,
                        decoration: _hovered
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor: AppColors.primaryGold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _hovered ? 1.0 : 0.0,
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.primaryGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Social icon button ────────────────────────────────────────────────────────

class _SocialDef {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _SocialDef({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
}

class _SocialIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _SocialIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<_SocialIconButton> createState() => _SocialIconButtonState();
}

class _SocialIconButtonState extends State<_SocialIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      preferBelow: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovered
                  ? AppColors.primaryGold.withOpacity(0.12)
                  : AppColors.glassSurface,
              border: Border.all(
                color: _hovered
                    ? AppColors.primaryGold.withOpacity(0.6)
                    : AppColors.glassBorder,
                width: 1.5,
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: AppColors.primaryGold.withOpacity(0.2),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              widget.icon,
              size: 22,
              color: _hovered ? AppColors.primaryGold : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
