import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/background/background_config.dart';
import '../../core/theme/app_colors.dart';
import 'background_time.dart';
import 'layers/mesh_gradient_layer.dart';
import 'layers/enhanced_aurora_layer.dart';
import 'layers/depth_particle_layer.dart';
import 'layers/cinematic_beams_layer.dart';
import 'layers/noise_grain_layer.dart';

// Detects platforms where persistent hover is meaningful (desktop/web).
// Avoids dart:io on Web by checking kIsWeb first.
bool _isHoverPlatform() {
  if (kIsWeb) return true;
  switch (defaultTargetPlatform) {
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
    case TargetPlatform.linux:
      return true;
    default:
      return false;
  }
}

/// Five-layer cinematic background: Mesh Gradient → Enhanced Aurora →
/// Cinematic Beams → Depth Particles → Noise Grain, stacked with RepaintBoundary.
///
/// Uses a single Ticker to drive a [BackgroundTime] ChangeNotifier. Each layer
/// repaints independently via `CustomPaint(repaint: ...)` — zero setState.
class PremiumBackground extends StatefulWidget {
  final Widget child;
  final BackgroundConfig? config;

  const PremiumBackground({
    super.key,
    required this.child,
    this.config,
  });

  @override
  State<PremiumBackground> createState() => _PremiumBackgroundState();
}

class _PremiumBackgroundState extends State<PremiumBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final BackgroundTime _time;
  // Offset(-1,-1) = "no cursor" sentinel
  late final ValueNotifier<Offset> _mouse;
  final bool _supportsHover = _isHoverPlatform();

  @override
  void initState() {
    super.initState();
    _time = BackgroundTime();
    _mouse = ValueNotifier(const Offset(-1, -1));
    _ticker = createTicker(_time.update)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _mouse.dispose();
    super.dispose();
  }

  BackgroundConfig get _cfg => widget.config ?? BackgroundConfig.adaptive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cfg = _cfg;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: _supportsHover && cfg.enableMouseInteraction
          ? (e) => _mouse.value = e.localPosition
          : null,
      onPointerMove: cfg.enableMouseInteraction
          ? (e) => _mouse.value = e.localPosition
          : null,
      onPointerUp: cfg.enableMouseInteraction
          ? (_) => _mouse.value = const Offset(-1, -1)
          : null,
      child: Stack(
        children: [
          // Solid base — prevents transparency bleed-through
          Positioned.fill(child: ColoredBox(color: bg)),

          // Layer 1 — Animated Mesh Gradient
          if (cfg.enableMeshGradient)
            Positioned.fill(
              child: RepaintBoundary(
                child: MeshGradientLayer(
                  time: _time,
                  mouse: _mouse,
                  isDark: isDark,
                  speed: cfg.meshSpeed,
                  intensity: cfg.auroraIntensity,
                ),
              ),
            ),

          // Layer 2 — Enhanced Aurora Blobs
          if (cfg.enableAurora)
            Positioned.fill(
              child: RepaintBoundary(
                child: EnhancedAuroraLayer(
                  time: _time,
                  isDark: isDark,
                  intensity: cfg.auroraIntensity,
                ),
              ),
            ),

          // Layer 3 — Cinematic Light Beams
          if (cfg.enableLightBeams)
            Positioned.fill(
              child: RepaintBoundary(
                child: CinematicBeamsLayer(
                  time: _time,
                  isDark: isDark,
                  intensity: cfg.beamIntensity,
                ),
              ),
            ),

          // Layer 4 — Depth-stratified Particles (disabled in hero — has its own ParticleField)
          if (cfg.enableParticles && cfg.particleCount > 0)
            Positioned.fill(
              child: RepaintBoundary(
                child: DepthParticleLayer(
                  time: _time,
                  mouse: _mouse,
                  isDark: isDark,
                  count: cfg.particleCount,
                ),
              ),
            ),

          // Layer 5 — Noise Grain (film texture, topmost background layer)
          if (cfg.enableNoiseGrain)
            Positioned.fill(
              child: RepaintBoundary(
                child: NoiseGrainLayer(
                  time: _time,
                  isDark: isDark,
                  opacity: cfg.grainOpacity,
                ),
              ),
            ),

          // Content
          widget.child,
        ],
      ),
    );
  }
}
