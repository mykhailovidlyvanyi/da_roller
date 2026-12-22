//lib/widgets/battle_map/effects/fireball_effect.dart

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/orb_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// A ball of fire that blows up.
class FireballEffect extends OrbEffect {
  // Of the blast, in hexagons.
  final int radius;

  FireballEffect({
    required super.from,
    required super.to,
    super.onHit,
    this.radius = 2,
  });

  @override
  ParticleRamp get ramp => ParticleRamp.fire;

  @override
  double get burstSeconds => 0.6;

  @override
  double get waveRadius => (radius + 0.1) * HexLayout.cellWidth;

  @override
  double get flashRadius => 150 * MapEffect.unit;

  @override
  void burst(MapEffectScene scene) {
    MapEffect.burst(scene, to, count: 130, speed: 300, ramp: ramp);
    MapEffect.puff(scene, to, count: 26, ramp: ParticleRamp.smoke);
    scene.shakeBy(9);
  }
}
