//lib/widgets/battle_map/effects/slash_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// The swing of a blade over the target.
class SlashEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const double _seconds = 0.35;

  final Offset at;
  final VoidCallback? onHit;
  double _time = 0;
  bool _hasHit = false;

  SlashEffect({required this.at, this.onHit});

  @override
  bool get isDone => _time >= _seconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;
    if (_hasHit) return;

    _hasHit = true;
    MapEffect.burst(
      scene,
      at,
      count: 22,
      speed: 180,
      ramp: ParticleRamp.steel,
      size: (2, 6),
    );
    scene.shakeBy(4);
    onHit?.call();
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final part = min(1.0, _time / _seconds);

    canvas.drawArc(
      Rect.fromCircle(
        center: at + const Offset(-22, 16) * _unit,
        radius: 40 * _unit,
      ),
      -1.7,
      2.2 * (1 - pow(1 - part, 3)),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = ((scene.style.glows ? 8 : 4) * (1 - part) + 1) * _unit
        ..color = Color.fromRGBO(255, 255, 255, 1 - part * part),
    );
  }
}
