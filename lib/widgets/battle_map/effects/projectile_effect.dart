//lib/widgets/battle_map/effects/projectile_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';

// What is shot or thrown, and how it flies.
enum ProjectileKind {
  arrow(speed: 950, lift: 0.17, trail: 0.3, shake: 2),
  crossbowBolt(speed: 1500, lift: 0.02, trail: 0.4, shake: 4),
  throwingAxe(
    speed: 430,
    lift: 0.2,
    turns: 2,
    tip: 13,
    trail: 0.16,
    trailWidth: 7,
    shake: 3,
  ),
  javelin(speed: 620, lift: 0.2, trail: 0.16, shake: 3),
  throwingKnife(
    speed: 720,
    lift: 0.06,
    turns: 3,
    tip: 11,
    trail: 0.2,
    shake: 1.5,
  );

  // Pixels a second.
  final double speed;

  // How high the arc goes, as a part of the way.
  final double lift;

  // How many times it turns over on the way. One that does not turn points
  // where it flies.
  final int turns;

  // From the point it turns around to the one that sticks in the target.
  final double tip;

  // How much of the way the trail takes.
  final double trail;
  final double trailWidth;
  final double shake;

  const ProjectileKind({
    required this.speed,
    required this.lift,
    required this.trail,
    required this.shake,
    this.turns = 0,
    this.tip = 0,
    this.trailWidth = 3.5,
  });

  bool get _isLong => this == arrow || this == javelin;
}

