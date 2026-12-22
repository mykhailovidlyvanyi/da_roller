//lib/widgets/battle_map/effects/blizzard_effect.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/effects/zone_effect.dart';

// Snow in a howling wind.
class BlizzardEffect extends WhirlEffect {
  BlizzardEffect({
    required super.cell,
    super.radius = 2.5,
    super.seconds = 4.5,
    super.onHit,
  });

  @override
  ParticleRamp get ramp => ParticleRamp.ice;

  @override
  Color get markColor => const Color(0xFFBFEAFF);

  @override
  double get markOpacity => 0.38;

  @override
  int get particlesPerSecond => 300;

  @override
  void addParticle(MapEffectScene scene) {
    final isFlake = scene.random.nextDouble() < 0.72;

    scene.particles.add(
      isFlake
          ? whirling(
              scene,
              look: ParticleLook.flake,
              life: (0.6, 1.4),
              size: (1.6, 3.6),
              spin: (1.8, 3.4),
            )
          : whirling(
              scene,
              look: ParticleLook.cloud,
              life: (0.6, 1.1),
              size: (10, 20),
              spin: (1.8, 3.4),
              opacity: 0.2,
            ),
    );
  }
}
