//lib/widgets/battle_map/effects/inferno_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/effects/zone_effect.dart';

// A column of fire that leaves the ground scorched.
class InfernoEffect extends ZoneEffect {
  static const double _unit = MapEffect.unit;
  static const double _outbreakSeconds = 0.5;

  InfernoEffect({
    required super.cell,
    super.radius = 3,
    super.seconds = 4.5,
    super.onHit,
  });

  bool get _isBreakingOut => raging < _outbreakSeconds;

  @override
  double get warningSeconds => 0.7;

  @override
  ParticleRamp get ramp => ParticleRamp.fire;

  @override
  Color get markColor => const Color(0xFF120B08);

  @override
  double get markOpacity => 0.5;

  // It flickers.
  @override
  double get groundGlow => 0.5 + 0.08 * sin(time * 17) + 0.06 * sin(time * 29);

  @override
  double get flash => 0.8;

  @override
  double get shake => 11;

  @override
  int get particlesPerSecond => _isBreakingOut ? 850 : 300;

  @override
  void addParticle(MapEffectScene scene) {
    // Six tongues run around the edge, the rest burns inside.
    final isEdge = scene.random.nextDouble() < 0.45;
    final angle = isEdge
        ? time * 1.3 +
              scene.between(-0.35, 0.35) +
              scene.random.nextInt(6) * pi / 3
        : scene.between(0, 2 * pi);
    final away =
        reach *
        (isEdge
            ? scene.between(0.86, 0.98)
            : 0.92 * sqrt(scene.random.nextDouble()));
    final offset = Offset.fromDirection(angle, away);
    final rise = _isBreakingOut
        ? scene.between(-300, -120)
        : scene.between(-130, -50);
    final isSpark = scene.random.nextDouble() < 0.14;

    scene.particles.add(
      isSpark
          ? Particle(
              at: center + offset,
              velocity: Offset(scene.between(-30, 30), rise * 1.5) * _unit,
              life: scene.between(0.7, 1.4),
              size: scene.between(1.5, 3) * _unit,
              ramp: ramp,
              drag: 0.5,
            )
          : Particle(
              at: center + offset,
              velocity: Offset(
                -offset.dx * 0.35 - sin(angle) * 35 * _unit,
                rise * _unit,
              ),
              life: scene.between(0.45, 0.95),
              size: scene.between(9, 19) * _unit,
              ramp: ramp,
              drag: 0.9,
              opacity: isEdge ? 0.6 : 0.38,
            ),
    );

    if (scene.random.nextDouble() < 0.04) {
      scene.particles.add(
        Particle(
          at: center + offset - const Offset(0, 40 * _unit),
          velocity:
              Offset(scene.between(-12, 12), scene.between(-70, -30)) * _unit,
          life: scene.between(1, 1.9),
          size: scene.between(12, 24) * _unit,
          ramp: ParticleRamp.smoke,
          look: ParticleLook.smoke,
          drag: 0.4,
          opacity: 0.35,
        ),
      );
    }
  }
}
