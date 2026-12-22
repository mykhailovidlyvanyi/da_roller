//lib/widgets/battle_map/effects/ice_missile_effect.dart

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/orb_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// A ball of ice that breaks into splinters on its target.
class IceMissileEffect extends OrbEffect {
  IceMissileEffect({required super.from, required super.to, super.onHit});

  @override
  ParticleRamp get ramp => ParticleRamp.ice;

  @override
  double get burstSeconds => 0.5;

  @override
  double get waveRadius => 50 * MapEffect.unit;

  @override
  double get flashRadius => 75 * MapEffect.unit;

  @override
  void burst(MapEffectScene scene) {
    MapEffect.burst(
      scene,
      to,
      count: 70,
      speed: 240,
      ramp: ramp,
      look: ParticleLook.shard,
      size: (3, 6),
      gravity: 160,
    );
    scene.shakeBy(4);
  }
}
