import 'package:flutter/foundation.dart';

enum BackgroundQuality { ultra, high, medium, low }

class BackgroundConfig {
  final bool enableMeshGradient;
  final bool enableAurora;
  final bool enableParticles;
  final bool enableLightBeams;
  final bool enableNoiseGrain;
  final bool enableMouseInteraction;
  final int particleCount;
  final double meshSpeed;
  final double auroraIntensity;
  final double beamIntensity;
  final double grainOpacity;

  const BackgroundConfig({
    this.enableMeshGradient = true,
    this.enableAurora = true,
    this.enableParticles = true,
    this.enableLightBeams = true,
    this.enableNoiseGrain = true,
    this.enableMouseInteraction = true,
    this.particleCount = 80,
    this.meshSpeed = 1.0,
    this.auroraIntensity = 1.0,
    this.beamIntensity = 1.0,
    this.grainOpacity = 1.0,
  });

  // Hero: particles off — section has its own ParticleField + FloatingGeometry
  static const BackgroundConfig hero = BackgroundConfig(
    enableParticles: false,
    particleCount: 0,
  );

  // Generic section background (Contact, etc.)
  static const BackgroundConfig section = BackgroundConfig(
    particleCount: 60,
    meshSpeed: 0.85,
    auroraIntensity: 0.85,
    beamIntensity: 0.70,
    grainOpacity: 0.80,
  );

  static const BackgroundConfig ultra = BackgroundConfig(particleCount: 120);
  static const BackgroundConfig high = BackgroundConfig(particleCount: 80);

  static const BackgroundConfig medium = BackgroundConfig(
    enableNoiseGrain: false,
    particleCount: 40,
    meshSpeed: 0.70,
    auroraIntensity: 0.75,
    beamIntensity: 0.55,
    grainOpacity: 0.0,
  );

  static const BackgroundConfig low = BackgroundConfig(
    enableParticles: false,
    enableLightBeams: false,
    enableNoiseGrain: false,
    enableMouseInteraction: false,
    particleCount: 0,
    meshSpeed: 0.45,
    auroraIntensity: 0.55,
    beamIntensity: 0.0,
    grainOpacity: 0.0,
  );

  static BackgroundConfig get adaptive {
    if (kIsWeb) return high;
    switch (defaultTargetPlatform) {
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return high;
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return medium;
      default:
        return low;
    }
  }
}
