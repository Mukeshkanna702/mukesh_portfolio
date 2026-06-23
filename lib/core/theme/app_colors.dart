import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Dark Background — deep purple-black ──────────────────────────────────────
  static const Color darkBg        = Color(0xFF060212);
  static const Color darkBg2       = Color(0xFF0C0520);
  static const Color darkSurface   = Color(0xFF160A2E);
  static const Color darkElevated  = Color(0xFF241245);
  static const Color darkBorder    = Color(0xFF3D1568);

  // ── Purple → Crimson → Peach Palette ─────────────────────────────────────────
  static const Color primaryBlue   = Color(0xFF3D156B); // deep purple
  static const Color electricBlue  = Color(0xFF5B1D8A); // medium purple
  static const Color neonBlue      = Color(0xFFC084FC); // lavender
  static const Color glowBlue      = Color(0xFFDF3562); // crimson rose
  static const Color accentCyan    = Color(0xFFFEB97E); // warm peach
  static const Color indigoAccent  = Color(0xFF7B1FA2); // deep violet
  static const Color violetAccent  = Color(0xFFF06292); // light crimson

  // ── Glass Dark ───────────────────────────────────────────────────────────────
  static const Color darkGlass       = Color(0x0DFFFFFF);
  static const Color darkGlassMid    = Color(0x14FFFFFF);
  static const Color darkGlassBorder = Color(0x1AFFFFFF);
  static const Color blueTintGlass   = Color(0x143D156B); // purple tint
  static const Color blueBorder      = Color(0x33C084FC); // lavender border
  static const Color blueGlow        = Color(0x4D3D156B); // purple glow

  // ── Text Dark ────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFCBA6D8); // soft lavender-gray
  static const Color textMuted     = Color(0xFF8B6B9E); // muted purple-gray
  static const Color textBlue      = Color(0xFFC084FC); // lavender accent

  // ── Light Background — warm purple-white ─────────────────────────────────────
  static const Color lightBg       = Color(0xFFFDF5FF);
  static const Color lightBg2      = Color(0xFFF3E5FF);
  static const Color lightSurface  = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFF5E8FF);
  static const Color lightBorder   = Color(0xFFE8D0F5);

  // ── Glass Light ──────────────────────────────────────────────────────────────
  static const Color lightGlass       = Color(0xB3FFFFFF);
  static const Color lightGlassBorder = Color(0xE6FFFFFF);
  static const Color lightBlueBorder  = Color(0x333D156B); // purple border
  static const Color lightBlueTint    = Color(0x0A3D156B); // purple tint

  // ── Text Light ───────────────────────────────────────────────────────────────
  static const Color lightTextPrimary   = Color(0xFF1A0030); // deep dark purple
  static const Color lightTextSecondary = Color(0xFF5C2B6B); // medium purple
  static const Color lightTextMuted     = Color(0xFF9B7AAB); // muted lavender
  static const Color lightPrimaryBlue   = Color(0xFF5B1D8A); // primary purple light

  // ── Gradients ────────────────────────────────────────────────────────────────
  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, glowBlue], // purple → crimson
  );

  static const LinearGradient cyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glowBlue, accentCyan], // crimson → peach
  );

  static const LinearGradient cosmicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, glowBlue, accentCyan], // purple → crimson → peach
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkBg, darkBg2],
  );

  // ── Design System v2 tokens ───────────────────────────────────────────────────
  // Dark
  static const Color dsv2DarkPrimary   = Color(0xFF9B4DCA); // light purple
  static const Color dsv2DarkSecondary = Color(0xFFDF3562); // crimson
  static const Color dsv2DarkAccent    = Color(0xFFFEB97E); // peach
  static const Color dsv2DarkBg        = Color(0xFF070214); // dark purple
  static const Color dsv2DarkSurface   = Color(0xFF160A2E); // dark surface
  static const Color dsv2DarkCard      = Color(0xFF1F0D38); // dark card
  // Light
  static const Color dsv2LightPrimary   = Color(0xFF5B1D8A); // medium purple
  static const Color dsv2LightSecondary = Color(0xFFDF3562); // crimson
  static const Color dsv2LightAccent    = Color(0xFFE07040); // warm peach-orange
  static const Color dsv2LightBg        = Color(0xFFFDF5FF); // light purple-white
  static const Color dsv2LightSurface   = Color(0xFFFFFFFF);
  static const Color dsv2LightCard      = Color(0xFFF5E8FF); // light lavender

  // ── Backward-compat aliases ──────────────────────────────────────────────────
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
