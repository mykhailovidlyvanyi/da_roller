//lib/widgets/battle_map/effects/breath_effect.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/effects/hex_area.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

enum BreathKind { fire, cold }

// A blast of fire or cold out of the hands, along a strip of [cells], see
// HexArea.strip. It spreads a little to the end for the looks: only the cells
// of the strip are hit.
class BreathEffect extends MapEffect {
  static const double _unit = MapEffect.unit;
  static const double _breathSeconds = 1.1;
  static const double _markSeconds = 3.2;

  final BreathKind kind;
  final HexCell from;
  final List<HexCell> cells;

  // The moment the front of the blast gets to a cell.
  final ValueChanged<HexCell>? onHit;

  final Offset _start;
  final double _direction;
  final double _length;
  final Path _area;
  final ParticleTap _tap = ParticleTap();
  double _time = 0;
  int _hits = 0;

  BreathEffect({
    required this.kind,
    required this.from,
    required this.cells,
    this.onHit,
  }) : _start = HexLayout.centerOf(from),
       _direction = (HexLayout.centerOf(cells.last) - HexLayout.centerOf(from))
           .direction,
       _length =
           (HexLayout.centerOf(cells.last) - HexLayout.centerOf(from))
               .distance +
           0.45 * HexLayout.cellWidth,
       _area = HexArea.pathOf(cells);

  bool get _isCold => kind == BreathKind.cold;

  @override
  bool get isDone => _time >= _markSeconds;

  @override
  void step(double dt, MapEffectScene scene) {
    _time += dt;

    while (_hits < cells.length &&
        _time >= 0.12 + 0.35 * (_hits + 1) / cells.length) {
      onHit?.call(cells[_hits++]);
    }
    if (_time >= _breathSeconds) return;

    final due = _tap.take(dt, scene.amount(420));
    for (var i = 0; i < due; i++) {
      _breathe(scene);
    }
    scene.shakeBy(_isCold ? 1 : 1.8);
  }

  void _breathe(MapEffectScene scene) {
    final aside = scene.between(-1, 1);
    final angle = _direction + aside * 0.055 + scene.between(-0.03, 0.03);
    final at =
        _start +
        Offset.fromDirection(_direction, 20 * _unit) +
        Offset.fromDirection(
          _direction + pi / 2,
          aside * 0.22 * HexLayout.cellWidth,
        );
    final speed = (_length - 24 * _unit) / 0.42 * scene.between(0.65, 1);
    final chance = scene.random.nextDouble();

    if (!_isCold) {
      scene.particles.add(
        Particle(
          at: at,
          velocity: Offset.fromDirection(angle, speed),
          life: scene.between(0.35, 0.62),
          size: scene.between(7, 12) * _unit,
          ramp: ParticleRamp.fire,
          look: ParticleLook.cloud,
          drag: 1.4,
          opacity: 0.5,
        ),
      );
      if (chance < 0.06) {
        MapEffect.puff(
          scene,
          _start +
              Offset.fromDirection(_direction, _length * scene.between(0.4, 1)),
          count: 1,
          ramp: ParticleRamp.smoke,
          spread: 4,
          size: (9, 16),
        );
      }
      return;
    }

    scene.particles.add(switch (chance) {
      < 0.3 => Particle(
        at: at,
        velocity: Offset.fromDirection(angle, speed),
        life: scene.between(0.45, 0.62),
        size: 4 * _unit,
        ramp: ParticleRamp.ice,
        look: ParticleLook.shard,
        drag: 1.4,
      ),
      < 0.45 => Particle(
        at: at,
        velocity: Offset.fromDirection(angle, speed * 0.9),
        life: scene.between(0.9, 1.8),
        size: scene.between(2, 3.5) * _unit,
        ramp: ParticleRamp.ice,
        look: ParticleLook.flake,
        drag: 2.3,
      ),
      _ => Particle(
        at: at,
        velocity: Offset.fromDirection(angle, speed),
        life: scene.between(0.45, 0.65),
        size: scene.between(8, 13) * _unit,
        ramp: ParticleRamp.ice,
        look: ParticleLook.cloud,
        drag: 1.4,
        opacity: 0.35,
      ),
    });
  }

  // Scorched or frosted ground, which fades.
  @override
  void paintGround(Canvas canvas, MapEffectScene scene) {
    final left = min(1.0, (1 - _time / _markSeconds) * 2.5);
    final strength = min(1.0, _time * 3) * left;

    canvas.drawPath(
      _area,
      Paint()
        ..color = _isCold
            ? const Color(0xFFBFEAFF).withValues(alpha: 0.38 * strength)
            : const Color(0xFF120B08).withValues(alpha: 0.5 * strength),
    );
    MapEffect.paintArea(
      canvas,
      _area,
      _isCold ? const Color(0xFF8FD3F5) : const Color(0xFFEFB95A),
      strength: left,
    );
  }
}
