//test/controllers/target_action_resolver_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';

void main() {
  group('a hit on a copy of an NPC with bonus Health', () {
    const target = RollTarget(name: 'Warden', tokenId: 'w1');
    late NpcRosterController roster;
    late BattleMapController map;
    late RollHistoryController history;
    late TargetActionResolver resolver;

    // 20 Health and 5 more of the bonus, no armour.
    setUp(() {
      final npc = Npc(id: 'warden')
          .withHealthAndMana(maxHealth: 20, maxMana: null);
      roster = NpcRosterController()..addAll([npc]);
      map = BattleMapController()
        ..perform(
          AddBattleMapToken(
            tokenId: 'w1',
            kind: BattleMapTokenKind.npc,
            sourceId: 'warden',
            name: 'Warden',
            health: 20,
            maxHealth: 20,
          ),
          by: const BattleMapActor.gameMaster(),
        );
      final copy = roster.copyOf(map.map.tokenById('w1')!)!;
      copy.character.combat.bonusHealth = 5;
      roster.updateCopy('w1', copy);

      history = RollHistoryController();
      resolver = TargetActionResolver(
        battleMap: map,
        npcs: roster,
        heroById: null,
        tests: null,
        rollHistory: history,
        actorId: () => null,
        isGameMaster: true,
      );
    });
    tearDown(() {
      history.dispose();
      map.dispose();
      roster.dispose();
    });

    DiceRollResult damage(int amount) => DiceRollResult(
      roll: DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        modifier: amount - 1,
        target: target,
      ),
      diceResults: [1],
    );

    (int health, int bonus) state() {
      final token = map.map.tokenById('w1')!;
      return (
        token.health!,
        roster.copyOf(token)!.character.combat.bonusHealth,
      );
    }

    (int before, int after) note() {
      final note = history.entries.whereType<HealthNote>().last;
      return (note.before, note.after);
    }

    test('takes the bonus first', () {
      resolver.hitTarget(damage(6), isPenetrating: true);

      expect(state(), (19, 0));
      expect(note(), (25, 19));
      expect(roster.npcs.single.character.combat.bonusHealth, 0);
    });

    test('takes the bonus alone when that is enough', () {
      resolver.hitTargets(const [
        (target: target, damage: 3),
      ], isPenetrating: true);

      expect(state(), (20, 2));
      expect(note(), (25, 22));
    });

    test('a reroll counts from the bonus before the first roll', () {
      final first = damage(6);
      final second = damage(3);
      final third = damage(8);
      resolver
        ..hitTarget(first, isPenetrating: true)
        ..rerollHit(first, second);
      expect(state(), (20, 2));
      expect(note(), (25, 22));

      resolver.rerollHit(second, third);
      expect(state(), (17, 0));
      expect(note(), (25, 17));
    });
  });
}
