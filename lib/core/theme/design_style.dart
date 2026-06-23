// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';

enum DesignStyle { glassmorphism, neumorphism, skeuomorphism, claymorphism }

extension DesignStyleX on DesignStyle {
  String get label => const [
    'Glassmorphism',
    'Neumorphism',
    'Skeuomorphism',
    'Claymorphism',
  ][index];

  String get tagline => const [
    'Frosted glass & depth',
    'Soft extruded surfaces',
    'Real-world materials',
    'Rounded & vibrant',
  ][index];

  IconData get icon => const [
    Icons.blur_on_rounded,
    Icons.view_in_ar_rounded,
    Icons.layers_rounded,
    Icons.bubble_chart_rounded,
  ][index];
}

class DesignStyleController {
  DesignStyleController._();
  static const _storageKey = 'mk_design_style';

  static final ValueNotifier<DesignStyle> style =
      ValueNotifier<DesignStyle>(DesignStyle.glassmorphism);

  static void init() {
    try {
      final v = html.window.localStorage[_storageKey];
      if (v != null) {
        final i = int.tryParse(v) ?? 0;
        style.value = DesignStyle.values[i.clamp(0, DesignStyle.values.length - 1)];
      }
    } catch (_) {}
  }

  static void setStyle(DesignStyle s) {
    style.value = s;
    try {
      html.window.localStorage[_storageKey] = s.index.toString();
    } catch (_) {}
  }
}
