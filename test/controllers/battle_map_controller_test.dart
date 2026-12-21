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
