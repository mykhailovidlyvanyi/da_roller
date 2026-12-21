//lib/widgets/battle_map/battle_map_painters.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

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

// The way of a token being dragged: from where it stood to the hexagon it
// would land on.
class BattleMapMovePainter extends CustomPainter {
  final HexCell from;
  final HexCell to;

  // False when the token would go back.
  final bool isAllowed;

  const BattleMapMovePainter({
    required this.from,
    required this.to,
    required this.isAllowed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final color = isAllowed ? AppColors.action : AppColors.error;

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

    canvas.drawLine(
      HexLayout.centerOf(from),
      HexLayout.centerOf(to),
      Paint()
        ..strokeWidth = 2.5
        ..color = color.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(BattleMapMovePainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.isAllowed != isAllowed;
}
