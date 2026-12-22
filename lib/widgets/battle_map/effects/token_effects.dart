//lib/widgets/battle_map/effects/token_effects.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// An effect on a token for some time. It asks [at] where the token stands, so
// it goes with it when the token is moved.
abstract class TokenEffect extends MapEffect {
  // Of the circle of a token on the map, see BattleMapTokenView.
  static const double tokenRadius = 22;

  final Offset Function() at;
  final double seconds;
  double _time = 0;

  TokenEffect({required this.at, required this.seconds});

  // From 1 at the start to 0.
  double get left => (1 - _time / seconds).clamp(0.0, 1.0);

  @override
  bool get isDone => _time >= seconds;

  @override
  void step(double dt, MapEffectScene scene) => _time += dt;
}

// A white flash of a token that has just been hit.
class HitFlashEffect extends TokenEffect {
  HitFlashEffect({required super.at}) : super(seconds: 0.4);

  @override
  void paint(Canvas canvas, MapEffectScene scene) => canvas.drawCircle(
    at(),
    TokenEffect.tokenRadius,
    Paint()..color = Color.fromRGBO(255, 255, 255, 0.7 * left),
  );
}

// Flames on a token that has caught fire.
class BurningEffect extends TokenEffect {
  static const double _unit = MapEffect.unit;

  final ParticleTap _tap = ParticleTap();

  BurningEffect({required super.at, required super.seconds});

  @override
  void step(double dt, MapEffectScene scene) {
    super.step(dt, scene);

    final due = _tap.take(dt, scene.amount(30));
    for (var i = 0; i < due; i++) {
      scene.particles.add(
        Particle(
          at:
              at() +
              Offset(scene.between(-15, 15), scene.between(-10, 14)) * _unit,
          velocity:
              Offset(scene.between(-8, 8), scene.between(-75, -35)) * _unit,
          life: scene.between(0.35, 0.7),
          size: scene.between(5, 10) * _unit,
          ramp: ParticleRamp.fire,
          drag: 0.6,
          opacity: 0.7,
        ),
      );
    }
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) => canvas.drawCircle(
    at(),
    TokenEffect.tokenRadius,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFFFFB02E).withValues(alpha: min(1, left * 4)),
  );
}

// Frost over a token slowed by the cold.
class FrozenEffect extends TokenEffect {
  FrozenEffect({required super.at, required super.seconds});

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final strength = min(1.0, left * 2);

    canvas
      ..drawCircle(
        at(),
        TokenEffect.tokenRadius,
        Paint()
          ..color = const Color(0xFFA8E6FF).withValues(alpha: 0.5 * strength),
      )
      ..drawCircle(
        at(),
        TokenEffect.tokenRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = const Color(0xFFE2F7FF).withValues(alpha: strength),
      );
  }
}

// A bubble of force around a token.
class ForceFieldEffect extends TokenEffect {
  static const double _radius = 34 * MapEffect.unit;

  ForceFieldEffect({required super.at, super.seconds = 3.6});

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final [_, light, strong, ...] = ParticleRamp.spirit.colors;
    final center = at();
    final opacity = min(1.0, _time * 5) * min(1.0, (seconds - _time) * 2);
    if (opacity <= 0) return;

    // It snaps into its size.
    final radius = _radius * (1 + 0.35 * exp(-9 * _time));
    Paint line(double width, double strength) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = light.withValues(alpha: strength * opacity);

    if (scene.style.glows) {
      MapEffect.paintGlow(
        canvas,
        center,
        radius * 1.5,
        strong,
        0.4 * opacity,
        scene,
      );
    }
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()..color = strong.withValues(alpha: 0.16 * opacity),
      )
      ..drawCircle(center, radius, line(2.5, 0.9));
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 6),
        _time * 1.6 + i * 2 * pi / 3,
        0.9,
        false,
        line(1.5, 0.7),
      );
    }
    canvas.drawPath(
      Path()..addPolygon([
        for (var corner = 0; corner < 6; corner++)
          center +
              Offset.fromDirection(pi / 6 + corner * pi / 3, radius * 0.72),
      ], true),
      line(1.5, 0.25 + 0.15 * sin(_time * 6)),
    );
    MapEffect.paintWave(
      canvas,
      center,
      radius * 1.4,
      light,
      _time / 0.5,
      scene,
    );
  }
}
