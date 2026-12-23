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

    test('the game master takes back the actions one by one', () {
      final controller = BattleMapController()..perform(_addHero(), by: _hero);
      final start = controller.map.tokens.single.cell;
      controller
        ..perform(
          const MoveBattleMapToken(tokenId: 'token', to: HexCell(10, 10)),
          by: _hero,
        )
        ..perform(const ClearBattleMap(), by: _gm);

      expect(controller.undo(by: _gm), isTrue);
      expect(controller.map.tokens.single.cell, const HexCell(10, 10));

      expect(controller.undo(by: _gm), isTrue);
      expect(controller.map.tokens.single.cell, start);

      expect(controller.undo(by: _gm), isTrue);
      expect(controller.map.tokens, isEmpty);
      expect(controller.canUndo, isFalse);
      expect(controller.undo(by: _gm), isFalse);
    });

    test('a deleted NPC leaves the map and the steps to undo', () {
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

      // Only the step that added the Ogre is left.
      expect(controller.undo(by: _gm), isTrue);
      expect(controller.map.tokens, isEmpty);
      expect(controller.canUndo, isFalse);
    });

    test('tells which steps were undone, after a deleted NPC too', () {
      AddBattleMapToken npc(String npcId) => AddBattleMapToken(
        tokenId: npcId,
        kind: BattleMapTokenKind.npc,
        sourceId: npcId,
        name: npcId,
      );
      final controller = BattleMapController();
      int stepOf(BattleMapAction action) {
        expect(controller.perform(action, by: _gm), isTrue);
        return controller.lastStep;
      }

      final ogre = stepOf(npc('ogre'));
      final genlock = stepOf(npc('genlock'));
      final move = stepOf(
        const MoveBattleMapToken(tokenId: 'ogre', to: HexCell(10, 10)),
      );
      controller.perform(const RemoveNpcFromBattleMap('genlock'), by: _gm);

      List<bool> undone() => [
        for (final step in [ogre, genlock, move]) controller.isUndone(step),
      ];
      expect(undone(), [false, false, false]);
      controller.undo(by: _gm);
      expect(undone(), [false, false, true]);

      // A step taken after an undo is a new one.
      final again = stepOf(
        const MoveBattleMapToken(tokenId: 'ogre', to: HexCell(10, 10)),
      );
      expect(controller.isUndone(again), isFalse);
      controller
        ..undo(by: _gm)
        ..undo(by: _gm);
      expect(controller.isUndone(again), isTrue);
      expect(undone(), [true, false, true]);
    });

    test('a hero cannot undo', () {
      final controller = BattleMapController()..perform(_addHero(), by: _hero);

      expect(controller.undo(by: _hero), isFalse);
      expect(controller.map.tokens, hasLength(1));
    });

    test('a refused action is not a step to undo', () {
      final controller = BattleMapController()
        ..perform(const ClearBattleMap(), by: _gm);

      expect(controller.canUndo, isFalse);
    });

    test('keeps a limited number of steps', () {
      final controller = BattleMapController()..perform(_addHero(), by: _gm);
      for (var i = 0; i < BattleMapController.maxUndoSteps; i++) {
        controller.perform(
          MoveBattleMapToken(tokenId: 'token', to: HexCell(10 + i % 2, 0)),
          by: _gm,
        );
      }

      var steps = 0;
      while (controller.undo(by: _gm)) {
        steps++;
      }

      expect(steps, BattleMapController.maxUndoSteps);
      expect(controller.map.tokens, hasLength(1));
    });
  });
}
