//lib/widgets/battle_map/effects/map_effect.dart

import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/effects/hex_area.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

enum MapEffectStyle {
  bright(density: 1, glows: true),

  // A third of the particles and no added light, for slow devices and for
  // those who find the bright one too much.
  calm(density: 0.35, glows: false);

  final double density;
  final bool glows;

  const MapEffectStyle({required this.density, required this.glows});
}

// What the effects share: the particles, the shake of the map and chance.
class MapEffectScene {
  final ParticleField particles = ParticleField();
  final Random random;

  MapEffectStyle style = MapEffectStyle.bright;

  // How far the map jumps now, in its own pixels.
  double shake = 0;

  MapEffectScene({Random? random}) : random = random ?? Random();

  double between(double low, double high) =>
      low + random.nextDouble() * (high - low);

  Offset inBox(double halfWidth, double halfHeight) =>
      Offset(between(-halfWidth, halfWidth), between(-halfHeight, halfHeight));

  Offset direction() => Offset.fromDirection(between(0, 2 * pi));

  // [count] in the bright style, fewer in the calm one.
  int amount(int count) => max(1, (count * style.density).round());

  void shakeBy(double pixels) {
    if (style.glows) shake = max(shake, pixels);
  }

  void step(double dt) {
    particles.step(dt);
    shake *= exp(-6 * dt);
    if (shake < 0.2) shake = 0;
  }
}

// Counts the particles due at a steady rate, whatever the frame rate: a frame
// rarely needs a whole number of them.
class ParticleTap {
  double _due = 0;

  int take(double dt, num perSecond) {
    _due += dt * perSecond;
    final whole = _due.floor();
    _due -= whole;
    return whole;
  }
}

// One effect on the battle map, in the pixels of HexLayout. It knows nothing
// of the rules: whoever plays it says where, and hears from it when it hits.
abstract class MapEffect {
  // The size the effects were drawn for had hexagons of 28.
  static const double unit = HexLayout.radius / 28;

  bool get isDone;

  // Moves the effect [dt] seconds on.
  void step(double dt, MapEffectScene scene);

  // Under the tokens.
  void paintGround(Canvas canvas, MapEffectScene scene) {}

  // Over the tokens, under the particles.
  void paint(Canvas canvas, MapEffectScene scene) {}

  // Over everything, for what has to be read.
  void paintTop(Canvas canvas, MapEffectScene scene) {}

  void dispose() {}

  // Flies out of [at] to all sides.
  static void burst(
    MapEffectScene scene,
    Offset at, {
    required int count,
    required double speed,
    required ParticleRamp ramp,
    ParticleLook look = ParticleLook.glow,
    (double, double) life = (0.3, 0.9),
    (double, double) size = (3, 11),
    double drag = 3,
    double gravity = 0,
  }) {
    for (var i = 0; i < scene.amount(count); i++) {
      scene.particles.add(
        Particle(
          at: at,
          velocity: scene.direction() * scene.between(0.15, 1) * speed * unit,
          life: scene.between(life.$1, life.$2),
          size: scene.between(size.$1, size.$2) * unit,
          ramp: ramp,
          look: look,
          drag: drag,
          gravity: gravity * unit,
        ),
      );
    }
  }

  // Puffs of smoke that rise from around [at].
  static void puff(
    MapEffectScene scene,
    Offset at, {
    required int count,
    required ParticleRamp ramp,
    double spread = 20,
    (double, double) life = (0.8, 1.7),
    (double, double) size = (12, 24),
  }) {
    for (var i = 0; i < scene.amount(count); i++) {
      scene.particles.add(
        Particle(
          at: at + scene.inBox(spread, spread) * unit,
          velocity:
              Offset(scene.between(-35, 35), scene.between(-55, -10)) * unit,
          life: scene.between(life.$1, life.$2),
          size: scene.between(size.$1, size.$2) * unit,
          ramp: ramp,
          look: ParticleLook.smoke,
          drag: 0.6,
          opacity: 0.4,
        ),
      );
    }
  }

  // Tints the hexagons of an area and outlines them, fainter with a smaller
  // [strength].
  static void paintArea(
    Canvas canvas,
    Path area,
    Color color, {
    double strength = 1,
  }) {
    canvas
      ..drawPath(area, Paint()..color = color.withValues(alpha: 0.1 * strength))
      ..drawPath(
        area,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: 0.5 * strength),
      );
  }

  static Path areaAround(HexCell cell, int radius) =>
      HexArea.pathOf(HexArea.around(cell, radius));

  static void paintGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double opacity,
    MapEffectScene scene,
  ) {
    if (radius <= 0 || opacity <= 0) return;

    final strength = opacity.clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..blendMode = scene.style.glows ? BlendMode.plus : BlendMode.srcOver
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            color.withValues(alpha: strength),
            color.withValues(alpha: strength * 0.6),
            color.withValues(alpha: 0),
          ],
          const [0, 0.35, 1],
        ),
    );
  }

  // A ring that runs out from [center] and fades, at [progress] from 0 to 1.
  static void paintWave(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double progress,
    MapEffectScene scene,
  ) {
    if (progress >= 1) return;

    canvas.drawCircle(
      center,
      radius * (1 - pow(1 - progress, 3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (scene.style.glows ? 10 : 3) * (1 - progress) + 1
        ..color = color.withValues(alpha: 1 - progress),
    );
  }
}
