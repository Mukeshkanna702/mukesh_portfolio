import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/design_style.dart';

class DesignStyleSwitcher extends StatefulWidget {
  const DesignStyleSwitcher({super.key});

  @override
  State<DesignStyleSwitcher> createState() => _DesignStyleSwitcherState();
}

class _DesignStyleSwitcherState extends State<DesignStyleSwitcher>
    with SingleTickerProviderStateMixin {
  bool _open = false;
  late AnimationController _ctrl;
  late Animation<double> _expand;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _expand = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    _open ? _ctrl.forward() : _ctrl.reverse();
  }

  void _close() {
    if (!_open) return;
    setState(() => _open = false);
    _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<DesignStyle>(
      valueListenable: DesignStyleController.style,
      builder: (_, current, __) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Panel slides open above the FAB
            SizeTransition(
              sizeFactor: _expand,
              alignment: Alignment.topCenter,
              child: FadeTransition(
                opacity: _fade,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildPanel(isDark, current),
                ),
              ),
            ),
            // FAB button
            _buildFab(isDark, current),
          ],
        );
      },
    );
  }

  // ── FAB ──────────────────────────────────────────────────────────────────────

  Widget _buildFab(bool isDark, DesignStyle current) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark
                ? (_open ? AppColors.primaryBlue : const Color(0xFF160A2E))
                : (_open ? AppColors.lightPrimaryBlue : Colors.white),
            border: Border.all(
              color: _open
                  ? Colors.transparent
                  : (isDark
                      ? const Color(0xFF3D1568)
                      : AppColors.lightBorder),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _open
                    ? AppColors.primaryBlue.withValues(alpha: 0.4)
                    : Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
                blurRadius: _open ? 16 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0,
            duration: const Duration(milliseconds: 280),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 20,
              color: _open
                  ? Colors.white
                  : (isDark ? AppColors.neonBlue : AppColors.lightPrimaryBlue),
            ),
          ),
        ),
      ),
    );
  }

  // ── Panel ─────────────────────────────────────────────────────────────────────

  Widget _buildPanel(bool isDark, DesignStyle current) {
    return Container(
      width: 244,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF160A2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? const Color(0xFF3D1568)
              : AppColors.lightBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 4, 8),
            child: Row(
              children: [
                Text(
                  'DESIGN STYLE',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: isDark
                        ? AppColors.textMuted
                        : AppColors.lightTextMuted,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _close,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: isDark
                            ? AppColors.textMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Style options
          ...DesignStyle.values.map(
            (s) => _buildOption(isDark, s, s == current),
          ),
        ],
      ),
    );
  }

  // ── Option row ───────────────────────────────────────────────────────────────

  Widget _buildOption(bool isDark, DesignStyle style, bool selected) {
    final primaryColor =
        isDark ? AppColors.primaryBlue : AppColors.lightPrimaryBlue;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          DesignStyleController.setStyle(style);
          Future.delayed(const Duration(milliseconds: 240), _close);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? primaryColor.withValues(alpha: isDark ? 0.14 : 0.07)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? primaryColor.withValues(alpha: 0.35)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              _buildMiniPreview(isDark, style),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.label,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      style.tagline,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: isDark
                            ? AppColors.textMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              AnimatedOpacity(
                opacity: selected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Mini previews ─────────────────────────────────────────────────────────────

  Widget _buildMiniPreview(bool isDark, DesignStyle style) {
    return switch (style) {
      DesignStyle.glassmorphism => _miniGlass(isDark),
      DesignStyle.neumorphism   => _miniNeu(isDark),
      DesignStyle.skeuomorphism => _miniSkeu(isDark),
      DesignStyle.claymorphism  => _miniClay(isDark),
    };
  }

  Widget _miniGlass(bool isDark) => Container(
        width: 36,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : AppColors.primaryBlue.withValues(alpha: 0.05),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.14)
                : AppColors.primaryBlue.withValues(alpha: 0.18),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.18),
              blurRadius: 8,
            ),
          ],
        ),
      );

  Widget _miniNeu(bool isDark) => Container(
        width: 36,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: isDark ? const Color(0xFF160A2E) : const Color(0xFFF0E4FF),
          boxShadow: isDark
              ? const [
                  BoxShadow(
                    color: Color(0xFF03010E),
                    offset: Offset(2, 2),
                    blurRadius: 5,
                  ),
                  BoxShadow(
                    color: Color(0xFF241245),
                    offset: Offset(-2, -2),
                    blurRadius: 5,
                  ),
                ]
              : [
                  const BoxShadow(
                    color: Color(0xFFD9C0EE),
                    offset: Offset(2, 2),
                    blurRadius: 5,
                  ),
                  const BoxShadow(
                    color: Colors.white,
                    offset: Offset(-2, -2),
                    blurRadius: 5,
                  ),
                ],
        ),
      );

  Widget _miniSkeu(bool isDark) => Container(
        width: 36,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF1F0838), Color(0xFF160A2E)]
                : const [Colors.white, Color(0xFFF5E5FF)],
          ),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.10),
              blurRadius: 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
      );

  Widget _miniClay(bool isDark) => Container(
        width: 36,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isDark ? const Color(0xFF1F0838) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.32),
              blurRadius: 10,
              offset: const Offset(0, 4),
              spreadRadius: -1,
            ),
          ],
        ),
      );
}
