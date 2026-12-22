//lib/widgets/battle_map/effects/death_cloud_effect.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/effects/zone_effect.dart';

// A slow dark cloud of entropy with dim lights in it.
class DeathCloudEffect extends WhirlEffect {
  DeathCloudEffect({
    required super.cell,
    super.radius = 2.5,
    super.seconds = 4.5,
    super.onHit,
  });

  @override
  ParticleRamp get ramp => ParticleRamp.entropy;

  @override
  Color get markColor => const Color(0xFF1A0B28);

  @override
  double get markOpacity => 0.5;

  @override
  int get particlesPerSecond => 95;

  @override
  void addParticle(MapEffectScene scene) {
    final isHaze = scene.random.nextDouble() < 0.65;

    scene.particles.add(
      isHaze
          ? whirling(
              scene,
              look: ParticleLook.haze,
              life: (1.2, 2.4),
              size: (15, 28),
              spin: (0.25, 0.7),
              ramp: ParticleRamp.gloom,
              // Thin enough to see who is inside.
              opacity: 0.22,
            )
          : whirling(
              scene,
              look: ParticleLook.glow,
              life: (0.8, 1.6),
              size: (5, 12),
              spin: (0.25, 0.7),
              opacity: 0.6,
            ),
    );
  }
}
