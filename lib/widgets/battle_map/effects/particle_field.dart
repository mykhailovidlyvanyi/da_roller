//lib/widgets/battle_map/effects/particle_field.dart

import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// The colours a particle goes through from its birth to its end.
class ParticleRamp {
  static const int _shades = 32;

  final List<Color> colors;

  // Opaque ARGB, the shade of a particle about to end first.
  final Int32List _shadesOfLife;

  ParticleRamp(this.colors)
    : _shadesOfLife = Int32List.fromList([
        for (var shade = 0; shade < _shades; shade++)
          _colorAt(colors, 1 - shade / (_shades - 1)),
      ]);

  static final fire = ParticleRamp(const [
    Color(0xFFFFF3C4),
    Color(0xFFFFB02E),
    Color(0xFFFF5A1F),
    Color(0xFF8F1D0C),
  ]);
  static final ice = ParticleRamp(const [
    Color(0xFFFFFFFF),
    Color(0xFFA8E6FF),
    Color(0xFF4AA8E8),
    Color(0xFF1C4F8A),
  ]);
  static final lightning = ParticleRamp(const [
    Color(0xFFFFFFFF),
    Color(0xFFD6CCFF),
    Color(0xFF9B86FF),
    Color(0xFF4A34B0),
  ]);
  static final healing = ParticleRamp(const [
    Color(0xFFF4FFD9),
    Color(0xFFB6F27A),
    Color(0xFF5FCF6A),
    Color(0xFF1D7A4A),
  ]);
  static final steel = ParticleRamp(const [
    Color(0xFFFFFFFF),
    Color(0xFFE8E8E8),
    Color(0xFFF09595),
    Color(0xFFA32D2D),
  ]);
  static final entropy = ParticleRamp(const [
    Color(0xFFE6C8FF),
    Color(0xFFA86BE0),
    Color(0xFF5B2A86),
    Color(0xFF2A1240),
  ]);
  static final life = ParticleRamp(const [
    Color(0xFFFFD9D9),
    Color(0xFFFF6A6A),
    Color(0xFFC01F2F),
    Color(0xFF6A0F1A),
  ]);
  static final spirit = ParticleRamp(const [
    Color(0xFFFFFFFF),
    Color(0xFFCFE0FF),
    Color(0xFF8AB0FF),
    Color(0xFF3C5FB0),
  ]);
  static final blood = ParticleRamp(const [
    Color(0xFFE8465A),
    Color(0xFFC4182B),
    Color(0xFF8F0F1E),
    Color(0xFF6A0A16),
  ]);
  static final smoke = ParticleRamp(const [
    Color(0xFF4B4643),
    Color(0xFF3D3835),
  ]);
  static final dust = ParticleRamp(const [
    Color(0xFFA8987C),
    Color(0xFF8D8069),
  ]);
  static final gloom = ParticleRamp(const [
    Color(0xFF3A1D57),
    Color(0xFF1F1230),
  ]);
  static final bloodMist = ParticleRamp(const [
    Color(0xFF5A1620),
    Color(0xFF3D0E16),
  ]);
  static final venom = ParticleRamp(const [
    Color(0xFFC9F04A),
    Color(0xFF6F8F3A),
  ]);

  static int _colorAt(List<Color> colors, double age) {
    final place = age * (colors.length - 1);
    final index = min(place.floor(), colors.length - 2);

    return Color.lerp(
      colors[index],
      colors[index + 1],
      place - index,
    )!.toARGB32();
  }

  // [left] is the part of the life still ahead, from 1 to 0.
  int argb(double left, double opacity) {
    final rgb = _shadesOfLife[(left * (_shades - 1)).round()] & 0x00FFFFFF;
    return ((opacity.clamp(0.0, 1.0) * 255).round() << 24) | rgb;
  }
}

// The picture a particle is a copy of, by its place in the sheet.
enum _Sprite { spot, disc, flake, streak }

enum ParticleLook {
  // A light that shrinks.
  glow(_Sprite.spot, isLight: true),

  // A light that spreads, for the breath of fire and cold.
  cloud(_Sprite.spot, isLight: true),
  flake(_Sprite.flake, isLight: true),

  // A bright line along the flight.
  shard(_Sprite.streak, isLight: true),

  // Covers what is under it and spreads.
  smoke(_Sprite.spot, isLight: false),

  // Smoke that gathers first and then goes away.
  haze(_Sprite.spot, isLight: false),
  dot(_Sprite.disc, isLight: false),

  // A line along the flight that covers what is under it.
  drop(_Sprite.streak, isLight: false);

  final _Sprite _sprite;

  // Adds its light to the map in the bright style.
  final bool isLight;

  const ParticleLook(this._sprite, {required this.isLight});
}

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double left;
  final double life;
  final double size;
  final ParticleRamp ramp;
  final ParticleLook look;

  // How fast the air stops it: 0 flies on forever.
  final double drag;

  // Pulls it down the map, pixels per second each second.
  final double gravity;
  final double opacity;

  // It goes around [center] instead of flying, [spin] radians a second.
  final Offset? center;
  final double spin;

  Particle({
    required Offset at,
    required this.life,
    required this.size,
    required this.ramp,
    Offset velocity = Offset.zero,
    this.look = ParticleLook.glow,
    this.drag = 2,
    this.gravity = 0,
    this.opacity = 1,
    this.center,
    this.spin = 0,
  }) : x = at.dx,
       y = at.dy,
       vx = velocity.dx,
       vy = velocity.dy,
       left = life;

  void _step(double dt) {
    left -= dt;

    if (center case final center?) {
      final turn = spin * dt;
      final dx = x - center.dx;
      final dy = y - center.dy;
      x = center.dx + dx * cos(turn) - dy * sin(turn);
      y = center.dy + dx * sin(turn) + dy * cos(turn);
      return;
    }

    final slowdown = exp(-drag * dt);
    vx *= slowdown;
    vy = vy * slowdown + gravity * dt;
    x += vx * dt;
    y += vy * dt;
  }
}

