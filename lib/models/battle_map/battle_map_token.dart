//lib/models/battle_map/battle_map_token.dart

import 'package:da_roller/models/battle_map/hex_cell.dart';

enum BattleMapTokenKind { hero, npc }

// A hero or a copy of an NPC standing on the battle map.
class BattleMapToken {
  final String id;
  final BattleMapTokenKind kind;

  // Id of the character or of the NPC the token stands for. Copies of one
  // NPC share it.
  final String sourceId;

  // The name at the time the token was added.
  final String name;

  // Tells tokens apart: NPCs of the same name by their label, heroes by
  // their colour. Starts at 1.
  final int number;

  final HexCell cell;

  const BattleMapToken({
    required this.id,
    required this.kind,
    required this.sourceId,
    required this.name,
    required this.cell,
    this.number = 1,
  });

  // The first NPC goes without a number: "Genlock", then "Genlock 2".
  String get label =>
      kind == BattleMapTokenKind.hero || number == 1 ? name : '$name $number';

  BattleMapToken movedTo(HexCell cell) => BattleMapToken(
    id: id,
    kind: kind,
    sourceId: sourceId,
    name: name,
    number: number,
    cell: cell,
  );
}
