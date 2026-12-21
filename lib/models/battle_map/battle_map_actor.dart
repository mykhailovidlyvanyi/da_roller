//lib/models/battle_map/battle_map_actor.dart

import 'package:da_roller/models/battle_map/battle_map_token.dart';

// Who changes the battle map: the game master, who may change everything,
// or a hero, who may change only their own token.
class BattleMapActor {
  // Null for the game master.
  final String? _characterId;

  const BattleMapActor.gameMaster() : _characterId = null;

  const BattleMapActor.hero(String characterId) : _characterId = characterId;

  bool get isGameMaster => _characterId == null;

  bool controls(BattleMapToken token) =>
      controlsSource(token.kind, token.sourceId);

  bool controlsSource(BattleMapTokenKind kind, String sourceId) =>
      isGameMaster ||
      (kind == BattleMapTokenKind.hero && sourceId == _characterId);
}
