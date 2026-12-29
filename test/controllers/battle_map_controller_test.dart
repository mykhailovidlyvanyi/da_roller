//test/controllers/battle_map_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

const _gm = BattleMapActor.gameMaster();
const _hero = BattleMapActor.hero('alistair');

AddBattleMapToken _addHero() => AddBattleMapToken(
  tokenId: 'token',
  kind: BattleMapTokenKind.hero,
  sourceId: 'alistair',
  name: 'Alistair',
);

void main() {
  group('BattleMapController', () {
    test('notifies about actions that change the map only', () {
      final controller = BattleMapController();
      var notified = 0;
      controller.addListener(() => notified++);

      expect(controller.perform(_addHero(), by: _hero), isTrue);
      expect(controller.perform(_addHero(), by: _hero), isFalse);

      expect(notified, 1);
      expect(controller.map.tokens, hasLength(1));
    });

    test('a deleted NPC leaves the map', () {
      AddBattleMapToken npc(String tokenId, String npcId) => AddBattleMapToken(
        tokenId: tokenId,
        kind: BattleMapTokenKind.npc,
        sourceId: npcId,
        name: npcId,
      );
      final controller = BattleMapController()
        ..perform(npc('g1', 'genlock'), by: _gm)
        ..perform(npc('g2', 'genlock'), by: _gm)
        ..perform(npc('o1', 'ogre'), by: _gm)
        ..perform(
          const MoveBattleMapToken(tokenId: 'g1', to: HexCell(10, 10)),
          by: _gm,
        );

      const delete = RemoveNpcFromBattleMap('genlock');
      expect(controller.perform(delete, by: _hero), isFalse);
      expect(controller.perform(delete, by: _gm), isTrue);
      expect(controller.map.tokens.single.id, 'o1');
    });
  });
}
