import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Typography System — Space Grotesk display/headline · Inter body · JetBrains
// Mono code. Matches Linear, Vercel, Arc Browser aesthetic for a dev portfolio.
// ─────────────────────────────────────────────────────────────────────────────

class AppTypography {
  AppTypography._();

  // ── Display — Space Grotesk (geometric, modern, tech-premium) ────────────────
  static TextStyle displayXL() => GoogleFonts.spaceGrotesk(
    fontSize: 80, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -3.0, height: 1.0,
  );

  static TextStyle displayL() => GoogleFonts.spaceGrotesk(
    fontSize: 64, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -2.5, height: 1.05,
  );

  static TextStyle displayM() => GoogleFonts.spaceGrotesk(
    fontSize: 48, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -1.5, height: 1.1,
  );

  static TextStyle displayS() => GoogleFonts.spaceGrotesk(
    fontSize: 36, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: -0.8, height: 1.15,
  );

  // ── Headlines — Space Grotesk (unified with display for visual coherence) ────
  static TextStyle headlineL() => GoogleFonts.spaceGrotesk(
    fontSize: 32, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.8, height: 1.2,
  );

  static TextStyle headlineM() => GoogleFonts.spaceGrotesk(
    fontSize: 24, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: -0.4, height: 1.25,
  );

  static TextStyle headlineS() => GoogleFonts.spaceGrotesk(
    fontSize: 20, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: -0.2, height: 1.3,
  );

  // ── Body — Inter (best-in-class readability at small sizes) ──────────────────
  static TextStyle bodyL() => GoogleFonts.inter(
    fontSize: 18, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.1, height: 1.72,
  );

  static TextStyle bodyM() => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.1, height: 1.65,
  );

  static TextStyle bodyS() => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.1, height: 1.6,
  );

  // ── Labels — Inter (high legibility at micro sizes) ───────────────────────────
  static TextStyle labelL() => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: 1.2, height: 1.4,
  );

  static TextStyle labelM() => GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.textSecondary, letterSpacing: 1.0, height: 1.3,
  );

  static TextStyle labelS() => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w600,
    color: AppColors.textMuted, letterSpacing: 1.2, height: 1.3,
  );

  // ── Specialty ─────────────────────────────────────────────────────────────────
  static TextStyle goldLabel() => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w800,
    color: AppColors.neonBlue, letterSpacing: 2.5, height: 1.3,
  );

  static TextStyle goldHeadline() => GoogleFonts.spaceGrotesk(
    fontSize: 48, fontWeight: FontWeight.w700,
    color: AppColors.primaryBlue, letterSpacing: -1.0, height: 1.1,
  );

  static TextStyle navItem() => GoogleFonts.inter(
    fontSize: 13, fontWeight: FontWeight.w500,
    color: AppColors.textSecondary, letterSpacing: 0.3,
  );

  static TextStyle buttonL() => GoogleFonts.spaceGrotesk(
    fontSize: 14, fontWeight: FontWeight.w700,
    letterSpacing: 0.5, height: 1.2,
  );

  static TextStyle metricValue() => GoogleFonts.spaceGrotesk(
    fontSize: 52, fontWeight: FontWeight.w700,
    color: AppColors.primaryBlue, letterSpacing: -2.0, height: 1.0,
  );

  static TextStyle chipText() => GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.neonBlue, letterSpacing: 0.3,
  );

  // JetBrains Mono — developer identity, terminal labels, code-adjacent elements
  static TextStyle codeStyle() => GoogleFonts.jetBrainsMono(
    fontSize: 13, fontWeight: FontWeight.w400,
    color: AppColors.accentCyan, letterSpacing: 0.3, height: 1.6,
  );

  static TextStyle monoLabel() => GoogleFonts.jetBrainsMono(
    fontSize: 11, fontWeight: FontWeight.w500,
    color: AppColors.accentCyan, letterSpacing: 0.8, height: 1.4,
  );

  static TextStyle sectionTag() => GoogleFonts.jetBrainsMono(
    fontSize: 11, fontWeight: FontWeight.w700,
    color: AppColors.neonBlue, letterSpacing: 2.5, height: 1.0,
  );
}
