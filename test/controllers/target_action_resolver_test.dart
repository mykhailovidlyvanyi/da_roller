//test/controllers/target_action_resolver_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/services/character_status_service.dart';

import '../repositories/fake_battle_map_table.dart';

void main() {
  test('a reroll of a hit on a hero of this device gives the bonus back '
      'last', () {
    const target = RollTarget(
      name: 'Bran',
      tokenId: 'bran',
      characterId: 'bran',
    );
    final bran = Character(
      combat: CharacterCombat(maxHealth: 20, currentHealth: 20, bonusHealth: 5),
    );
    final map = BattleMapController()
      ..perform(
        AddBattleMapToken(
          tokenId: 'bran',
          kind: BattleMapTokenKind.hero,
          sourceId: bran.id,
          name: 'Bran',
        ),
        by: const BattleMapActor.gameMaster(),
      );
    final history = RollHistoryController();
    addTearDown(map.dispose);
    addTearDown(history.dispose);
    final resolver = TargetActionResolver(
      battleMap: map,
      npcs: null,
      heroById: (_) => bran,
      tests: null,
      rollHistory: history,
      actorId: () => 'aria',
    );
    final armor = CharacterStatusService.armor(bran);
    DiceRollResult damage(int amount) => DiceRollResult(
      roll: DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        modifier: armor + amount - 1,
        target: target,
      ),
      diceResults: [1],
    );

    final first = damage(6);
    resolver.hitTarget(first, isPenetrating: false);
    expect((bran.combat.currentHealth, bran.combat.bonusHealth), (19, 0));

    resolver.rerollHit(first, damage(2));
    expect((bran.combat.currentHealth, bran.combat.bonusHealth), (20, 3));
  });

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

    DiceRollResult damage(int amount, {int penetrating = 0}) => DiceRollResult(
      roll: DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        modifier: amount - 1,
        target: target,
        penetratingBonus: penetrating,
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
      resolver.hitTargets(damage(3), const [
        (target: target, share: (dice: 1, bonus: 0)),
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

    test('the piercing part of the damage pierces armour in a reroll too', () {
      roster.update(roster.npcs.single.copyWith(armorRatingOverride: () => 5));
      final first = damage(9, penetrating: 2);
      resolver.hitTarget(first, isPenetrating: false);
      // 2 of the 9 and what is above 5 of the other 7: 4 of the 5 of the bonus.
      expect(state(), (20, 1));

      resolver.rerollHit(first, damage(4, penetrating: 2));
      expect(state(), (20, 3));
    });

    test('a reroll replaces the damage of its own hit, not of the last', () {
      final first = damage(8);
      resolver
        ..hitTarget(first, isPenetrating: true)
        ..hitTarget(damage(4), isPenetrating: true);
      expect(state(), (13, 0));

      resolver.rerollHit(first, damage(6));
      expect(state(), (15, 0));
    });

    test('a reroll of a hit that did not reach the table gives back only the '
        'bonus', () async {
      final exchange = FakeBattleMapTable().join('gm');
      map.connect(exchange);

      for (final (amount, health, bonus) in [(3, 20, 2), (10, 15, 0)]) {
        final copy = roster.copyOf(map.map.tokenById('w1')!)!;
        copy.character.combat.bonusHealth = 5;
        roster.updateCopy('w1', copy);
        final first = damage(40);
        exchange.isBroken = true;
        resolver.hitTarget(first, isPenetrating: true);
        expect(state(), (0, 0));
        await pumpEventQueue();
        exchange.isBroken = false;
        expect(state(), (20, 0));

        resolver.rerollHit(first, damage(amount));
        expect(state(), (health, bonus));
        expect(note(), (25, health + bonus));
        await pumpEventQueue();
        map.perform(
          const SetBattleMapTokenHealth(
            tokenId: 'w1',
            health: 20,
            maxHealth: 20,
          ),
          by: const BattleMapActor.gameMaster(),
        );
        await pumpEventQueue();
      }
    });

    test('a reroll gives back no more than the target had to lose', () {
      final first = damage(40);
      final second = damage(30);
      final third = damage(3);
      resolver
        ..hitTarget(first, isPenetrating: true)
        ..rerollHit(first, second);
      expect(state(), (0, 0));

      resolver.rerollHit(second, third);
      expect(state(), (20, 2));
      expect(note(), (25, 22));
    });
  });

  DiceRollResult healing(RollTarget target, int amount) => DiceRollResult(
    roll: DiceRoll(
      type: DiceRollType.damage,
      diceCount: 1,
      modifier: amount - 1,
      target: target,
    ),
    diceResults: [1],
  );

  test('a hero of this device without a table of tests is healed at once', () {
    const target = RollTarget(
      name: 'Bran',
      tokenId: 'bran',
      characterId: 'bran',
    );
    var bran = Character(
      combat: CharacterCombat(maxHealth: 30, currentHealth: 28),
    );
    final history = RollHistoryController();
    addTearDown(history.dispose);
    final resolver = TargetActionResolver(
      battleMap: null,
      npcs: null,
      heroById: (_) => bran,
      onHeroChanged: (hero) => bran = hero,
      tests: null,
      rollHistory: history,
      actorId: () => 'aria',
    );

    final first = healing(target, 5);
    resolver.healTarget(first);
    expect(bran.combat.currentHealth, 30);
    resolver.rerollHit(first, healing(target, 1));
    expect(bran.combat.currentHealth, 29);
  });

  test('the sheet of an NPC heals itself without a token, its copies stay as '
      'they are', () {
    final npc = Npc(id: 'warden')
        .withHealthAndMana(maxHealth: 20, maxMana: null);
    npc.character.combat.currentHealth = 5;
    final roster = NpcRosterController()..addAll([npc]);
    final map = BattleMapController()
      ..perform(
        AddBattleMapToken(
          tokenId: 'w1',
          kind: BattleMapTokenKind.npc,
          sourceId: 'warden',
          name: 'Warden',
          health: 7,
          maxHealth: 20,
        ),
        by: const BattleMapActor.gameMaster(),
      );
    final history = RollHistoryController();
    addTearDown(() {
      history.dispose();
      map.dispose();
      roster.dispose();
    });
    TargetActionResolver(
      battleMap: map,
      npcs: roster,
      heroById: null,
      tests: null,
      rollHistory: history,
      actorId: () => null,
      isGameMaster: true,
    ).healTarget(
      healing(const RollTarget(name: 'Warden', tokenId: 'warden'), 6),
    );

    expect(roster.npcs.single.character.combat.currentHealth, 11);
    expect(map.map.tokenById('w1')!.health, 7);
  });

  test(
    'a reroll of healing that did not reach the table gives its own alone',
    () async {
      const target = RollTarget(name: 'Warden', tokenId: 'w1');
      final roster = NpcRosterController()
        ..addAll([
          Npc(id: 'warden').withHealthAndMana(maxHealth: 20, maxMana: null),
        ]);
      final map = BattleMapController()
        ..perform(
          AddBattleMapToken(
            tokenId: 'w1',
            kind: BattleMapTokenKind.npc,
            sourceId: 'warden',
            name: 'Warden',
            health: 5,
            maxHealth: 20,
          ),
          by: const BattleMapActor.gameMaster(),
        );
      final history = RollHistoryController();
      addTearDown(() {
        history.dispose();
        map.dispose();
        roster.dispose();
      });
      final resolver = TargetActionResolver(
        battleMap: map,
        npcs: roster,
        heroById: null,
        tests: null,
        rollHistory: history,
        actorId: () => null,
        isGameMaster: true,
      );
      final exchange = FakeBattleMapTable().join('gm');
      map.connect(exchange);
      exchange.isBroken = true;
      final first = healing(target, 6);
      resolver.healTarget(first);
      expect(map.map.tokenById('w1')!.health, 11);
      await pumpEventQueue();
      exchange.isBroken = false;
      expect(map.map.tokenById('w1')!.health, 5);

      resolver.rerollHit(first, healing(target, 2));
      expect(map.map.tokenById('w1')!.health, 7);
    },
  );
}
