//lib/widgets/battle_map/hex_layout.dart

import 'dart:math';
import 'dart:ui';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

// Where the hexagons of the battle map lie on the canvas.
abstract final class HexLayout {
  // From the middle of a hexagon to its corner.
  static const double radius = 32;

  static final double cellWidth = radius * sqrt(3);
  static const double _rowHeight = radius * 1.5;

  static final Size mapSize = Size(
    // The odd rows stick out by half a hexagon.
    (BattleMap.columns + 0.5) * cellWidth,
    (BattleMap.rows - 1) * _rowHeight + 2 * radius,
  );

  static Offset centerOf(HexCell cell) => Offset(
    (cell.column + 0.5 + (cell.row.isOdd ? 0.5 : 0)) * cellWidth,
    cell.row * _rowHeight + radius,
  );

  // The hexagon under [point]: the one with the closest middle. It may lie
  // off the map.
  static HexCell cellAt(Offset point) {
    final nearRow = ((point.dy - radius) / _rowHeight).round();

    HexCell? best;
    var bestDistance = double.infinity;

    for (var row = nearRow - 1; row <= nearRow + 1; row++) {
      final shift = row.isOdd ? 0.5 : 0;
      final column = (point.dx / cellWidth - 0.5 - shift).round();
      final cell = HexCell(column, row);
      final distance = (centerOf(cell) - point).distanceSquared;

      if (distance < bestDistance) {
        best = cell;
        bestDistance = distance;
      }
    }

    return best!;
  }

  static Path pathOf(HexCell cell) {
    final center = centerOf(cell);

    return Path()..addPolygon([
      for (var corner = 0; corner < 6; corner++)
        center + Offset.fromDirection(pi / 6 + corner * pi / 3, radius),
    ], true);
  }
}
