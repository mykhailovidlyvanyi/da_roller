//test/widgets/battle_map/hex_layout_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

void main() {
  test('finds a hexagon by any point well inside it', () {
    // Just inside the closest edge.
    final reach = HexLayout.cellWidth / 2 - 1;

    for (var row = 0; row < BattleMap.rows; row++) {
      for (var column = 0; column < BattleMap.columns; column++) {
        final cell = HexCell(column, row);
        final center = HexLayout.centerOf(cell);

        for (var angle = 0.0; angle < 6.28; angle += 0.5) {
          final point = center + Offset.fromDirection(angle, reach);
          expect(HexLayout.cellAt(point), cell);
        }
      }
    }
  });

  test('a point outside the field is off the map', () {
    final size = HexLayout.mapSize;

    for (final point in [
      const Offset(-40, 100),
      const Offset(100, -40),
      Offset(size.width + 40, 100),
      Offset(100, size.height + 40),
    ]) {
      expect(BattleMap.contains(HexLayout.cellAt(point)), isFalse);
    }
  });

  test('the field holds every hexagon whole', () {
    final field = Offset.zero & HexLayout.mapSize;

    for (final cell in const [
      HexCell(0, 0),
      HexCell(BattleMap.columns - 1, BattleMap.rows - 1),
    ]) {
      final bounds = HexLayout.pathOf(cell).getBounds();
      expect(field.inflate(0.01).contains(bounds.topLeft), isTrue);
      expect(field.inflate(0.01).contains(bounds.bottomRight), isTrue);
    }
  });
}
