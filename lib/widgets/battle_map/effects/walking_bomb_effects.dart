//lib/widgets/battle_map/effects/walking_bomb_effects.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/effects/token_effects.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

const double _unit = MapEffect.unit;
const Color _venomColor = Color(0xFFC9F04A);
const Color _bloodColor = Color(0xFFC4182B);

// Two twisted streams of venom that fly from the caster to the victim.
class VenomEffect extends MapEffect {
  static const double _seconds = 0.75;
  static const int _drops = 26;

  final Offset from;
  final Offset Function() to;
  final VoidCallback? onHit;
  double _time = 0;

  VenomEffect({required this.from, required this.to, this.onHit});

  @override
  bool get isDone => _time >= _seconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;
    if (isDone) onHit?.call();
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final way = to() - from;
    final aside = Offset.fromDirection(way.direction + pi / 2, 11 * _unit);

    for (var i = 0; i < _drops; i++) {
      final part = _time / _seconds * 1.35 - i * 0.014;
      if (part <= 0 || part >= 1) continue;

      final wave = sin(part * 11 + (i.isOdd ? pi : 0)) * sin(part * pi);
      canvas.drawCircle(
        from + way * part + aside * wave,
        (5.5 - i * 0.15) * _unit,
        Paint()
          ..color = (i.isOdd ? _venomColor : _bloodColor).withValues(
            alpha: 1 - i / 30,
          ),
      );
    }
  }
}

// The venom in the blood of a token: veins that beat, the faster the closer
// it is to death. It lasts until it is cured or bursts.
class InfectionEffect extends MapEffect {
  static const double _swellSeconds = 1.1;

  final Offset Function() at;

  // The part of the Health the token has lost, from 0 to 1.
  final double Function() lostHealth;

  // Caught from the burst of another one. It does not burst itself.
  final bool isSecondary;

  // How far the burst reaches, in hexagons, and the cell it is around.
  final int burstRadius;
  final HexCell Function()? cell;

  final VoidCallback? onBurst;

  // Of the veins: the angle, then how each of them bends.
  final List<(double, double, double)> _veins = [];
  final ParticleTap _tap = ParticleTap();

  double _sickness = 0;
  double _beat = 0;
  double? _swelling;
  Path? _burstArea;
  bool _isCured = false;
  bool _isDone = false;

  InfectionEffect({
    required this.at,
    required this.lostHealth,
    this.isSecondary = false,
    this.burstRadius = 2,
    this.cell,
    this.onBurst,
  });

  @override
  bool get isDone => _isDone;

  bool get isSwelling => _swelling != null;

  // How much larger the token looks now.
  double get scale {
    if (_swelling case final swelling?) {
      final part = swelling / _swellSeconds;
      return 1 + 0.5 * part * part;
    }
    return 1 + 0.07 * _sickness * (1 + sin(_beat));
  }

  // The venom leaves with a puff.
  void cure() => _isCured = true;

  // The token has died of it: it swells and bursts.
  void swell() {
    _swelling ??= 0;
    if (cell case final cell?) {
      _burstArea = MapEffect.areaAround(cell(), burstRadius);
    }
  }

  // It goes away without a trace, such as with a token killed otherwise.
  void stop() => _isDone = true;

  @override
  void step(double dt, MapEffectScene scene) {
    if (_isDone) return;
    if (_veins.isEmpty) {
      for (var i = 0; i < 6; i++) {
        _veins.add((
          i * pi / 3 + scene.between(0, 0.6),
          scene.between(-0.3, 0.3),
          scene.between(-0.25, 0.25),
        ));
      }
    }

    if (_isCured) {
      _isDone = true;
      MapEffect.puff(
        scene,
        at(),
        count: 18,
        ramp: ParticleRamp.venom,
        spread: 14,
        size: (5, 10),
      );
      return;
    }

    if (_swelling case final swelling?) {
      _sickness = 1;
      _swelling = swelling + dt;
      if (_swelling! >= _swellSeconds) {
        _isDone = true;
        onBurst?.call();
        return;
      }
    } else {
      final wanted = isSecondary ? 0.45 : 0.35 + 0.65 * lostHealth();
      _sickness += (wanted - _sickness) * min(1, dt * 4);
    }
    _beat += dt * (4 + 9 * _sickness);

    final due = _tap.take(dt, scene.amount((4 + 16 * _sickness).round()));
    for (var i = 0; i < due; i++) {
      scene.particles.add(
        Particle(
          at: at() + scene.inBox(15, 12) * _unit,
          velocity:
              Offset(scene.between(-5, 5), scene.between(-38, -16)) * _unit,
          life: scene.between(0.5, 1),
          size: scene.between(1.5, 3.5) * _unit,
          ramp: scene.random.nextDouble() < 0.6
              ? ParticleRamp.venom
              : ParticleRamp.blood,
          look: ParticleLook.dot,
          drag: 0.4,
        ),
      );
    }
  }

