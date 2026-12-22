//lib/widgets/battle_map/effects/orb_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// A ball of magic that flies [from] the caster [to] a point and bursts there.
abstract class OrbEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const int _sparksPerSecond = 180;

  final Offset from;
  final Offset to;

  // The moment of the burst.
  final VoidCallback? onHit;

  final double flightSeconds;
  final ParticleTap _trail = ParticleTap();
  double _time = 0;
  bool _hasHit = false;

  OrbEffect({required this.from, required this.to, this.onHit})
    : flightSeconds = 0.25 + (to - from).distance / (1100 * _unit);

  ParticleRamp get ramp;

  // How long the wave and the flash of the burst last, how far they go.
  double get burstSeconds;
  double get waveRadius;
  double get flashRadius;

  void burst(MapEffectScene scene);

  @override
  bool get isDone => _time >= flightSeconds + burstSeconds;

  // Slow out of the hand, then faster, in a low arc.
  Offset get _ball {
    final part = min(1.0, _time / flightSeconds);
    final way = part * part * 0.5 + part * 0.5;

    return Offset.lerp(from, to, way)! - Offset(0, sin(way * pi) * 22 * _unit);
  }

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;

    if (_time < flightSeconds) {
      final sparks = _trail.take(dt, scene.amount(_sparksPerSecond));
      for (var i = 0; i < sparks; i++) {
        scene.particles.add(
          Particle(
            at: _ball + scene.inBox(4, 4) * _unit,
            velocity: scene.inBox(25, 25) * _unit,
            life: scene.between(0.2, 0.5),
            size: scene.between(4, 9) * _unit,
            ramp: ramp,
          ),
        );
      }
    } else if (!_hasHit) {
      _hasHit = true;
      burst(scene);
      onHit?.call();
    }
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final [pale, light, strong, ...] = ramp.colors;

    if (!_hasHit) {
      final ball = _ball;
      MapEffect.paintGlow(canvas, ball, 44 * _unit, strong, 0.9, scene);
      canvas
        ..drawCircle(ball, 9 * _unit, Paint()..color = light)
        ..drawCircle(ball, 5 * _unit, Paint()..color = pale);
      return;
    }

    final since = _time - flightSeconds;
    MapEffect.paintGlow(
      canvas,
      to,
      flashRadius,
      pale,
      0.7 * scene.style.density * exp(-7 * since),
      scene,
    );
    MapEffect.paintWave(
      canvas,
      to,
      waveRadius,
      light,
      since / burstSeconds,
      scene,
    );
  }
}
