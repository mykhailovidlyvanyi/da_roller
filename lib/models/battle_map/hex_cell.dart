//lib/models/battle_map/hex_cell.dart

import 'dart:math';

// One hexagon of the battle map. The hexagons stand on a corner, and every
// odd row is shifted half a hexagon to the right.
class HexCell {
  final int column;
  final int row;

  const HexCell(this.column, this.row);

  // How many steps from hexagon to hexagon lead to [other].
  int distanceTo(HexCell other) {
    final dq = other._q - _q;
    final dr = other.row - row;

    return max(max(dq.abs(), dr.abs()), (dq + dr).abs());
  }

  // The column in slanted (axial) coordinates, where the shift of the odd
  // rows does not get in the way of counting steps.
  int get _q => column - (row - (row & 1)) ~/ 2;

  @override
  bool operator ==(Object other) =>
      other is HexCell && other.column == column && other.row == row;

  @override
  int get hashCode => Object.hash(column, row);

  @override
  String toString() => 'HexCell($column, $row)';
}
