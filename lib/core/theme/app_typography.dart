import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  // ── Display ──────────────────────────────────────────────────────────────────
  static TextStyle displayXL() => GoogleFonts.playfairDisplay(
    fontSize: 80, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -2, height: 1.05,
  );

  static TextStyle displayL() => GoogleFonts.playfairDisplay(
    fontSize: 64, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -1.5, height: 1.1,
  );

  static TextStyle displayM() => GoogleFonts.playfairDisplay(
    fontSize: 48, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -1, height: 1.15,
  );

  static TextStyle displayS() => GoogleFonts.playfairDisplay(
    fontSize: 36, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: -0.5, height: 1.2,
  );

  // ── Headlines ────────────────────────────────────────────────────────────────
  static TextStyle headlineL() => GoogleFonts.inter(
    fontSize: 32, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.5, height: 1.25,
  );

  static TextStyle headlineM() => GoogleFonts.inter(
    fontSize: 24, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: -0.25, height: 1.3,
  );

  static TextStyle headlineS() => GoogleFonts.inter(
    fontSize: 20, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: 0, height: 1.35,
  );

  // ── Body ─────────────────────────────────────────────────────────────────────
  static TextStyle bodyL() => GoogleFonts.inter(
    fontSize: 18, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.15, height: 1.7,
  );

  static TextStyle bodyM() => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.15, height: 1.6,
  );

  static TextStyle bodyS() => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.25, height: 1.5,
  );

  // ── Labels ───────────────────────────────────────────────────────────────────
  static TextStyle labelL() => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: 1.5, height: 1.4,
  );

  static TextStyle labelM() => GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.textSecondary, letterSpacing: 1.25, height: 1.3,
  );

  static TextStyle labelS() => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w600,
    color: AppColors.textMuted, letterSpacing: 1.5, height: 1.3,
  );

  // ── Specialty ────────────────────────────────────────────────────────────────
  static TextStyle goldLabel() => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w800,
    color: AppColors.neonBlue, letterSpacing: 2.5, height: 1.3,
  );

  static TextStyle goldHeadline() => GoogleFonts.playfairDisplay(
    fontSize: 48, fontWeight: FontWeight.w700,
    color: AppColors.primaryBlue, letterSpacing: -0.5, height: 1.1,
  );

  static TextStyle navItem() => GoogleFonts.inter(
    fontSize: 13, fontWeight: FontWeight.w500,
    color: AppColors.textSecondary, letterSpacing: 0.5,
  );

  static TextStyle buttonL() => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w700,
    letterSpacing: 1.5, height: 1.2,
  );

  static TextStyle metricValue() => GoogleFonts.playfairDisplay(
    fontSize: 52, fontWeight: FontWeight.w700,
    color: AppColors.primaryBlue, letterSpacing: -1, height: 1.0,
  );

  static TextStyle chipText() => GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.neonBlue, letterSpacing: 0.5,
  );

  static TextStyle codeStyle() => GoogleFonts.sourceCodePro(
    fontSize: 13, fontWeight: FontWeight.w400,
    color: AppColors.accentCyan, letterSpacing: 0.5, height: 1.5,
  );

  static TextStyle sectionTag() => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w800,
    color: AppColors.neonBlue, letterSpacing: 3.0, height: 1.0,
  );
}
