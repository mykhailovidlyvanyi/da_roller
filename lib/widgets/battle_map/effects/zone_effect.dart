//lib/widgets/battle_map/effects/zone_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// A spell that fills a round area for a while: a circle closes on the ground,
// the spell breaks out, rages for [seconds] and leaves a mark that fades.
abstract class ZoneEffect extends MapEffect {
  static const double _markSeconds = 1.6;

  final HexCell cell;

  // In hexagons. One that is not whole covers the hexagons whose middle is
  // within it.
  final double radius;
  final double seconds;

  // The moment the spell breaks out.
  final VoidCallback? onHit;

  final Offset center;

  // The radius in pixels.
  final double reach;
  final ParticleTap _tap = ParticleTap();
  double _time = 0;
  bool _hasHit = false;

  ZoneEffect({
    required this.cell,
    required this.radius,
    required this.seconds,
    this.onHit,
  }) : center = HexLayout.centerOf(cell),
       reach = radius * HexLayout.cellWidth;

  // The hexagons never change, so their outline is made once.
  late final Path _area = MapEffect.areaAround(cell, radius.floor());

  double get warningSeconds;
  ParticleRamp get ramp;
  Color get markColor;
  double get markOpacity;

  // How strongly the ground glows while the spell rages.
  double get groundGlow;
  double get flash;
  double get shake;

  int get particlesPerSecond;
  void addParticle(MapEffectScene scene);

  double get time => _time;

  // Since the spell broke out; below 0 during the warning.
  double get raging => _time - warningSeconds;

  @override
  bool get isDone => raging >= seconds + _markSeconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;
    if (raging < 0) return;

    if (!_hasHit) {
      _hasHit = true;
      scene.shakeBy(shake);
      onHit?.call();
    }
    if (raging >= seconds) return;

    final due = _tap.take(dt, scene.amount(particlesPerSecond));
    for (var i = 0; i < due; i++) {
      addParticle(scene);
    }
  }

  @override
  void paintGround(Canvas canvas, MapEffectScene scene) {
    final [_, light, strong, ...] = ramp.colors;
    final fading = (1 - max(0, raging - seconds) / _markSeconds).clamp(
      0.0,
      1.0,
    );
    MapEffect.paintArea(canvas, _area, light, strength: fading);

    if (raging < 0) {
      final part = _time / warningSeconds;
      MapEffect.paintGlow(
        canvas,
        center,
        reach * part,
        strong,
        0.4 * part,
        scene,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: reach),
        -pi / 2,
        2 * pi * part,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = light,
      );
      return;
    }

    canvas.drawPath(
      _area,
      Paint()
        ..color = markColor.withValues(
          alpha: markOpacity * min(1, raging * 3) * fading,
        ),
    );
    if (raging >= seconds) return;

    MapEffect.paintGlow(
      canvas,
      center,
      reach * 1.35,
      strong,
      scene.style.glows ? groundGlow : groundGlow / 2,
      scene,
    );
    canvas.drawCircle(
      center,
      reach,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = light.withValues(alpha: 0.7),
    );
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    if (raging < 0) return;

    final [pale, light, ...] = ramp.colors;
    MapEffect.paintGlow(
      canvas,
      center,
      210 * MapEffect.unit,
      pale,
      flash * scene.style.density * exp(-7 * raging),
      scene,
    );
    MapEffect.paintWave(
      canvas,
      center,
      reach * 1.15,
      light,
      raging / 0.7,
      scene,
    );
  }
}

// A zone where everything goes round its middle, like wind or a slow cloud.
abstract class WhirlEffect extends ZoneEffect {
  WhirlEffect({
    required super.cell,
    required super.radius,
    required super.seconds,
    super.onHit,
  });

  @override
  double get warningSeconds => 0.45;

  @override
  double get groundGlow => 0.3;

  @override
  double get flash => 0.4;

  @override
  double get shake => 3;

  Particle whirling(
    MapEffectScene scene, {
    required ParticleLook look,
    required (double, double) life,
    required (double, double) size,
    required (double, double) spin,
    ParticleRamp? ramp,
    double opacity = 1,
  }) {
    return Particle(
      at:
          center +
          scene.direction() * (0.95 * reach * sqrt(scene.random.nextDouble())),
      life: scene.between(life.$1, life.$2),
      size: scene.between(size.$1, size.$2) * MapEffect.unit,
      ramp: ramp ?? this.ramp,
      look: look,
      opacity: opacity,
      center: center,
      spin: scene.between(spin.$1, spin.$2),
    );
  }
}