// All the particles of the effects on the map. They are drawn as copies of
// the pictures of one sheet, with one call for those that cover the map and
// one for those that light it, so hundreds of them stay cheap.
class ParticleField {
  // More than the heaviest effects need. Past it new particles are dropped.
  static const int capacity = 1500;
  static const int _spriteSize = 64;
  static const double _middle = _spriteSize / 2;

  final List<Particle> _particles = [];
  final _transforms = Float32List(capacity * 4);
  final _rects = Float32List(capacity * 4);
  final _colors = Int32List(capacity);
  ui.Image? _sheet;

  int get length => _particles.length;
  bool get isEmpty => _particles.isEmpty;

  void add(Particle particle) {
    if (_particles.length < capacity) _particles.add(particle);
  }

  void step(double dt) {
    for (final particle in _particles) {
      particle._step(dt);
    }
    _particles.removeWhere((particle) => particle.left <= 0);
  }

  void clear() => _particles.clear();

  // [glows] adds the light of the particles to the map; without it they just
  // cover the map.
  void paint(Canvas canvas, {required bool glows}) {
    if (isEmpty) return;

    _paintKind(canvas, isLight: false, blendMode: BlendMode.srcOver);
    _paintKind(
      canvas,
      isLight: true,
      blendMode: glows ? BlendMode.plus : BlendMode.srcOver,
    );
  }

  void _paintKind(
    Canvas canvas, {
    required bool isLight,
    required BlendMode blendMode,
  }) {
    var count = 0;

    for (final particle in _particles) {
      if (particle.look.isLight == isLight) _put(particle, count++);
    }
    if (count == 0) return;

    canvas.drawRawAtlas(
      _sheet ??= _drawSheet(),
      Float32List.sublistView(_transforms, 0, count * 4),
      Float32List.sublistView(_rects, 0, count * 4),
      Int32List.sublistView(_colors, 0, count),
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = blendMode
        ..filterQuality = FilterQuality.low,
    );
  }

  void _put(Particle particle, int index) {
    final left = particle.left / particle.life;
    final size = particle.size;
    final radius = switch (particle.look) {
      ParticleLook.glow => size * (0.8 + 1.2 * left),
      ParticleLook.cloud => size * (1 + 2.8 * (1 - left)),
      ParticleLook.smoke || ParticleLook.haze => size * 2.2 * (1.7 - left),
      ParticleLook.dot => size * (0.4 + 0.6 * left),
      ParticleLook.flake => size * 1.6,
      ParticleLook.shard || ParticleLook.drop =>
        size + Offset(particle.vx, particle.vy).distance * 0.02,
    };
    final angle = switch (particle.look) {
      ParticleLook.shard ||
      ParticleLook.drop => atan2(particle.vy, particle.vx),
      ParticleLook.flake => particle.left * 2,
      _ => 0.0,
    };
    final opacity = switch (particle.look) {
      ParticleLook.haze => sin(left * pi),
      ParticleLook.flake || ParticleLook.drop => min(1.0, left * 2),
      _ => left,
    };

    final scale = radius / _middle;
    final scaledCos = scale * cos(angle);
    final scaledSin = scale * sin(angle);
    final at = index * 4;

    _transforms[at] = scaledCos;
    _transforms[at + 1] = scaledSin;
    _transforms[at + 2] = particle.x - _middle * (scaledCos - scaledSin);
    _transforms[at + 3] = particle.y - _middle * (scaledSin + scaledCos);

    final sheetLeft = particle.look._sprite.index * _spriteSize.toDouble();
    _rects[at] = sheetLeft;
    _rects[at + 1] = 0;
    _rects[at + 2] = sheetLeft + _spriteSize;
    _rects[at + 3] = _spriteSize.toDouble();
    _colors[index] = particle.ramp.argb(left, opacity * particle.opacity);
  }

  // White, so that a particle gives it its colour.
  static ui.Image _drawSheet() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    for (final sprite in _Sprite.values) {
      canvas
        ..save()
        ..translate(sprite.index * _spriteSize + _middle, _middle);
      _drawSprite(canvas, sprite);
      canvas.restore();
    }

    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      _spriteSize * _Sprite.values.length,
      _spriteSize,
    );
    picture.dispose();
    return image;
  }

  static void _drawSprite(Canvas canvas, _Sprite sprite) {
    const white = Color(0xFFFFFFFF);
    // Leaves a clear edge, so that neighbours do not show through.
    const edge = _middle - 2;

    switch (sprite) {
      case _Sprite.spot:
        canvas.drawCircle(
          Offset.zero,
          _middle,
          Paint()
            ..shader = ui.Gradient.radial(
              Offset.zero,
              _middle,
              const [white, Color(0x99FFFFFF), Color(0x00FFFFFF)],
              const [0, 0.35, 1],
            ),
        );
      case _Sprite.disc:
        canvas.drawCircle(Offset.zero, edge, Paint()..color = white);
      case _Sprite.flake:
        final line = Paint()
          ..color = white
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final end = Offset.fromDirection(i * pi / 3, edge - 4);
          canvas.drawLine(-end, end, line);
        }
      case _Sprite.streak:
        canvas.drawLine(
          const Offset(-edge + 6, 0),
          const Offset(edge - 6, 0),
          Paint()
            ..color = white
            ..strokeWidth = 12
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  void dispose() {
    _sheet?.dispose();
    _sheet = null;
  }
}
