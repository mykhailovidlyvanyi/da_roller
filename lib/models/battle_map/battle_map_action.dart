//lib/models/battle_map/battle_map_action.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

// One change of the battle map. BattleMap.apply decides whether it is
// allowed and what comes out of it.
sealed class BattleMapAction {
  const BattleMapAction();
}

// Puts a hero or one more copy of an NPC into its spawn zone.
class AddBattleMapToken extends BattleMapAction {
  final String tokenId;
  final BattleMapTokenKind kind;
  final String sourceId;
  final String name;

  // The Health of an NPC copy, see BattleMapToken. Null for a hero.
  final int? health;
  final int? maxHealth;

  // Where the token is wanted and its number, see BattleMapToken. When they
  // are taken by then, or null, the map gives it the next free ones.
  final HexCell? cell;
  final int? number;

  AddBattleMapToken({
    String? tokenId,
    required this.kind,
    required this.sourceId,
    required this.name,
    this.health,
    this.maxHealth,
    this.cell,
    this.number,
  }) : tokenId = tokenId ?? const Uuid().v4();
}

class MoveBattleMapToken extends BattleMapAction {
  final String tokenId;
  final HexCell to;

  const MoveBattleMapToken({required this.tokenId, required this.to});
}

// Changes the Health of a token that has its own: takes it off for the damage
// of a hit, below 0, and gives it back above 0, as when a reroll deals less.
// Anyone may, as anyone may attack the token.
class ChangeBattleMapTokenHealth extends BattleMapAction {
  final String tokenId;
  final int change;

  const ChangeBattleMapTokenHealth({
    required this.tokenId,
    required this.change,
  });
}

// Sets the Health of a copy of an NPC and the most of it, as its sheet does.
// Only the game master may.
class SetBattleMapTokenHealth extends BattleMapAction {
  final String tokenId;
  final int health;
  final int maxHealth;

  const SetBattleMapTokenHealth({
    required this.tokenId,
    required this.health,
    required this.maxHealth,
  });
}

class RemoveBattleMapToken extends BattleMapAction {
  final String tokenId;

  const RemoveBattleMapToken(this.tokenId);
}

// Takes every copy of a deleted NPC off the map. Nothing brings them back, see
// BattleMapController.
class RemoveNpcFromBattleMap extends BattleMapAction {
  final String npcId;

  const RemoveNpcFromBattleMap(this.npcId);
}

// Takes every token off the map.
class ClearBattleMap extends BattleMapAction {
  const ClearBattleMap();
}
