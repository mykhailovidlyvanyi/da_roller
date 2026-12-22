//lib/widgets/battle_map/effects/hex_area.dart

import 'dart:math';
import 'dart:ui';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// The hexagons an effect covers.
abstract final class HexArea {
  // Those of the map up to [radius] steps from [center].
  static List<HexCell> around(HexCell center, int radius) => [
    for (final cell in _near(center, radius))
      if (BattleMap.contains(cell)) cell,
  ];

  // The [length] hexagons in a line out of [from] that points closest to
  // [to], without [from]. The line may leave the map.
  static List<HexCell> strip(HexCell from, HexCell to, int length) {
    final start = HexLayout.centerOf(from);
    final wanted = (HexLayout.centerOf(to) - start).direction;

    double turnTo(HexCell cell) {
      final turn = (HexLayout.centerOf(cell) - start).direction - wanted;
      return atan2(sin(turn), cos(turn)).abs();
    }

    final end = _near(from, length)
        .where((cell) => cell.distanceTo(from) == length)
        .reduce((best, cell) => turnTo(cell) < turnTo(best) ? cell : best);
    final way = HexLayout.centerOf(end) - start;

    // The nudge settles the points right between two hexagons.
    return [
      for (var step = 1; step <= length; step++)
        HexLayout.cellAt(
          start + way * (step / length) + const Offset(0.01, 0.02),
        ),
    ];
  }

  static Path pathOf(Iterable<HexCell> cells) => cells.fold(
    Path(),
    (path, cell) => path..addPath(HexLayout.pathOf(cell), Offset.zero),
  );

  static Iterable<HexCell> _near(HexCell center, int radius) sync* {
    for (var row = center.row - radius; row <= center.row + radius; row++) {
      for (
        var column = center.column - radius;
        column <= center.column + radius;
        column++
      ) {
        final cell = HexCell(column, row);
        if (cell.distanceTo(center) <= radius) yield cell;
      }
    }
  }
}