// A weapon that flies [from] one point [to] another and sticks there for a
// while: in the target, or in the ground next to it when it misses.
class ProjectileEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const double _stuckSeconds = 2.4;
  static const double _fadeSeconds = 0.4;

  final ProjectileKind kind;
  final Offset from;
  final bool isHit;

  // The moment it lands, on the target or not.
  final VoidCallback? onLand;

  // Where it lands, off the target for a miss.
  final Offset landing;
  final double _direction;
  final double _lift;
  final double flightSeconds;
  double _time = 0;
  bool _hasLanded = false;

  factory ProjectileEffect({
    required ProjectileKind kind,
    required Offset from,
    required Offset to,
    bool isHit = true,
    VoidCallback? onLand,
  }) {
    final direction = (to - from).direction;
    final landing = isHit
        ? to
        : to +
              Offset.fromDirection(direction, 16 * _unit) +
              Offset.fromDirection(direction + pi / 2, 27 * _unit);

    return ProjectileEffect._(
      kind: kind,
      from: from,
      landing: landing,
      direction: (landing - from).direction,
      way: (landing - from).distance,
      isHit: isHit,
      onLand: onLand,
    );
  }

  ProjectileEffect._({
    required this.kind,
    required this.from,
    required this.landing,
    required this._direction,
    required double way,
    required this.isHit,
    required this.onLand,
  }) : _lift = min(90 * _unit, way * kind.lift),
       flightSeconds = 0.08 + way / (kind.speed * _unit);

  @override
  bool get isDone => _time >= flightSeconds + _stuckSeconds;

  bool get _fliesLeft => cos(_direction) < 0;

  // The point of the ground under it.
  Offset _groundAt(double part) => Offset.lerp(
    from,
    landing - Offset.fromDirection(_direction, kind.tip * _unit),
    part,
  )!;

  Offset _placeAt(double part) =>
      _groundAt(part) - Offset(0, sin(part * pi) * _lift);

  double _angleAt(double part) {
    if (kind.turns > 0) {
      final turn = kind.turns * 2 * pi * (1 - part);
      return _direction + (_fliesLeft ? turn : -turn);
    }

    final way = landing - from;
    return Offset(way.dx, way.dy - pi * cos(part * pi) * _lift).direction;
  }

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;
    if (_hasLanded || _time < flightSeconds) return;

    _hasLanded = true;
    MapEffect.burst(
      scene,
      landing,
      count: 22,
      speed: 130,
      ramp: isHit ? ParticleRamp.fire : ParticleRamp.dust,
      look: ParticleLook.dot,
      life: (0.25, 0.6),
      size: (1.5, 3.5),
      drag: 4,
    );
    MapEffect.puff(
      scene,
      landing,
      count: 5,
      ramp: ParticleRamp.dust,
      spread: 4,
      life: (0.4, 0.8),
      size: (5, 9),
    );
    if (isHit) scene.shakeBy(kind.shake);
    onLand?.call();
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    if (_hasLanded) {
      final since = _time - flightSeconds;
      final tremble =
          sin(since * 52) * (kind._isLong ? 0.14 : 0.07) * exp(-5.5 * since);

      _paintWeapon(
        canvas,
        _placeAt(1),
        _angleAt(1) + tremble,
        min(1, (_stuckSeconds - since) / _fadeSeconds),
      );
      return;
    }

    final part = _time / flightSeconds;
    _paintShadow(canvas, part);
    _paintTrail(canvas, part, scene);
    if (kind.turns > 0) {
      for (final behind in const [0.07, 0.035]) {
        if (part > behind) {
          _paintWeapon(
            canvas,
            _placeAt(part - behind),
            _angleAt(part - behind),
            0.16,
          );
        }
      }
    }
    _paintWeapon(canvas, _placeAt(part), _angleAt(part), 1);
  }

  void _paintShadow(Canvas canvas, double part) {
    final length = switch (kind) {
      ProjectileKind.javelin => 50,
      ProjectileKind.arrow => 32,
      _ => 16,
    };
    final front = _groundAt(part) + const Offset(0, 3 * _unit);

    canvas.drawLine(
      front - Offset.fromDirection(_direction, length * _unit),
      front,
      _line(const Color(0xFF000000), 4 * _unit, 0.3),
    );
  }

  void _paintTrail(Canvas canvas, double part, MapEffectScene scene) {
    const pieces = 12;
    final isBright = scene.style.glows;
    final span = kind.trail * (isBright ? 1 : 0.5);
    final opacity = (kind.trail >= 0.3 ? 0.55 : 0.28) * (isBright ? 1 : 0.5);

    for (var i = 0; i < pieces; i++) {
      final start = part - span * (i + 1) / pieces;
      if (start < 0) break;

      final left = 1 - i / pieces;
      canvas.drawLine(
        _placeAt(start),
        _placeAt(part - span * i / pieces),
        _line(
          const Color(0xFFFFFFFF),
          (kind.trailWidth * left + 0.4) * _unit,
          left * opacity,
        ),
      );
    }
  }

  static Paint _line(Color color, double width, double opacity) => Paint()
    ..color = color.withValues(alpha: opacity.clamp(0, 1))
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  // The weapons are drawn pointing to the right.
  void _paintWeapon(Canvas canvas, Offset at, double angle, double opacity) {
    void line(Color color, double width, Offset a, Offset b) =>
        canvas.drawLine(a, b, _line(color, width, opacity));
    void shape(Color color, List<Offset> points) => canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color.withValues(alpha: opacity.clamp(0, 1)),
    );

    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle)
      // The blade of an axe leads whichever way it flies.
      ..scale(
        _unit,
        kind == ProjectileKind.throwingAxe && _fliesLeft ? -_unit : _unit,
      );

    const metal = Color(0xFFDFE6EA);
    switch (kind) {
      case ProjectileKind.arrow:
        const feather = Color(0xFFF3EDE0);
        line(
          const Color(0xFFC79A5B),
          3,
          const Offset(-38, 0),
          const Offset(-7, 0),
        );
        for (final x in const [-37.0, -33.0, -29.0]) {
          line(feather, 2, Offset(x, 0), Offset(x - 6, -5));
          line(feather, 2, Offset(x, 0), Offset(x - 6, 5));
        }
        shape(metal, const [
          Offset.zero,
          Offset(-10, -5),
          Offset(-7, 0),
          Offset(-10, 5),
        ]);
      case ProjectileKind.crossbowBolt:
        line(
          const Color(0xFF8A5A2C),
          4.5,
          const Offset(-24, 0),
          const Offset(-6, 0),
        );
        shape(const Color(0xFFA33A2A), const [
          Offset(-26, 0),
          Offset(-16, -6),
          Offset(-12, 0),
          Offset(-16, 6),
        ]);
        shape(metal, const [Offset(1, 0), Offset(-9, -5), Offset(-9, 5)]);
      case ProjectileKind.javelin:
        line(
          const Color(0xFFB98A4E),
          3.5,
          const Offset(-62, 0),
          const Offset(-10, 0),
        );
        line(
          const Color(0xFF6B4A26),
          5,
          const Offset(-36, 0),
          const Offset(-28, 0),
        );
        shape(metal, const [
          Offset(1, 0),
          Offset(-9, -5.5),
          Offset(-17, 0),
          Offset(-9, 5.5),
        ]);
      case ProjectileKind.throwingKnife:
        line(
          const Color(0xFF4A3320),
          5.5,
          const Offset(-11, 0),
          const Offset(-4, 0),
        );
        line(
          const Color(0xFFC9B27A),
          3,
          const Offset(-3, -5),
          const Offset(-3, 5),
        );
        shape(metal, const [Offset(12, 0), Offset(-2, -4), Offset(-2, 4)]);
      case ProjectileKind.throwingAxe:
        line(
          const Color(0xFF9A6A36),
          5,
          const Offset(-20, 0),
          const Offset(9, 0),
        );
        shape(metal, const [
          Offset(2, -2),
          Offset(0, -8),
          Offset(4, -15),
          Offset(15, -11),
          Offset(17, 0),
          Offset(12, 2),
          Offset(9, -1),
        ]);
    }
    canvas.restore();
  }
}
