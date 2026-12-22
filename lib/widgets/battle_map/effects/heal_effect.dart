//lib/widgets/battle_map/effects/heal_effect.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// Soft lights that rise around the healed one.
class HealEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const double _seconds = 0.9;

  final Offset at;
  final VoidCallback? onHeal;
  double _time = 0;
  bool _hasHealed = false;

  HealEffect({required this.at, this.onHeal});

  @override
  bool get isDone => _time >= _seconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;
    if (_hasHealed) return;

    _hasHealed = true;
    for (var i = 0; i < scene.amount(50); i++) {
      scene.particles.add(
        Particle(
          at:
              at +
              Offset(scene.between(-24, 24), scene.between(-5, 24)) * _unit,
          velocity: Offset(0, scene.between(-70, -20)) * _unit,
          life: scene.between(0.6, 1.5),
          size: scene.between(2, 6) * _unit,
          ramp: ParticleRamp.healing,
          drag: 0.3,
        ),
      );
    }
    onHeal?.call();
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) => MapEffect.paintWave(
    canvas,
    at,
    36 * _unit,
    ParticleRamp.healing.colors[1],
    _time / _seconds,
    scene,
  );
}
