//lib/widgets/battle_map/effects/drain_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// Two twisted streams of life that run out of [from] into [to], the caster.
class DrainEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const double _seconds = 1.7;
  static const double _hitSecond = 0.1;
  static const double _feedSecond = 0.95;

  final Offset from;
  final Offset to;

  // The target loses its life first, the caster gets it later.
  final VoidCallback? onHit;
  final VoidCallback? onFeed;

  double _time = 0;
  bool _hasHit = false;
  bool _hasFed = false;

  DrainEffect({required this.from, required this.to, this.onHit, this.onFeed});

  @override
  bool get isDone => _time >= _seconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;

    if (!_hasHit && _time >= _hitSecond) {
      _hasHit = true;
      onHit?.call();
    }
    if (!_hasFed && _time >= _feedSecond) {
      _hasFed = true;
      onFeed?.call();
    }
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final [_, light, strong, ...] = ParticleRamp.life.colors;
    final way = to - from;
    final aside = Offset.fromDirection(way.direction + pi / 2, 13 * _unit);
    final drops = scene.amount(46);

    for (var i = 0; i < drops; i++) {
      final part = _time * 1.25 - i / drops * 1.05;
      if (part <= 0 || part >= 1) continue;

      final wave =
          sin(part * 9 + (i.isOdd ? pi : 0) + _time * 4) * sin(part * pi);
      final at = from + way * part + aside * wave;
      if (scene.style.glows) {
        MapEffect.paintGlow(canvas, at, 17 * _unit, strong, 0.8, scene);
      }
      canvas.drawCircle(at, 3.5 * _unit, Paint()..color = light);
    }

    final left = min(1.0, (_seconds - _time) * 3);
    final strength = scene.style.density * left;
    MapEffect.paintGlow(
      canvas,
      from,
      40 * _unit,
      strong,
      0.5 * strength,
      scene,
    );
    MapEffect.paintGlow(
      canvas,
      to,
      38 * _unit,
      strong,
      min(0.6, _time * 0.5) * strength,
      scene,
    );
    if (_hasFed) {
      MapEffect.paintWave(
        canvas,
        to,
        36 * _unit,
        light,
        (_time - _feedSecond) / 0.6,
        scene,
      );
    }
  }
}
