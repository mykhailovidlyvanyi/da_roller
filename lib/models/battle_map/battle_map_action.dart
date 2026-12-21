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

  AddBattleMapToken({
    String? tokenId,
    required this.kind,
    required this.sourceId,
    required this.name,
  }) : tokenId = tokenId ?? const Uuid().v4();
}

class MoveBattleMapToken extends BattleMapAction {
  final String tokenId;
  final HexCell to;

  const MoveBattleMapToken({required this.tokenId, required this.to});
}

class RemoveBattleMapToken extends BattleMapAction {
  final String tokenId;

  const RemoveBattleMapToken(this.tokenId);
}

// Takes every token off the map.
class ClearBattleMap extends BattleMapAction {
  const ClearBattleMap();
}