  // Who will be caught by the burst.
  @override
  void paintGround(Canvas canvas, MapEffectScene scene) {
    if ((_swelling, _burstArea) case (final swelling?, final area?)) {
      canvas.drawPath(
        area,
        Paint()
          ..color = const Color(0xFFE24B4A)
              .withValues(alpha: 0.16 + 0.12 * sin(swelling * 22)),
      );
    }
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    final center = at();
    final radius = TokenEffect.tokenRadius * scale;
    final beat = 0.5 + 0.5 * sin(_beat);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = (isSecondary ? const Color(0xFF6F8F1F) : _bloodColor)
            .withValues(alpha: _sickness * (0.25 + 0.35 * beat)),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5 + 1.6 * beat * _sickness
      ..color = _venomColor.withValues(alpha: min(1, 0.35 + 0.6 * _sickness));
    for (final (angle, bend, end) in _veins) {
      canvas.drawPath(
        Path()..addPolygon([
          center + Offset.fromDirection(angle, radius * 0.95),
          center + Offset.fromDirection(angle + bend, radius * 0.68),
          center + Offset.fromDirection(angle + end, radius * 0.46),
        ], false),
        line,
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = _venomColor.withValues(alpha: min(1, _sickness * 2)),
    );
  }
}

// The burst of a walking bomb, with stains that stay on the ground for a
// while.
class BloodBurstEffect extends MapEffect {
  static const double _waveSeconds = 0.55;
  static const double _stainSeconds = 8;

  final Offset at;

  // In hexagons.
  final int radius;

  // Leaves venom in the air.
  final bool isVirulent;

  final List<(Offset, double)> _stains = [];
  double _time = 0;

  BloodBurstEffect({
    required this.at,
    this.radius = 2,
    this.isVirulent = false,
  });

  double get _reach => (radius + 0.2) * HexLayout.cellWidth;

  @override
  bool get isDone => _time >= _stainSeconds;

  @override
  void step(double dt, MapEffectScene scene) {
    if (_time == 0) _burst(scene);
    _time += dt;
  }

  void _burst(MapEffectScene scene) {
    MapEffect.burst(
      scene,
      at,
      count: 150,
      speed: 430,
      ramp: ParticleRamp.blood,
      look: ParticleLook.drop,
      life: (0.35, 0.95),
      size: (3, 8),
      drag: 3.6,
    );
    MapEffect.puff(
      scene,
      at,
      count: 20,
      ramp: isVirulent ? ParticleRamp.venom : ParticleRamp.bloodMist,
    );
    scene.shakeBy(11);

    _stains.add((at, 24 * _unit));
    for (var i = 0; i < scene.amount(30); i++) {
      _stains.add((
        at + scene.direction() * (_reach * sqrt(scene.random.nextDouble())),
        scene.between(2, 9) * _unit,
      ));
    }
  }

  @override
  void paintGround(Canvas canvas, MapEffectScene scene) {
    final strength =
        min(1.0, _time * 5) * min(1.0, (_stainSeconds - _time) / 2);
    final paint = Paint()
      ..color = const Color(0xFF5C0D17)
          .withValues(alpha: 0.7 * strength.clamp(0, 1));

    for (final (place, size) in _stains) {
      canvas.drawCircle(place, size, paint);
    }
  }

  @override
  void paint(Canvas canvas, MapEffectScene scene) {
    MapEffect.paintGlow(
      canvas,
      at,
      _reach,
      ParticleRamp.blood.colors.first,
      0.9 * scene.style.density * exp(-7 * _time),
      scene,
    );
    MapEffect.paintWave(
      canvas,
      at,
      _reach,
      ParticleRamp.blood.colors[1],
      _time / _waveSeconds,
      scene,
    );
  }
}
