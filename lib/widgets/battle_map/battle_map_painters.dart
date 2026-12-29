//lib/widgets/battle_map/battle_map_painters.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';
import 'package:flutter/foundation.dart' show listEquals, setEquals;

// The empty field: hexagons, with the spawn zones tinted.
class BattleMapGridPainter extends CustomPainter {
  const BattleMapGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.mapGrid;
    final surface = Paint()..color = AppColors.surface;
    final heroZone = Paint()
      ..color = AppColors.mapHeroZone.withValues(alpha: 0.12);
    final npcZone = Paint()..color = AppColors.mapNpc.withValues(alpha: 0.12);

    for (var row = 0; row < BattleMap.rows; row++) {
      for (var column = 0; column < BattleMap.columns; column++) {
        final cell = HexCell(column, row);
        final path = HexLayout.pathOf(cell);

        canvas.drawPath(path, surface);
        if (BattleMap.isInSpawnZone(cell, BattleMapTokenKind.hero)) {
          canvas.drawPath(path, heroZone);
        } else if (BattleMap.isInSpawnZone(cell, BattleMapTokenKind.npc)) {
          canvas.drawPath(path, npcZone);
        }
        canvas.drawPath(path, outline);
      }
    }
  }

  @override
  bool shouldRepaint(BattleMapGridPainter oldDelegate) => false;
}

// The zones of an action around [hero], the cell of the token of the hero:
// red where it cannot be made, then where the hero gets to on the way, then
// what it reaches, blue for a helpful one, the nearer range brighter. The hexagon of the hero is left
// as it is.
class BattleMapReachPainter extends CustomPainter {
  final HexCell hero;

  // Where the hero stood at the start of the turn, for the zones that count
  // from there.
  final HexCell turnStart;

  // See ActionReachService.reachOf.
  final List<ReachZone> zones;

  const BattleMapReachPainter({
    required this.hero,
    required this.turnStart,
    required this.zones,
  });

  static Color colorOf(ReachKind kind) => switch (kind) {
    ReachKind.forbidden => AppColors.mapTooFar.withValues(alpha: 0.3),
    ReachKind.move => AppColors.mapMove.withValues(alpha: 0.16),
    ReachKind.attack => AppColors.mapReach.withValues(alpha: 0.28),
    ReachKind.farAttack => AppColors.mapReach.withValues(alpha: 0.12),
    ReachKind.support => AppColors.mapSupport.withValues(alpha: 0.28),
    ReachKind.farSupport => AppColors.mapSupport.withValues(alpha: 0.12),
  };

  // What [cell] is for the action, see ReachZone.kindAt.
  ReachKind? kindOf(HexCell cell) =>
      ReachZone.kindAt(zones, hero: hero, turnStart: turnStart, cell: cell);

  @override
  void paint(Canvas canvas, Size size) {
    final paints = {
      for (final kind in ReachKind.values) kind: Paint()..color = colorOf(kind),
    };

    for (var row = 0; row < BattleMap.rows; row++) {
      for (var column = 0; column < BattleMap.columns; column++) {
        final cell = HexCell(column, row);
        if (kindOf(cell) case final kind?) {
          canvas.drawPath(HexLayout.pathOf(cell), paints[kind]!);
        }
      }
    }
  }

  @override
  bool shouldRepaint(BattleMapReachPainter oldDelegate) =>
      oldDelegate.hero != hero ||
      oldDelegate.turnStart != turnStart ||
      !listEquals(oldDelegate.zones, zones);
}

// The hexagons a spell being placed covers, each with an outline.
class BattleMapAreaPainter extends CustomPainter {
  final Set<HexCell> cells;

  // Blue, as the reach of a helpful spell.
  final bool isHelpful;

  const BattleMapAreaPainter({required this.cells, required this.isHelpful});

  @override
  void paint(Canvas canvas, Size size) {
    final color = isHelpful ? AppColors.mapSupport : AppColors.mapReach;
    final surface = Paint()..color = color.withValues(alpha: 0.3);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.withValues(alpha: 0.8);

    for (final cell in cells) {
      final path = HexLayout.pathOf(cell);
      canvas
        ..drawPath(path, surface)
        ..drawPath(path, outline);
    }
  }

  @override
  bool shouldRepaint(BattleMapAreaPainter oldDelegate) =>
      oldDelegate.isHelpful != isHelpful ||
      !setEquals(oldDelegate.cells, cells);
}

// The hexagons of a zone of a spell. Lighter than those of a cast being placed, as
// zones may lie over each other.
class BattleMapZonePainter extends CustomPainter {
  final Set<HexCell> cells;
  final Color color;

  const BattleMapZonePainter({required this.cells, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final surface = Paint()..color = color.withValues(alpha: 0.16);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.4);

    for (final cell in cells) {
      final path = HexLayout.pathOf(cell);
      canvas
        ..drawPath(path, surface)
        ..drawPath(path, outline);
    }
  }

  @override
  bool shouldRepaint(BattleMapZonePainter oldDelegate) =>
      oldDelegate.color != color || !setEquals(oldDelegate.cells, cells);
}

// A stretch of the way of a token, up to [end]: 0 is where the token stood, 1
// where it would land.
typedef WayStretch = ({double end, Color color});

// The way of a token being dragged: from where it stood to the hexagon it
// would land on.
class BattleMapMovePainter extends CustomPainter {
  final HexCell from;
  final HexCell to;

  // From the start of the way to its end.
  final List<WayStretch> stretches;

  const BattleMapMovePainter({
    required this.from,
    required this.to,
    required this.stretches,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final color = stretches.last.color;

    if (BattleMap.contains(to)) {
      final path = HexLayout.pathOf(to);
      canvas
        ..drawPath(path, Paint()..color = color.withValues(alpha: 0.2))
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = color,
        );
    }

    final start = HexLayout.centerOf(from);
    final way = HexLayout.centerOf(to) - start;
    var done = 0.0;

    for (final stretch in stretches) {
      canvas.drawLine(
        start + way * done,
        start + way * stretch.end,
        Paint()
          ..strokeWidth = 3
          ..color = stretch.color,
      );
      done = stretch.end;
    }
  }

  @override
  bool shouldRepaint(BattleMapMovePainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      !listEquals(oldDelegate.stretches, stretches);
}
