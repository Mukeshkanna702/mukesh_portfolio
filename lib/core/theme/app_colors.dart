import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Dark Background ──────────────────────────────────────────────────────────
  static const Color darkBg        = Color(0xFF030712);
  static const Color darkBg2       = Color(0xFF050B1F);
  static const Color darkSurface   = Color(0xFF0F172A);
  static const Color darkElevated  = Color(0xFF1E293B);
  static const Color darkBorder    = Color(0xFF334155);

  // ── Blue Palette ─────────────────────────────────────────────────────────────
  static const Color primaryBlue   = Color(0xFF3B82F6);
  static const Color electricBlue  = Color(0xFF2563EB);
  static const Color neonBlue      = Color(0xFF60A5FA);
  static const Color glowBlue      = Color(0xFF38BDF8);
  static const Color accentCyan    = Color(0xFF22D3EE);
  static const Color indigoAccent  = Color(0xFF6366F1);
  static const Color violetAccent  = Color(0xFF8B5CF6);

  // ── Glass Dark ───────────────────────────────────────────────────────────────
  static const Color darkGlass       = Color(0x0DFFFFFF);
  static const Color darkGlassMid    = Color(0x14FFFFFF);
  static const Color darkGlassBorder = Color(0x1AFFFFFF);
  static const Color blueTintGlass   = Color(0x143B82F6);
  static const Color blueBorder      = Color(0x3360A5FA);
  static const Color blueGlow        = Color(0x4D3B82F6);

  // ── Text Dark ────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted     = Color(0xFF64748B);
  static const Color textBlue      = Color(0xFF60A5FA);

  // ── Light Background ─────────────────────────────────────────────────────────
  static const Color lightBg       = Color(0xFFF8FAFC);
  static const Color lightBg2      = Color(0xFFEEF2FF);
  static const Color lightSurface  = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFF1F5F9);
  static const Color lightBorder   = Color(0xFFE2E8F0);

  // ── Glass Light ──────────────────────────────────────────────────────────────
  static const Color lightGlass       = Color(0xB3FFFFFF);
  static const Color lightGlassBorder = Color(0xE6FFFFFF);
  static const Color lightBlueBorder  = Color(0x332563EB);
  static const Color lightBlueTint    = Color(0x0A2563EB);

  // ── Text Light ───────────────────────────────────────────────────────────────
  static const Color lightTextPrimary   = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted     = Color(0xFF94A3B8);
  static const Color lightPrimaryBlue   = Color(0xFF2563EB);

  // ── Gradients ────────────────────────────────────────────────────────────────
  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, electricBlue],
  );

  static const LinearGradient cyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glowBlue, accentCyan],
  );

  static const LinearGradient cosmicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigoAccent, primaryBlue, accentCyan],
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkBg, darkBg2],
  );

  // ── Backward-compat aliases (avoid compiler errors in un-migrated files) ─────
  static const Color primaryBlack    = darkBg;
  static const Color richBlack       = darkBg2;
  static const Color surfaceBlack    = darkSurface;
  static const Color cardBlack       = darkSurface;
  static const Color elevatedSurface = darkElevated;
  static const Color glassSurface    = darkGlass;
  static const Color glassBorder     = darkGlassBorder;
  static const Color dividerGold     = darkGlassBorder;
  static const Color glowGold        = blueGlow;
  static const Color primaryGold     = primaryBlue;
  static const Color luxuryGold      = electricBlue;
  static const Color premiumGold     = neonBlue;
  static const Color royalGold       = glowBlue;
  static const Color champagneGold   = neonBlue;
  static const Color softGold        = electricBlue;
  static const Color dimGold         = textMuted;
  static const Color textWhite       = textPrimary;
  static const Color lightCard       = lightSurface;
  static const Color lightText       = lightTextPrimary;
  static const Color lightTextSub    = lightTextSecondary;
  static const Color lightDivider    = lightBlueBorder;
  static const LinearGradient goldGradient   = blueGradient;
  static const LinearGradient goldGradient2  = cyanGradient;
  static const LinearGradient luxuryGradient = cosmicGradient;
  static const LinearGradient heroGradient   = darkHeroGradient;
  static const LinearGradient cardGradient   = blueGradient;
  static const LinearGradient navGradient    = darkHeroGradient;
}
