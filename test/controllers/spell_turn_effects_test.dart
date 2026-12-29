//test/controllers/spell_turn_effects_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/app_localizations_en.dart';
import 'package:da_roller/controllers/roll_follow_up_controller.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/services/dice_roll_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';

import '../helpers/spell_devices.dart';
import '../repositories/fake_battle_map_table.dart';

// What the spells do on the turns of their targets, between the devices of Aria, of
// Bran and of the game master with the Genlocks. The turns go: Aria, Bran, the two
// Genlocks. Everybody has 40 Health, Magic 4 and spellpower 14.
void main() {
  late FakeBattleMapTable maps;
  late SpellBus events;
  late SpellDevice gm;
  late SpellDevice aria;
  late SpellDevice bran;

  setUp(() async {
    maps = FakeBattleMapTable();
    events = SpellBus();
    gm = SpellDevice();
    aria = SpellDevice(hero: spellHero('Aria'));
    bran = SpellDevice(hero: spellHero('Bran'));
    await gm.sit(maps, events, 'gm');
    await aria.sit(maps, events, 'aria');
    await bran.sit(maps, events, 'bran');
    await pumpEventQueue();
  });
  tearDown(() {
    for (final device in [gm, aria, bran]) {
      device.dispose();
    }
  });

  void place(String id, int index) {
    final isNpc = id.startsWith('g');
    gm.map
      ..perform(
        AddBattleMapToken(
          tokenId: id,
          kind: isNpc ? BattleMapTokenKind.npc : BattleMapTokenKind.hero,
          sourceId: isNpc ? 'genlock-npc' : id,
          name: isNpc ? 'Genlock' : id,
          health: isNpc ? 40 : null,
          maxHealth: isNpc ? 40 : null,
        ),
        by: gameMaster,
      )
      ..perform(
        MoveBattleMapToken(tokenId: id, to: HexCell(8 + index, 8)),
        by: gameMaster,
      );
  }

  Future<void> meet({bool fights = true}) async {
    const ids = ['aria', 'bran', 'g1', 'g2'];
    for (final (index, id) in ids.indexed) {
      place(id, index);
      if (!fights) continue;
      gm.map.perform(
        RollInitiative(
          tokenId: id,
          roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
        ),
        by: gameMaster,
      );
    }
    if (fights) gm.map.perform(const BeginEncounter(), by: gameMaster);
    await pumpEventQueue();
  }

  SpellDevice ownerOf(String id) => switch (id) {
    'aria' => aria,
    'bran' => bran,
    _ => gm,
  };
  Character sheet(String id) => ownerOf(id).sheet(id);

  // Ends turns until it is the one of Aria again, or [turns] of them.
  Future<void> next([int turns = 1]) async {
    for (var turn = 0; turn < turns; turn++) {
      gm.next();
      await pumpEventQueue();
    }
  }

  const round = 4;

  Future<void> answer(String id, {required bool passes}) async {
    await pumpEventQueue();
    ownerOf(id).answer(id, passes: passes);
    await pumpEventQueue();
  }

  // Aria casts the spell, and each of [on] rolls its test, when it has one.
  Future<String> cast(
    String spellId, {
    List<String> on = const ['bran'],
    Set<String> passing = const {},
    SpellDevice? by,
    String casterId = 'aria',
    int step = 0,
  }) async {
    final id = (by ?? aria).cast(
      casterId,
      spellId,
      on: on.first,
      alsoOn: on.skip(1).toList(),
      step: step,
    );
    await pumpEventQueue();
    if (findSpellById(spellId)!.test?.isAskedOnCast ?? false) {
      for (final target in on) {
        await answer(target, passes: passing.contains(target));
      }
    }
    return id;
  }

  int health(String id) => id.startsWith('g')
      ? gm.map.map.tokenById(id)!.health!
      : sheet(id).combat.currentHealth;
  (int, int) actionsUsed(String id) {
    final combat = sheet(id).combat;
    return (combat.majorActionsUsed, combat.minorActionsUsed);
  }

  int defence(String id) => CharacterStatusService.defence(sheet(id));
  int armor(String id) => CharacterStatusService.armor(sheet(id));
  int speed(String id) =>
      CharacterActionsService.actions(sheet(id))
          .firstWhere((action) => action.id == 'move')
          .distance!;
  List<SpellRestriction> restrictions(String id) => [
    for (final one in ActiveSpellService.spellsInEffect(sheet(id)))
      if (one.modifiers.restriction != SpellRestriction.none)
        one.modifiers.restriction,
  ];
  List<String> spellsOn(String id) => [
    for (final effect in gm.map.map.effects)
      if (effect.targetId == id) effect.spellId,
  ];
  Future<void> hurt(String id, int damage) async {
    ownerOf(id).change(id, (one) => one.combat.takeDamage(damage));
    await pumpEventQueue();
  }

  void expectSameEverywhere() {
    expect(aria.map.map.effects, unorderedEquals(gm.map.map.effects));
    expect(bran.map.map.effects, unorderedEquals(gm.map.map.effects));
  }

  group('healing at the start of a turn', () {
    setUp(meet);

    test('Rejuvenate gives 1d6 Health a turn for Magic rounds', () async {
      await hurt('bran', 30);
      await cast('rejuvenate');
      expect(aria.awaited, isEmpty);

      for (var turn = 1; turn <= 4; turn++) {
        await next(turn == 1 ? 1 : round);
        expect(aria.awaited, ['rejuvenate roll aria'], reason: '$turn');
        expect(bran.awaited, ['rejuvenate roll aria']);
        expect(gm.awaited, isEmpty);

        await aria.turnRoll('rejuvenate', die: 5);
        await pumpEventQueue();
        expect(health('bran'), 10 + turn * 5 > 40 ? 40 : 10 + turn * 5);
        expect(aria.awaited, isEmpty);
        expect(bran.awaited, isEmpty);
      }
      await next(round);
      expect(aria.awaited, isEmpty);
      expect(spellsOn('bran'), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });

    test('Mass Rejuvenation works on each of its targets', () async {
      await hurt('bran', 30);
      await cast('mass_rejuvenation', on: ['bran', 'g1']);
      await next();
      expect(aria.awaited, ['mass_rejuvenation roll aria']);
      await aria.turnRoll('mass_rejuvenation', die: 3);
      await pumpEventQueue();
      expect(health('bran'), 13);
      expect(health('g1'), 40);

      await next();
      expect(aria.awaited, ['mass_rejuvenation roll aria']);
      expect(gm.awaited, ['mass_rejuvenation roll aria']);
      await next(3 * round + 2);
      expect(aria.records('aria'), isEmpty);
    });

    test('without a picked target it stays on the sheet of the mage', () async {
      aria.cast('aria', 'rejuvenate');
      await pumpEventQueue();
      expect(gm.map.map.effects, isEmpty);
    });
  });

  group('damage at the start of a turn', () {
    setUp(meet);

    test(
      "Winter's Grasp: a failed test hurts and slows, a passed one ends it",
      () async {
        final before = speed('bran');
        await cast('winters_grasp');
        expect(speed('bran'), before);

        await next();
        expect(bran.awaited, [
          'winters_grasp test bran',
          'winters_grasp roll aria?',
        ]);
        expect(aria.awaited, bran.awaited);

        await bran.turnTest('winters_grasp', passes: false);
        await pumpEventQueue();
        expect(speed('bran'), before - 2);
        expect(aria.awaited, ['winters_grasp roll aria']);
        await aria.turnRoll('winters_grasp', die: 4);
        await pumpEventQueue();
        expect(health('bran'), 36);
        expect(bran.awaited, isEmpty);

        await next(round);
        await bran.turnTest('winters_grasp', passes: false);
        await pumpEventQueue();
        expect(speed('bran'), before - 4);

        await next(round);
        await bran.turnTest('winters_grasp', passes: true);
        await pumpEventQueue();
        expect(speed('bran'), before);
        expect(health('bran'), 36);
        expect(aria.awaited, isEmpty);
        expect(spellsOn('bran'), isEmpty);
        expect(aria.records('aria'), isEmpty);
        expectSameEverywhere();
      },
    );

    test("Winter's Grasp ends after Magic rounds", () async {
      await cast('winters_grasp');
      await next(1 + 3 * round);
      expect(bran.awaited, hasLength(2));
      await next(round);
      expect(bran.awaited, isEmpty);
      expect(spellsOn('bran'), isEmpty);
    });

    test('Curse of Mortality: 1d6 + Magic a turn and no healing', () async {
      await cast('curse_of_mortality');
      await next();
      expect(bran.awaited, ['curse_of_mortality roll aria']);
      await aria.turnRoll('curse_of_mortality', die: 2);
      await pumpEventQueue();
      expect(health('bran'), 34);

      final heal = HealthGiven(
        id: 'potion',
        target: targetOf(aria.token('bran')),
        amount: 5,
      );
      aria.tests.giveHealth(heal, casterId: 'aria');
      await pumpEventQueue();
      expect(health('bran'), 34);
      expect(aria.refusals, [HealthRefusalReason.forbidden]);

      await next(4 * round);
      expect(aria.awaited, isEmpty);
      expect(spellsOn('bran'), isEmpty);
      aria.tests.giveHealth(
        HealthGiven(id: 'late', target: heal.target, amount: 5),
      );
      await pumpEventQueue();
      expect(health('bran'), 39);
    });

    test(
      'Curse of Mortality resisted still hurts, but healing works',
      () async {
        await cast('curse_of_mortality', passing: {'bran'});
        await next();
        await aria.turnRoll('curse_of_mortality', die: 1);
        await pumpEventQueue();
        expect(health('bran'), 35);

        aria.tests.giveHealth(
          HealthGiven(
            id: 'potion',
            target: targetOf(aria.token('bran')),
            amount: 3,
          ),
        );
        await pumpEventQueue();
        expect(health('bran'), 38);
        expect(aria.refusals, isEmpty);
      },
    );

    test('a cursed NPC is refused too', () async {
      await cast('curse_of_mortality', on: ['g1']);
      gm.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'g1', change: -10),
        by: gameMaster,
      );
      gm.tests.giveHealth(
        HealthGiven(id: 'potion', target: targetOf(gm.token('g1')), amount: 5),
      );
      await pumpEventQueue();
      expect(health('g1'), 30);
      expect(gm.refusals, [HealthRefusalReason.forbidden]);
    });

    test('Elemental Mastery counts when the damage is rolled', () async {
      await cast('winters_grasp');
      await next();
      await bran.turnTest('winters_grasp', passes: false);
      await pumpEventQueue();
      aria.cast('aria', 'elemental_mastery');
      await pumpEventQueue();
      final bonus = ActiveSpellService.spellsInEffect(sheet('aria'))
          .total((m) => m.primalDamage);
      expect(bonus, greaterThan(0));
      await aria.turnRoll('winters_grasp', die: 1);
      await pumpEventQueue();
      expect(health('bran'), 40 - 1 - bonus);
    });

    test('an NPC curses a hero, a hero an NPC', () async {
      await cast('curse_of_mortality', on: ['g2']);
      await cast('curse_of_mortality', by: gm, casterId: 'g1', on: ['bran']);
      await next();
      expect(gm.awaited, ['curse_of_mortality roll g1']);
      await gm.turnRoll('curse_of_mortality', die: 1);
      await pumpEventQueue();
      expect(health('bran'), 35);

      await next(2);
      expect(gm.awaited, ['curse_of_mortality roll aria']);
      await aria.turnRoll('curse_of_mortality', die: 1);
      await pumpEventQueue();
      expect(health('g2'), 35);
      expect(health('g1'), 40);
    });
  });

  group('one test a turn', () {
    setUp(meet);

    for (final (spellId, restriction) in [
      ('horror', SpellRestriction.noActions),
      ('waking_nightmare', null),
    ]) {
      test('$spellId lasts until a test is passed', () async {
        await cast(spellId);
        expect(restrictions('bran'), [?restriction]);
        expect(aria.awaited, isEmpty);

        await next();
        expect(bran.awaited, ['$spellId test bran']);
        expect(aria.awaited, bran.awaited);
        await bran.turnTest(spellId, passes: false);
        await pumpEventQueue();
        expect(bran.awaited, isEmpty);
        expect(spellsOn('bran'), [spellId]);

        await next(round);
        await bran.turnTest(spellId, passes: true);
        await pumpEventQueue();
        expect(spellsOn('bran'), isEmpty);
        expect(restrictions('bran'), isEmpty);
        expectSameEverywhere();
      });

      test('$spellId resisted does nothing', () async {
        await cast(spellId, passing: {'bran'});
        expect(spellsOn('bran'), isEmpty);
      });
    }

    test('Sleep: Defence 10, and any damage wakes', () async {
      await cast('sleep', on: ['bran', 'g1', 'g2']);
      for (final id in ['bran', 'g1', 'g2']) {
        expect(defence(id), 10);
        expect(restrictions(id), [SpellRestriction.noActions]);
        expect(sheet(id).combat.isProne, isFalse);
      }

      await hurt('bran', 1);
      expect(spellsOn('bran'), isEmpty);
      gm.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'g1', change: -1),
        by: gameMaster,
      );
      await pumpEventQueue();
      expect(spellsOn('g1'), isEmpty);
      expect(spellsOn('g2'), ['sleep']);

      await next(3);
      expect(gm.awaited, ['sleep test g2']);
      await gm.turnTest('sleep', passes: true);
      await pumpEventQueue();
      expect(spellsOn('g2'), isEmpty);
      expectSameEverywhere();
    });

    test('Sleep: healing and Mana do not wake', () async {
      await hurt('bran', 5);
      await cast('sleep');
      bran.change('bran', (one) => one.combat.heal(3));
      bran.change('bran', (one) => one.combat.spendMana(3));
      await pumpEventQueue();
      expect(spellsOn('bran'), ['sleep']);
    });

    test('Sleep: a hit on the bonus Health alone wakes', () async {
      gm.change('g1', (one) => one.combat.bonusHealth = 10);
      gm.change('g2', (one) => one.combat.bonusHealth = 10);
      await cast('sleep', on: ['g1', 'g2']);
      expect(spellsOn('g1'), ['sleep']);
      aria.tests.dealDamage(target: targetOf(aria.token('g1')), damage: 4);
      await pumpEventQueue();
      expect(health('g1'), 40);
      expect(spellsOn('g1'), isEmpty);
      expect(spellsOn('g2'), ['sleep']);
    });

    test('Waking Nightmare: one who sleeps has -3 on the cast test', () async {
      await cast('sleep');
      const roll = DiceRoll(type: DiceRollType.attribute, diceCount: 3);
      int onTest(String id, String? spellId) =>
          ActiveSpellService.withTestEffects(
            roll,
            character: sheet(id),
            nameOf: (spell) => spell.id,
            isAgainstSpellpower: true,
            castSpellId: spellId,
          ).totalModifier;
      expect(onTest('bran', 'waking_nightmare'), -3);
      expect(onTest('bran', 'horror'), 0);
      expect(onTest('bran', null), 0);
      expect(onTest('g1', 'waking_nightmare'), 0);
    });

    test(
      'Paralyze: no Speed, no Dexterity in Defence, then a cut of 25%',
      () async {
        final (speedBefore, defenceBefore) = (speed('bran'), defence('bran'));
        await cast('paralyze');
        expect(speed('bran'), 0);
        expect(defence('bran'), defenceBefore - 1);
        expect(restrictions('bran'), [SpellRestriction.noActions]);

        await next();
        await bran.turnTest('paralyze', passes: false);
        await pumpEventQueue();
        expect(speed('bran'), 0);
        await next(round);
        await bran.turnTest('paralyze', passes: true);
        await pumpEventQueue();
        expect(speed('bran'), speedBefore - (speedBefore / 4).ceil());
        expect(defence('bran'), defenceBefore);
        expect(restrictions('bran'), isEmpty);

        await next(round);
        expect(bran.awaited, isEmpty);
        gm.map.perform(const EndEncounter(), by: gameMaster);
        await pumpEventQueue();
        expect(speed('bran'), speedBefore);
        expect(spellsOn('bran'), isEmpty);
      },
    );

    test('one who cannot act shows no part of the turn until free', () async {
      for (final id in ['bran', 'g1']) {
        await cast('horror', on: [id]);
        await next(id == 'bran' ? 1 : 2);
        expect(CharacterStatusService.turnLeft(sheet(id)), (
          major: 0,
          minor: 0,
        ));
        expect(actionsUsed(id), (0, 0));

        await ownerOf(id).turnTest('horror', passes: true);
        await pumpEventQueue();
        final left = CharacterStatusService.turnLeft(sheet(id));
        expect(left.major + left.minor, closeTo(1, .001));
        await next(id == 'bran' ? 3 : 2);
      }
    });

    test('Paralyze resisted at once only slows', () async {
      final before = speed('bran');
      await cast('paralyze', passing: {'bran'});
      expect(speed('bran'), before - (before / 4).ceil());
      await next();
      expect(bran.awaited, isEmpty);
    });

    test(
      'Mass Paralysis: Speed 2, and those who pass lose Dexterity in Speed',
      () async {
        final (bran_, genlock) = (speed('bran'), speed('g1'));
        await cast('mass_paralysis', on: ['bran', 'g1'], passing: {'g1'});
        expect(speed('bran'), 2);
        expect(restrictions('bran'), [SpellRestriction.noActions]);
        expect(speed('g1'), genlock - 1);
        expect(restrictions('g1'), isEmpty);

        await next();
        await bran.turnTest('mass_paralysis', passes: true);
        await pumpEventQueue();
        expect(speed('bran'), bran_ - 1);
        await next();
        expect(gm.awaited, isEmpty);

        await next(3 * round + 2);
        expect((speed('bran'), speed('g1')), (bran_, genlock));
        expect(aria.records('aria'), isEmpty);
      },
    );
  });

  group('breaking free', () {
    setUp(meet);

    test(
      'Misdirection Hex: -2 to attacks, no stunt points, one try a turn',
      () async {
        await cast('misdirection_hex');
        final modifiers = ActiveSpellService.spellsInEffect(sheet('bran'));
        expect(modifiers.total((m) => m.attack), -2);
        expect(modifiers.blocksStuntPoints, isTrue);
        expect(
          bran.escapeOf('bran', 'misdirection_hex'),
          SpellEscapeState.otherTurn,
        );
        expect(aria.escapeOf('bran', 'misdirection_hex'), isNull);

        await next();
        expect(bran.awaited, isEmpty);
        expect(
          bran.escapeOf('bran', 'misdirection_hex'),
          SpellEscapeState.open,
        );
        await bran.breakFree('bran', 'misdirection_hex', passes: false);
        await pumpEventQueue();
        expect(
          bran.escapeOf('bran', 'misdirection_hex'),
          SpellEscapeState.tried,
        );
        expect(sheet('bran').combat.minorActionsUsed, 0);
        expect(sheet('bran').combat.majorActionsUsed, 0);

        await next(round);
        await bran.breakFree('bran', 'misdirection_hex', passes: true);
        await pumpEventQueue();
        expect(spellsOn('bran'), isEmpty);
        expect(aria.records('aria'), isEmpty);
      },
    );

    test('Misdirection Hex ends after Magic rounds', () async {
      await cast('misdirection_hex');
      await next(4 * round);
      expect(spellsOn('bran'), isEmpty);
    });

    test('Death Hex helps those who attack its target', () async {
      await cast('death_hex', on: ['g1']);
      const attack = DiceRoll(type: DiceRollType.attack, diceCount: 3);
      const damage = DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        subject: DamageRollSubject(weaponName: 'Sword'),
      );
      const spell = DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        subject: SpellEffectRollSubject(
          spellId: 'arcane_bolt',
          isHealing: false,
        ),
      );
      int bonus(DiceRoll roll, String on) => ActiveSpellService.effectsAgainst(
        roll,
        bran.resolver.effectsOn(targetOf(bran.token(on))),
        nameOf: (spell) => spell.id,
      ).fold(0, (sum, one) => sum + one.bonus);
      expect(bonus(attack, 'g1'), 3);
      expect(bonus(damage, 'g1'), 3);
      expect(bonus(spell, 'g1'), 0);
      expect(bonus(attack, 'g2'), 0);

      await next(2);
      await gm.breakFree('g1', 'death_hex', passes: false);
      await pumpEventQueue();
      expect(gm.escapeOf('g1', 'death_hex'), SpellEscapeState.tried);
      await next(round);
      await gm.breakFree('g1', 'death_hex', passes: true);
      await pumpEventQueue();
      expect(bonus(attack, 'g1'), 0);
      expect(aria.records('aria'), isEmpty);
    });

    test('Pit with nobody in it holds nobody, the mage included', () async {
      aria.cast('aria', 'pit');
      await pumpEventQueue();
      expect(gm.map.map.effects, isEmpty);
      expect(restrictions('aria'), isEmpty);
    });

    test('Petrify: Defence 7, armour +5, and only a new test', () async {
      final (armorBefore, defenceBefore) = (armor('bran'), defence('bran'));
      await cast('petrify');
      expect(defence('bran'), 7);
      expect(armor('bran'), armorBefore + 5);
      expect(restrictions('bran'), [SpellRestriction.noActions]);

      await next();
      expect(bran.awaited, isEmpty);
      await bran.breakFree('bran', 'petrify', passes: false);
      await pumpEventQueue();
      expect(actionsUsed('bran'), (1, 1));
      expect(bran.escapeOf('bran', 'petrify'), SpellEscapeState.tried);
      await next(round);
      await bran.breakFree('bran', 'petrify', passes: true);
      await pumpEventQueue();
      expect((armor('bran'), defence('bran')), (armorBefore, defenceBefore));
      expect(spellsOn('bran'), isEmpty);
      expect(actionsUsed('bran'), (0, 0));
    });

    test("Stone's Embrace: no moving, a test for each minor action", () async {
      await cast('stones_embrace', on: ['bran', 'g1']);
      expect(restrictions('bran'), [SpellRestriction.noMove]);
      final spells = ActiveSpellService.spellsInEffect(sheet('bran'));
      expect(spells.forbiddingMoves, isNotEmpty);
      expect(spells.forbiddingAttacks, isEmpty);

      await next();
      await bran.breakFree('bran', 'stones_embrace', passes: false);
      await pumpEventQueue();
      expect(sheet('bran').combat.minorActionsUsed, 1);
      await bran.breakFree('bran', 'stones_embrace', passes: true);
      await pumpEventQueue();
      expect(sheet('bran').combat.minorActionsUsed, 2);
      expect(spellsOn('bran'), isEmpty);
      expect(spellsOn('g1'), ['stones_embrace']);
    });

    test('Pit: a minor action to climb out, no test', () async {
      await cast('pit', on: ['bran', 'g1'], passing: {'g1'});
      expect(restrictions('bran'), [SpellRestriction.noMove]);
      expect(sheet('bran').combat.isProne, isFalse);
      expect(spellsOn('g1'), isEmpty);

      bran.roller.leave(bran.effectOn('bran', 'pit').effect);
      await pumpEventQueue();
      expect(sheet('bran').combat.minorActionsUsed, 0);
      await next();
      bran.roller.leave(bran.effectOn('bran', 'pit').effect);
      await pumpEventQueue();
      expect(sheet('bran').combat.minorActionsUsed, 1);
      expect(spellsOn('bran'), isEmpty);
    });
  });

  group('turns', () {
    setUp(meet);

    test(
      'a rewind brings the rolls, the Health and the penalties back',
      () async {
        final before = speed('bran');
        await cast('winters_grasp');
        await next();
        await bran.turnTest('winters_grasp', passes: false);
        await pumpEventQueue();
        await aria.turnRoll('winters_grasp', die: 6);
        await pumpEventQueue();
        expect((health('bran'), speed('bran')), (34, before - 2));

        gm.rewind();
        await pumpEventQueue();
        expect((health('bran'), speed('bran')), (40, before));
        expect(bran.awaited, [
          'winters_grasp test bran',
          'winters_grasp roll aria?',
        ]);
        expect(aria.awaited, bran.awaited);
        expectSameEverywhere();
      },
    );

    test('a rewind puts back a spell the target got rid of', () async {
      await cast('sleep');
      await next();
      await hurt('bran', 5);
      expect(spellsOn('bran'), isEmpty);
      gm.rewind();
      await pumpEventQueue();
      expect(spellsOn('bran'), ['sleep']);
      expect(health('bran'), 40);
      expect(bran.awaited, ['sleep test bran']);
      await pumpEventQueue();
      expect(spellsOn('bran'), ['sleep']);
    });

    test(
      'a turn that ends without the rolls loses them, not the spell',
      () async {
        await cast('winters_grasp');
        await next();
        var asked = 0;
        gm.turns
            .endOf(by: gameMaster)!
            .ask(
              confirm: () async {
                asked++;
                return true;
              },
              onFailed: () {},
            );
        await pumpEventQueue();
        expect(asked, 1);
        expect(gm.map.map.encounter!.currentId, 'g1');
        expect(aria.awaited, isEmpty);
        expect(health('bran'), 40);
        expect(spellsOn('bran'), ['winters_grasp']);
        await next(2);
        expect(aria.awaited, isEmpty);
        await next();
        expect(bran.awaited, hasLength(2));
      },
    );

    test('a turn that ends while the dice roll does not count them', () async {
      await cast('winters_grasp');
      await next();
      bran.whileRolling = next;
      await bran.turnTest('winters_grasp', passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), ['winters_grasp']);
    });

    test(
      'a rewind while the dice of the caster roll takes no Health',
      () async {
        await cast('curse_of_mortality');
        await next();
        aria.whileRolling = () async {
          gm.rewind();
          await pumpEventQueue();
        };
        await aria.turnRoll('curse_of_mortality', die: 6);
        await pumpEventQueue();
        expect(health('bran'), 40);
        expect(aria.awaited, ['curse_of_mortality roll aria']);
      },
    );

    test('a turn stepped back to asks for nothing twice', () async {
      await cast('winters_grasp');
      await next();
      await bran.turnTest('winters_grasp', passes: false);
      await pumpEventQueue();
      await aria.turnRoll('winters_grasp', die: 1);
      await pumpEventQueue();
      await next();
      gm.map.perform(StepTurnBack(gm.map.map.encounter!.turn), by: gameMaster);
      await pumpEventQueue();
      expect(gm.map.map.encounter!.currentId, 'bran');
      expect(bran.awaited, isEmpty);
    });

    test('a reroll of the damage takes the place of the first', () async {
      await cast('curse_of_mortality');
      await next();
      await aria.turnRoll('curse_of_mortality', die: 6);
      await pumpEventQueue();
      expect(health('bran'), 30);
      final first = aria.lastResult!;
      aria.resolver.rerollHit(
        first,
        DiceRollService().createResult(
          roll: first.roll.asReroll(),
          diceResults: [1],
        ),
      );
      await pumpEventQueue();
      expect(health('bran'), 35);
    });

    test('a target who was away finds the damage and the spell', () async {
      await cast('curse_of_mortality');
      await next();
      bran.bus.isAway = true;
      await aria.turnRoll('curse_of_mortality', die: 1);
      await pumpEventQueue();
      expect(health('bran'), 40);
      bran.bus.comeBack();
      await pumpEventQueue(times: 50);
      expect(health('bran'), 35);
      expect(bran.awaited, isEmpty);
    });

    test('a mage who is away does not hold the target up', () async {
      await cast('winters_grasp');
      aria.bus.isAway = true;
      await next();
      await bran.turnTest('winters_grasp', passes: false);
      await pumpEventQueue();
      expect(bran.awaited, ['winters_grasp roll aria']);
      await next();
      expect(gm.map.map.encounter!.currentId, 'g1');
      expect(health('bran'), 40);
      expect(spellsOn('bran'), ['winters_grasp']);
    });

    test('the same test and the same roll count once', () async {
      final before = speed('bran');
      final castId = await cast('winters_grasp');
      await next();
      final turn = gm.map.map.turnsOf('bran');
      for (var time = 0; time < 2; time++) {
        bran.map.perform(
          ResistSpellEffect(
            castId: castId,
            targetId: 'bran',
            turn: turn,
            hasPassed: false,
          ),
          by: const BattleMapActor.hero('bran'),
        );
        await pumpEventQueue();
      }
      expect(speed('bran'), before - 2);

      final step = aria.roller.steps.whereType<SpellTurnRoll>().single;
      aria.die = 3;
      await aria.roller.rollEffect(step, AppLocalizationsEn());
      await aria.roller.rollEffect(step, AppLocalizationsEn());
      await pumpEventQueue();
      expect(health('bran'), 37);
    });

    test('a reroll of the healing takes the place of the first', () async {
      await hurt('bran', 30);
      await cast('rejuvenate');
      await next();
      await aria.turnRoll('rejuvenate', die: 6);
      await pumpEventQueue();
      expect(health('bran'), 16);
      final first = aria.lastResult!;
      aria.resolver.rerollHit(
        first,
        DiceRollService().createResult(
          roll: first.roll.asReroll(),
          diceResults: [2],
        ),
      );
      await pumpEventQueue();
      expect(health('bran'), 12);
    });

    test('the effects go in the order they were put', () async {
      await cast('horror');
      await cast('curse_of_mortality');
      await cast('waking_nightmare');
      await next();
      expect(bran.awaited, [
        'horror test bran',
        'curse_of_mortality roll aria',
        'waking_nightmare test bran',
      ]);
    });

    test('a spell put in the turn of its target waits for the next', () async {
      await next();
      await cast('horror');
      expect(bran.awaited, isEmpty);
      await next(round);
      expect(bran.awaited, ['horror test bran']);
    });

    test('a rewind while the dice of a try roll leaves the action', () async {
      await cast('stones_embrace');
      await next();
      bran.whileRolling = () async {
        gm.rewind();
        await pumpEventQueue();
      };
      await bran.breakFree('bran', 'stones_embrace', passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), ['stones_embrace']);
      expect(sheet('bran').combat.minorActionsUsed, 0);
    });

    for (final (who, casterId) in [('the same', 'aria'), ('another', 'g1')]) {
      test(
        "Winter's Grasp of $who mage on one who has it changes nothing",
        () async {
          final before = speed('bran');
          await cast('winters_grasp');
          await next();
          await bran.turnTest('winters_grasp', passes: false);
          await pumpEventQueue();
          final effect = gm.map.map.effects.single;
          await next(casterId == 'aria' ? 3 : 1);

          await cast(
            'winters_grasp',
            by: ownerOf(casterId),
            casterId: casterId,
          );
          expect(gm.map.map.effects, [effect]);
          expect(speed('bran'), before - 2);
          expect(sheet('aria').combat.spells, hasLength(1));
          if (casterId == 'g1') expect(gm.records('g1'), isEmpty);

          await next(casterId == 'aria' ? 1 : 3);
          expect(bran.awaited, [
            'winters_grasp test bran',
            'winters_grasp roll aria?',
          ]);
          await next(2 * round);
          expect(bran.awaited, hasLength(2));
          await next(round);
          expect(spellsOn('bran'), isEmpty);
          expectSameEverywhere();
        },
      );
    }

    test('a mage without a token has nothing to roll', () async {
      await cast('curse_of_mortality');
      gm.map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
      await pumpEventQueue();
      await next(gm.map.map.encounter!.currentId == 'bran' ? 0 : 1);
      expect(bran.awaited, isEmpty);
    });

    // The immediate damage is not that of the effect.
    test("a repeated Winter's Grasp hurts at once all the same", () async {
      await cast('winters_grasp');
      final effect = gm.map.map.effects.single;
      final again = await cast('winters_grasp');
      final before = health('bran');
      aria.resolver.hitTarget(
        DiceRollService().createResult(
          roll: DiceRoll(
            type: DiceRollType.damage,
            diceCount: 1,
            subject: const SpellEffectRollSubject(
              spellId: 'winters_grasp',
              isHealing: false,
            ),
            target: targetOf(aria.token('bran')),
          ),
          diceResults: [4],
        ),
        isPenetrating: true,
        attackId: again,
      );
      await pumpEventQueue();
      expect(health('bran'), before - 4);
      expect(gm.map.map.effects, [effect]);
    });

    test('one curse of two mages hurts once', () async {
      await cast('curse_of_mortality');
      await cast('curse_of_mortality', by: gm, casterId: 'g1');
      await next();
      expect(bran.awaited, hasLength(1));
    });
  });

  group('without a fight', () {
    setUp(() => meet(fights: false));

    test('nothing goes by turns, but a test may be made', () async {
      await cast('horror');
      expect(bran.awaited, isEmpty);
      expect(bran.escapeOf('bran', 'horror'), SpellEscapeState.open);
      await bran.breakFree('bran', 'horror', passes: false);
      await pumpEventQueue();
      expect(bran.escapeOf('bran', 'horror'), SpellEscapeState.open);
      await bran.breakFree('bran', 'horror', passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), isEmpty);
    });
  });

  // A failed test that its target may roll again: nothing comes of it until they have
  // done so or given it up.
  group('a reroll of a test', () {
    setUp(() async {
      await meet();
      bran.learnToReroll();
    });

    const waiting = ['winters_grasp test bran', 'winters_grasp roll aria?'];

    // Bran fails the test of the start of his turn.
    Future<void> failAtStart() async {
      await cast('winters_grasp');
      await next();
      await bran.turnTest('winters_grasp', passes: false);
      await pumpEventQueue();
    }

    test('of the start of a turn holds the damage and the penalty', () async {
      final before = speed('bran');
      await failAtStart();
      expect(speed('bran'), before);
      for (final device in [aria, bran]) {
        expect(device.awaited, waiting);
      }
      final step = aria.roller.steps.whereType<SpellTurnTest>().single;
      expect(step.isRerollAwaited, isTrue);

      await bran.rerollTest(passes: false);
      await pumpEventQueue();
      expect(speed('bran'), before - 2);
      expect(aria.awaited, ['winters_grasp roll aria']);
      expectSameEverywhere();
    });

    test('that is passed ends the spell', () async {
      await failAtStart();
      await bran.rerollTest(passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), isEmpty);
      expect(aria.awaited, isEmpty);
    });

    test('is over once it is put away or another roll is made', () async {
      final before = speed('bran');
      await failAtStart();
      bran.followUps.dismissReroll();
      await pumpEventQueue();
      expect(speed('bran'), before - 2);
      expect(aria.awaited, ['winters_grasp roll aria']);

      await next(round);
      await bran.turnTest('winters_grasp', passes: false);
      await pumpEventQueue();
      expect(aria.awaited, waiting);
      bran.followUps.handle(
        RollOwner(
          read: () => sheet('bran'),
          write: (_) {},
          roll: (_) async => null,
        ),
        DiceRollService().createResult(
          roll: DiceRoll(type: DiceRollType.damage, diceCount: 1),
          diceResults: [3],
        ),
      );
      await pumpEventQueue();
      expect(speed('bran'), before - 4);
      expect(aria.awaited, ['winters_grasp roll aria']);
    });

    test('is known to one who comes later, and lost with the turn', () async {
      final before = speed('bran');
      await failAtStart();
      final late = SpellDevice(hero: spellHero('Cara'));
      addTearDown(late.dispose);
      await late.sit(maps, events, 'cara');
      await pumpEventQueue();
      expect(late.map.map.effects, gm.map.map.effects);

      // The one who ends the turn is told that something is still awaited.
      var isWarned = false;
      gm.turns
          .endOf(by: gameMaster)!
          .ask(
            confirm: () async {
              isWarned = true;
              return false;
            },
            onFailed: () {},
          );
      await pumpEventQueue();
      expect(isWarned, isTrue);
      await next();
      await bran.rerollTest(passes: false);
      await pumpEventQueue();
      expect(speed('bran'), before);
      expect(aria.awaited, isEmpty);
    });

    test('goes back with the turn', () async {
      await failAtStart();
      gm.rewind();
      await pumpEventQueue();
      final step = bran.roller.steps.whereType<SpellTurnTest>().single;
      expect(step.isRerollAwaited, isFalse);
      expect(aria.awaited, waiting);
      expectSameEverywhere();
    });

    test('against Petrify keeps the actions until it has failed', () async {
      await cast('petrify');
      await next();
      await bran.breakFree('bran', 'petrify', passes: false);
      await pumpEventQueue();
      expect(actionsUsed('bran'), (0, 0));
      expect(bran.escapeOf('bran', 'petrify'), SpellEscapeState.mayReroll);
      await bran.rerollTest(passes: false);
      await pumpEventQueue();
      expect(actionsUsed('bran'), (1, 1));
      expect(bran.escapeOf('bran', 'petrify'), SpellEscapeState.tried);

      await next(round);
      await bran.breakFree('bran', 'petrify', passes: false);
      await bran.rerollTest(passes: true);
      await pumpEventQueue();
      expect(actionsUsed('bran'), (0, 0));
      expect(spellsOn('bran'), isEmpty);
    });

    // Aria casts it, and Bran fails its test for now.
    Future<void> castAndFail(String spellId, {String? alsoOn}) async {
      aria.cast(
        'aria',
        spellId,
        on: 'bran',
        alsoOn: [?alsoOn],
        main: alsoOn == null ? null : 'bran',
      );
      await pumpEventQueue();
      await bran.answerWithReroll(passes: false);
      await pumpEventQueue();
    }

    test('of a cast holds the effect and the button of the mage', () async {
      for (final passes in [true, false]) {
        await castAndFail('horror');
        expect(spellsOn('bran'), isEmpty);
        expect(aria.resolver.awaitedTargetsOf('horror'), ['bran']);
        expect(
          aria.resolver.castTestOf('horror')!.stage,
          TargetTestStage.awaited,
        );

        await bran.rerollTest(passes: passes);
        await pumpEventQueue();
        expect(spellsOn('bran'), passes ? isEmpty : ['horror']);
        expect(aria.resolver.awaitedTargetsOf('horror'), isEmpty);
        expect(
          aria.resolver.castTestOf('horror')!.stage,
          passes ? TargetTestStage.passed : TargetTestStage.failed,
        );
        aria.resolver.closeSpellTests('horror');
        await pumpEventQueue();
      }
    });

    test('of the main target of Affliction Hex decides for all', () async {
      await castAndFail('affliction_hex', alsoOn: 'g1');
      await answer('g1', passes: false);
      expect(gm.map.map.effects, isEmpty);
      await bran.rerollTest(passes: true);
      await pumpEventQueue();
      expect(gm.map.map.effects.single.targetId, 'bran');
      expect(gm.map.map.effects.single.isResisted, isTrue);
      gm.map.perform(
        RemoveSpellEffects(gm.map.map.effects.single.castId),
        by: gameMaster,
      );
      aria.resolver.closeSpellTests('affliction_hex');
      await pumpEventQueue();

      await castAndFail('affliction_hex', alsoOn: 'g1');
      await answer('g1', passes: false);
      bran.followUps.dismissReroll();
      await pumpEventQueue();
      expect(spellsOn('bran'), ['affliction_hex']);
      expect(spellsOn('g1'), ['affliction_hex']);
    });

    test('of a cast reaches a mage who was away', () async {
      aria.cast('aria', 'paralyze', on: 'bran');
      await pumpEventQueue();
      await bran.answerWithReroll(passes: false);
      await pumpEventQueue();
      aria.bus.isAway = true;
      await bran.rerollTest(passes: false);
      await pumpEventQueue();
      expect(spellsOn('bran'), isEmpty);
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(spellsOn('bran'), ['paralyze']);
    });
  });
}
