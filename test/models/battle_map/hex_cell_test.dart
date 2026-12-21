//test/models/battle_map/hex_cell_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/hex_cell.dart';

void main() {
  // The cells one step away, in reading order.
  List<HexCell> neighbours(HexCell cell) => [
    for (var row = cell.row - 2; row <= cell.row + 2; row++)
      for (var column = cell.column - 2; column <= cell.column + 2; column++)
        if (cell.distanceTo(HexCell(column, row)) == 1) HexCell(column, row),
  ];

  group('HexCell', () {
    test('has six neighbours in an even row', () {
      expect(neighbours(const HexCell(5, 4)), const [
        HexCell(4, 3),
        HexCell(5, 3),
        HexCell(4, 4),
        HexCell(6, 4),
        HexCell(4, 5),
        HexCell(5, 5),
      ]);
    });

    test('has six neighbours in an odd row, shifted to the right', () {
      expect(neighbours(const HexCell(5, 5)), const [
        HexCell(5, 4),
        HexCell(6, 4),
        HexCell(4, 5),
        HexCell(6, 5),
        HexCell(5, 6),
        HexCell(6, 6),
      ]);
    });

    test('counts steps along a row, down a column and across', () {
      const start = HexCell(0, 0);

      expect(start.distanceTo(start), 0);
      expect(start.distanceTo(const HexCell(7, 0)), 7);
      expect(start.distanceTo(const HexCell(0, 6)), 6);
      // Four rows down also lead two columns to the right.
      expect(start.distanceTo(const HexCell(5, 4)), 7);
      expect(const HexCell(5, 4).distanceTo(start), 7);
    });
  });
}
