import 'package:flutter/animation.dart';

class MotionTokens {
  MotionTokens._();

  // ── Durations ─────────────────────────────────────────────────────────────────
  static const Duration micro     = Duration(milliseconds: 80);
  static const Duration ultraFast = Duration(milliseconds: 120);
  static const Duration fast      = Duration(milliseconds: 200);
  static const Duration medium    = Duration(milliseconds: 350);
  static const Duration slow      = Duration(milliseconds: 600);
  static const Duration slower    = Duration(milliseconds: 900);
  static const Duration slowest   = Duration(milliseconds: 1200);
  static const Duration cinematic = Duration(milliseconds: 1800);
  static const Duration epic      = Duration(milliseconds: 2400);

  // ── Easing curves ─────────────────────────────────────────────────────────────
  // Standard
  static const Curve easeIn    = Curves.easeInCubic;
  static const Curve easeOut   = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;

  // Expressive — the ones that make motion feel alive
  static const Curve overshoot  = Curves.easeOutBack;
  static const Curve snap       = Cubic(0.25, 0.46, 0.45, 0.94);
  static const Curve expo       = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve soft       = Cubic(0.37, 0.0, 0.63, 1.0);
  static const Curve spring     = Cubic(0.34, 1.56, 0.64, 1.0);
  static const Curve anticipate = Cubic(0.68, -0.55, 0.27, 1.55);
  static const Curve cinematicEase = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve decelerate = Cubic(0.0, 0.0, 0.2, 1.0);
  static const Curve materialStandard = Cubic(0.2, 0.0, 0.0, 1.0);

  // Physics-feel
  static const Curve elastic = Curves.elasticOut;
  static const Curve bounce  = Curves.bounceOut;

  // ── Stagger helpers ───────────────────────────────────────────────────────────
  static Duration stagger(int i, {int baseMs = 60}) =>
      Duration(milliseconds: baseMs * i);

  static Duration staggerFrom(int i, {int delayMs = 0, int stepMs = 80}) =>
      Duration(milliseconds: delayMs + stepMs * i);

  // ── Scroll physics constants ──────────────────────────────────────────────────
  static const double parallaxFactorSlow   = 0.2;
  static const double parallaxFactorMedium = 0.4;
  static const double parallaxFactorFast   = 0.6;

  // ── Hover constants ───────────────────────────────────────────────────────────
  static const double hoverLiftPx = 4.0;
  static const double hoverScaleUp = 1.03;
  static const double hoverScaleDown = 0.97;
  static const double pressScale = 0.96;
}
