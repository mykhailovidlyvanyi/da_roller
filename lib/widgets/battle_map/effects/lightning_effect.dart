//lib/widgets/battle_map/effects/lightning_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// A bolt of lightning [from] the caster to the first of [targets], which then
// jumps from it to the others one by one.
class LightningEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const double _boltSeconds = 0.5;
  static const double _firstJump = 0.22;
  static const double _nextJump = 0.16;

  final Offset from;
  final List<Offset> targets;

  // The moment the bolt gets to the target of this index.
  final ValueChanged<int>? onHit;

  double _time = 0;
  int _hits = 0;

  LightningEffect({required this.from, required this.targets, this.onHit})
    : assert(targets.isNotEmpty);

  static double _startOf(int index) =>
      index == 0 ? 0 : _firstJump + (index - 1) * _nextJump;

  @override
  bool get isDone => _time >= _startOf(targets.length - 1) + _boltSeconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;

    while (_hits < targets.length && _time >= _startOf(_hits)) {
      final index = _hits++;
      MapEffect.burst(
        scene,
        targets[index],
        count: 45,
        speed: 200,
        ramp: ParticleRamp.lightning,
      );
      scene.shakeBy(4);
      onHit?.call(index);
    }
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    for (var index = 0; index < _hits; index++) {
      final since = _time - _startOf(index);
      if (since >= _boltSeconds) continue;

      final target = targets[index];
      final left = 1 - since / _boltSeconds;
      _paintBolt(
        canvas,
        index == 0 ? from : targets.first,
        target,
        left,
        scene,
      );
      MapEffect.paintWave(
        canvas,
        target,
        50 * _unit,
        ParticleRamp.lightning.colors[1],
        since / _boltSeconds,
        scene,
      );
      MapEffect.paintGlow(
        canvas,
        target,
        75 * _unit,
        Colors.white,
        0.6 * scene.style.density * exp(-7 * since),
        scene,
      );
    }
  }

  // It breaks another way every frame, which makes it flicker.
  void _paintBolt(
    Canvas canvas,
    Offset start,
    Offset end,
    double opacity,
    MapEffectScene scene,
  ) {
    final [white, pale, strong, ...] = ParticleRamp.lightning.colors;
    final way = end - start;
    final pieces = max(4, (way.distance / (32 * _unit)).round());
    final aside = Offset.fromDirection(way.direction + pi / 2, 14 * _unit);

    Paint line(Color color, double width, double opacity) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width * _unit
      ..color = color.withValues(alpha: opacity);

    for (var branch = 0; branch < (scene.style.glows ? 3 : 1); branch++) {
      final path = Path()..moveTo(start.dx, start.dy);
      for (var i = 1; i < pieces; i++) {
        final point = start + way * (i / pieces) + aside * scene.between(-1, 1);
        path.lineTo(point.dx, point.dy);
      }
      path.lineTo(end.dx, end.dy);

      if (scene.style.glows) {
        canvas.drawPath(
          path,
          line(strong, 10, opacity * 0.35)..blendMode = BlendMode.plus,
        );
      }
      canvas.drawPath(
        path,
        branch == 0 ? line(white, 2.5, opacity) : line(pale, 1, opacity),
      );
    }
  }
}
