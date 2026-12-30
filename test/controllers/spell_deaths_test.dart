//test/controllers/spell_deaths_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';

import '../helpers/spell_devices.dart';
import '../repositories/fake_battle_map_table.dart';

// The spells that answer to deaths and to losses of Health, between the devices of Aria,
// of Bran and of the game master with the Genlocks. The turns go: Aria, Bran, the
// Genlocks. They stand in a row, 2 metres apart. Everybody has 40 Health, 60 Mana,
// Magic 4, all other attributes 1 and spellpower 14.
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

  // The column of each, in row 8.
  Future<void> meet({
    Map<String, int> at = const {'aria': 5, 'bran': 6, 'g1': 7, 'g2': 8},
    bool fights = true,
  }) async {
    for (final (index, MapEntry(key: id, value: column))
        in at.entries.indexed) {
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
            hasMana: true,
          ),
          by: gameMaster,
        )
        ..perform(
          MoveBattleMapToken(tokenId: id, to: HexCell(column, 8)),
          by: gameMaster,
        );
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

  Future<void> next([int turns = 1]) async {
    for (var turn = 0; turn < turns; turn++) {
      gm.next();
      await pumpEventQueue();
    }
  }

  Future<void> cast(
    String casterId,
    String spellId, {
    String? on,
    bool? passes,
  }) async {
    ownerOf(casterId).cast(casterId, spellId, on: on);
    await pumpEventQueue();
    if (passes != null) {
      ownerOf(on!).answer(on, passes: passes);
      await pumpEventQueue();
    }
  }

  // The game master sets the Health of an NPC by hand.
  Future<void> setHealth(String id, int health) async {
    gm.map.perform(
      SetBattleMapTokenHealth(tokenId: id, health: health, maxHealth: 40),
      by: gameMaster,
    );
    await pumpEventQueue();
  }

  Future<void> hurtHero(String id, int health) async {
    ownerOf(id).change(id, (hero) => hero.combat.currentHealth = health);
    await pumpEventQueue();
  }

  int? npcHealth(String id) => gm.token(id).health;
  int heroHealth(String id) => ownerOf(id).sheet(id).combat.currentHealth;
  List<String> spellsOn(String id) => [
    for (final effect in gm.map.map.effectsOn(id)) effect.ruleId,
  ];
  void expectSameMaps() {
    for (final device in [aria, bran]) {
      expect(device.map.map, gm.map.map);
      expect(device.map.map.checksum, gm.map.map.checksum);
    }
  }

  group('a death', () {
    test('with no spell that answers to it asks nobody', () async {
      await meet();
      await setHealth('g1', 0);

      expect(gm.askedDeath, null);
      expect(gm.map.map.deaths, isEmpty);
    });

    test(
      'is asked about on the device of the game master, and does nothing until '
      'it is confirmed',
      () async {
        await meet();
        await cast('aria', 'death_magic');
        await hurtHero('aria', 20);
        await setHealth('g1', 0);

        expect(gm.askedDeath, 'g1 death_magic');
        expect(heroHealth('aria'), 20);
        expectSameMaps();

        await gm.confirmDeath();
        expect(gm.askedDeath, null);
        expect(heroHealth('aria'), 21);
        expectSameMaps();
      },
    );

    test('that is declined gives nothing', () async {
      await meet();
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      await setHealth('g1', 0);
      await gm.confirmDeath(isDeclined: true);

      expect(heroHealth('aria'), 20);
      expect(gm.askedDeath, null);
    });

    test('works once in a turn, though the Health changes again', () async {
      await meet();
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      await setHealth('g1', 0);
      await gm.confirmDeath();
      await setHealth('g1', 5);
      await setHealth('g1', 0);

      expect(gm.askedDeath, null);
      expect(heroHealth('aria'), 21);
    });

    test('is asked about again in a later turn', () async {
      await meet();
      await cast('aria', 'death_magic');
      await setHealth('g1', 0);
      await gm.confirmDeath();
      await next();
      await setHealth('g1', 5);
      await setHealth('g1', 0);

      expect(gm.askedDeath, 'g1 death_magic');
    });

    test('waits on for the game master when the turn is over', () async {
      await meet();
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      await setHealth('g1', 0);
      await next();
      await gm.confirmDeath();

      expect(heroHealth('aria'), 21);
    });

    test('is asked about no more once a reroll lets the target live', () async {
      await meet();
      await cast('aria', 'walking_bomb', on: 'g1');
      await setHealth('g1', 5);
      final hit = await aria.hitWithSpell(
        'aria',
        'walking_bomb',
        on: 'g1',
        damage: 6,
      );
      expect(gm.askedDeath, 'g1 walking_bomb');

      // Another resolver of the same device does not know of the first roll.
      await aria.rerollDamage(aria.lastResolver, hit, damage: 3);
      expect(npcHealth('g1'), 2);
      expect(gm.askedDeath, null);
      expectSameMaps();
    });

    test('that is confirmed stays so after a reroll', () async {
      await meet();
      await cast('aria', 'walking_bomb', on: 'g1');
      await setHealth('g1', 5);
      final hit = await aria.hitWithSpell(
        'aria',
        'walking_bomb',
        on: 'g1',
        damage: 6,
      );
      await gm.confirmDeath();
      await aria.rerollDamage(aria.lastResolver, hit, damage: 3);

      expect(npcHealth('g1'), 2);
      expect(aria.awaited, ['walking_bomb blast aria']);
    });

    test(
      'and all it has set off is forgotten with the end of the fight',
      () async {
        await meet();
        await cast('aria', 'walking_bomb', on: 'g1');
        await setHealth('g1', 1);
        await aria.hitWithSpell('aria', 'walking_bomb', on: 'g1', damage: 6);
        await gm.confirmDeath();
        gm.map.perform(const EndEncounter(), by: gameMaster);
        await pumpEventQueue();

        expect(gm.map.map.deaths, isEmpty);
        expect(aria.awaited, isEmpty);
      },
    );
  });

  group('Walking Bomb', () {
    test(
      'deals 1d6+1 each turn after a failed test, through the armour',
      () async {
        await meet();
        await cast('aria', 'walking_bomb', on: 'g1');
        await next(2);
        const waiting = ['walking_bomb test g1', 'walking_bomb roll aria?'];
        expect(gm.awaited, waiting);
        expect(aria.awaited, waiting);

        await gm.turnTest('walking_bomb', passes: false);
        await pumpEventQueue();
        await aria.turnRoll('walking_bomb', die: 3);
        await pumpEventQueue();
        expect(npcHealth('g1'), 36);

        await next(4);
        await gm.turnTest('walking_bomb', passes: true);
        await pumpEventQueue();
        expect(spellsOn('g1'), isEmpty);
      },
    );

    test(
      'blows up when its own damage kills, and hurts all near, allies and the '
      'mage too',
      () async {
        await meet();
        await cast('aria', 'walking_bomb', on: 'g1');
        await setHealth('g1', 3);
        await next(2);
        await gm.turnTest('walking_bomb', passes: false);
        await pumpEventQueue();
        await aria.turnRoll('walking_bomb', die: 3);
        await pumpEventQueue();
        expect(gm.askedDeath, 'g1 walking_bomb');

        await gm.confirmDeath();
        expect(aria.awaited, ['walking_bomb blast aria']);
        expect(bran.awaited, isEmpty);

        await aria.blast(die: 4);
        expect(heroHealth('aria'), 32);
        expect(heroHealth('bran'), 32);
        expect(npcHealth('g2'), 32);
        expect(gm.map.map.deaths.single.isOver, true);
        expect(spellsOn('g1'), isEmpty);
        expectSameMaps();
      },
    );

    test('does not reach those farther than 4 metres', () async {
      await meet(at: {'aria': 5, 'bran': 9, 'g1': 11, 'g2': 14});
      await cast('aria', 'walking_bomb', on: 'g1');
      await setHealth('g1', 1);
      await aria.hitWithSpell('aria', 'walking_bomb', on: 'g1', damage: 6);
      await gm.confirmDeath();
      await aria.blast(die: 4);

      expect(heroHealth('aria'), 40);
      expect(heroHealth('bran'), 32);
      expect(npcHealth('g2'), 40);
    });

    test('is silent when something else kills', () async {
      await meet();
      await cast('aria', 'walking_bomb', on: 'g1');
      await setHealth('g1', 1);
      await aria.hitWithSpell('aria', 'arcane_bolt', on: 'g1', damage: 6);

      expect(npcHealth('g1'), 0);
      expect(gm.askedDeath, null);
    });

    test('rolls its blast again for all it has hit', () async {
      await meet();
      await cast('aria', 'walking_bomb', on: 'g1');
      await setHealth('g1', 1);
      await aria.hitWithSpell('aria', 'walking_bomb', on: 'g1', damage: 6);
      await gm.confirmDeath();
      await aria.blast(die: 4);
      final first = aria.lastResult!;
      aria.resolver.rerollHit(first, aria.sameRoll(first, die: 2));
      await pumpEventQueue();

      expect(heroHealth('bran'), 36);
      expect(npcHealth('g2'), 36);
    });

    test('of an NPC works on a hero who falls to 0 Health', () async {
      await meet();
      await cast('g1', 'walking_bomb', on: 'bran');
      await hurtHero('bran', 3);
      await gm.hitWithSpell('g1', 'walking_bomb', on: 'bran', damage: 6);
      expect(heroHealth('bran'), 0);
      expect(gm.askedDeath, 'bran dying walking_bomb');
      expectSameMaps();

      await gm.confirmDeath();
      await gm.blast(die: 2);
      expect(heroHealth('aria'), 36);
      expect(npcHealth('g1'), 36);
    });

    test('forgets the hero whom a reroll has let live', () async {
      await meet();
      await cast('g1', 'walking_bomb', on: 'bran');
      await hurtHero('bran', 3);
      final hit = await gm.hitWithSpell(
        'g1',
        'walking_bomb',
        on: 'bran',
        damage: 6,
      );
      await gm.rerollDamage(gm.lastResolver, hit, damage: 2);

      expect(heroHealth('bran'), 1);
      expect(gm.askedDeath, null);
    });

    test('may be left without its blast', () async {
      await meet();
      await cast('aria', 'walking_bomb', on: 'g1');
      await setHealth('g1', 1);
      await aria.hitWithSpell('aria', 'walking_bomb', on: 'g1', damage: 6);
      await gm.confirmDeath();
      gm.roller.drop(gm.roller.steps.single);
      await pumpEventQueue();

      expect(aria.awaited, isEmpty);
      expect(heroHealth('bran'), 40);
    });
  });

  group('Virulent Walking Bomb', () {
    test('answers to any death under it, and takes hold of those who fail the test '
        'of the blast', () async {
      await meet();
      await cast('aria', 'virulent_walking_bomb', on: 'g1');
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 virulent_walking_bomb');

      await gm.confirmDeath();
      await aria.blast(die: 1);
      expect(aria.awaited, [
        'virulent_walking_bomb test aria',
        'virulent_walking_bomb test bran',
        'virulent_walking_bomb test g2',
      ]);
      expect(bran.awaited, ['virulent_walking_bomb test bran']);
      expect(spellsOn('bran'), ['virulent_walking_bomb.spread']);
      expect(
        gm.map.map.effectsOn('bran').single.spellpower,
        gm.map.map.effectsOn('g2').single.spellpower,
      );
      expect(gm.map.map.effectsOn('bran').single.spellpower, 12);

      await aria.holdTest('aria', passes: true);
      await bran.holdTest('bran', passes: false);
      await gm.holdTest('g2', passes: true);
      expect(spellsOn('aria'), isEmpty);
      expect(spellsOn('g2'), isEmpty);
      expect(spellsOn('bran'), ['virulent_walking_bomb.spread']);
      expectSameMaps();

      // Each turn until the test is passed, 1d6 + Magic.
      await next();
      expect(bran.awaited, [
        'virulent_walking_bomb test bran',
        'virulent_walking_bomb roll aria?',
      ]);
      final before = heroHealth('bran');
      await bran.turnTest('virulent_walking_bomb', passes: false);
      await pumpEventQueue();
      await aria.turnRoll('virulent_walking_bomb', die: 3);
      await pumpEventQueue();
      expect(heroHealth('bran'), before - 7);
    });

    test('goes no further from those it was passed on to', () async {
      await meet();
      await cast('aria', 'virulent_walking_bomb', on: 'g1');
      await setHealth('g1', 0);
      await gm.confirmDeath();
      await aria.blast(die: 1);
      await gm.holdTest('g2', passes: false);
      await setHealth('g2', 0);

      expect(gm.askedDeath, null);
    });

    test('lets go of those who have not made the test in the turn', () async {
      await meet();
      await cast('aria', 'virulent_walking_bomb', on: 'g1');
      await setHealth('g1', 0);
      await gm.confirmDeath();
      await aria.blast(die: 1);
      await next();

      expect(spellsOn('bran'), isEmpty);
      expect(bran.awaited, isEmpty);
    });

    test('waits for the end of a test that may be made again', () async {
      await meet();
      bran.learnToReroll();
      await cast('aria', 'virulent_walking_bomb', on: 'g1');
      await setHealth('g1', 0);
      await gm.confirmDeath();
      await aria.blast(die: 1);
      await bran.holdTest('bran', passes: false);
      expect(
        bran.roller.steps.whereType<SpellHoldTest>().single.isRerollAwaited,
        true,
      );

      await bran.rerollTest(passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), isEmpty);
    });

    test('one blast brings another, each with its own request', () async {
      await meet();
      await cast('aria', 'walking_bomb', on: 'g1');
      await cast('bran', 'virulent_walking_bomb', on: 'g2');
      await setHealth('g1', 1);
      await setHealth('g2', 5);
      await aria.hitWithSpell('aria', 'walking_bomb', on: 'g1', damage: 6);
      expect(gm.askedDeath, 'g1 walking_bomb');

      await gm.confirmDeath();
      await aria.blast(die: 4);
      expect(npcHealth('g2'), 0);
      expect(gm.askedDeath, 'g2 virulent_walking_bomb');
      expect(heroHealth('bran'), 32);

      await gm.confirmDeath();
      expect(bran.awaited, ['virulent_walking_bomb blast bran']);
      await bran.blast(die: 2);
      // Within 4 metres of the second one, and Aria is not.
      expect(heroHealth('bran'), 28);
      expect(heroHealth('aria'), 32);
      expect(gm.askedDeath, null);
      expectSameMaps();
    });
  });

  group('Stinging Swarm', () {
    test('stings each turn, and hinders those who fail its test', () async {
      await meet();
      await cast('aria', 'stinging_swarm', on: 'g1');
      expect(npcHealth('g1'), 40);
      await next(2);
      const waiting = ['stinging_swarm test g1', 'stinging_swarm roll aria'];
      expect(gm.awaited, waiting);
      expect(aria.awaited, waiting);

      await aria.turnRoll('stinging_swarm', die: 2);
      await pumpEventQueue();
      expect(npcHealth('g1'), 32);
      await gm.turnTest('stinging_swarm', passes: false);
      await pumpEventQueue();
      expect(gm.effectOn('g1', 'stinging_swarm').modifiers.attack, -2);
      expect(gm.effectOn('g1', 'stinging_swarm').modifiers.spellcasting, -2);

      // The next test takes the hindrance away, and the swarm stays.
      await next(4);
      await gm.turnTest('stinging_swarm', passes: true);
      await pumpEventQueue();
      expect(gm.effectOn('g1', 'stinging_swarm').modifiers.attack, 0);
      expect(aria.awaited, ['stinging_swarm roll aria']);
    });

    test('goes on to another enemy near with the rounds it has left', () async {
      await meet();
      await cast('aria', 'stinging_swarm', on: 'g1');
      expect(gm.effectOn('g1', 'stinging_swarm').roundsLeft, 2);
      await next(4);
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 stinging_swarm');
      await gm.confirmDeath();
      expect(aria.awaited, ['stinging_swarm move aria']);
      expect(aria.records('aria').single.spellId, 'stinging_swarm');
      final step = aria.roller.steps.single as SpellMoveStep;
      expect([for (final target in step.targets) target.id], ['g2']);

      await aria.moveOn('g2');
      expect(gm.effectOn('g2', 'stinging_swarm').roundsLeft, 1);
      expectSameMaps();

      await next(2);
      expect(aria.awaited, [
        'stinging_swarm test g2',
        'stinging_swarm roll aria',
      ]);
      await next();
      expect(spellsOn('g2'), isEmpty);
    });

    test('has nowhere to go with no other enemy within 20 metres', () async {
      await meet(at: {'aria': 5, 'bran': 6, 'g1': 7, 'g2': 18});
      await cast('aria', 'stinging_swarm', on: 'g1');
      await setHealth('g1', 0);

      expect(gm.askedDeath, null);
    });
  });

  group('Death Magic and Death Syphon', () {
    Future<void> give(String attribute, int value) async {
      final npc = gm.npcs.npcs.single;
      gm.npcs.update(
        npc.copyWith(
          character: npc.character.copyWith(
            attributes: [
              for (final one in npc.character.attributes)
                one.name == attribute
                    ? CharacterAttribute(name: attribute, baseValue: value)
                    : one,
            ],
          ),
        ),
      );
    }

    test('give the finished number and tell nothing else of the NPC', () async {
      await meet();
      await give('CONSTITUTION', 5);
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      gm.bus.sent.clear();
      await setHealth('g1', 0);
      await gm.confirmDeath();

      expect(heroHealth('aria'), 25);
      final given = gm.bus.sent.whereType<HealthGiven>().single;
      expect(given.amount, 5);
      expect(given.targetAttribute, null);
    });

    test('give at least 1', () async {
      await meet();
      await give('CONSTITUTION', -2);
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      await setHealth('g1', 0);
      await gm.confirmDeath();

      expect(heroHealth('aria'), 21);
    });

    test('give Mana for the Magic', () async {
      await meet();
      await cast('aria', 'death_syphon');
      aria.change('aria', (hero) => hero.combat.spendMana(10));
      await setHealth('g1', 0);
      await gm.confirmDeath();

      expect(aria.mana('aria'), 54);
    });

    test('work for every mage near, an NPC too, and not from afar', () async {
      await meet(at: {'aria': 5, 'bran': 12, 'g1': 8, 'g2': 9});
      await cast('aria', 'death_magic');
      await cast('bran', 'death_magic');
      await cast('g2', 'death_magic');
      await hurtHero('aria', 20);
      await hurtHero('bran', 20);
      await setHealth('g2', 20);
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 death_magic death_magic');
      await gm.confirmDeath();

      expect(heroHealth('aria'), 21);
      expect(heroHealth('bran'), 20);
      expect(npcHealth('g2'), 21);
    });

    test('a mage under Curse of Mortality gets nothing', () async {
      await meet();
      await cast('aria', 'death_magic');
      await cast('g2', 'curse_of_mortality', on: 'aria', passes: false);
      await hurtHero('aria', 20);
      await setHealth('g1', 0);
      await gm.confirmDeath();

      expect(heroHealth('aria'), 20);
    });

    test(
      'a death marked by the game master gives from the sheet of the hero',
      () async {
        await meet();
        expect(gm.map.map.canMarkDead('bran'), false);
        await cast('g1', 'death_magic');
        await setHealth('g1', 20);
        expect(gm.map.map.canMarkDead('bran'), true);
        bran.map.perform(
          const MarkHeroDead('bran'),
          by: const BattleMapActor.hero('bran'),
        );
        await pumpEventQueue();
        expect(gm.askedDeath, null);

        gm.map.perform(const MarkHeroDead('bran'), by: gameMaster);
        await pumpEventQueue();
        expect(gm.askedDeath, 'bran death_magic');
        await gm.confirmDeath();
        expect(npcHealth('g1'), 21);
      },
    );

    test('a hero at 0 Health is not dead yet', () async {
      await meet();
      await cast('g1', 'death_magic');
      await hurtHero('bran', 1);
      await gm.hitWithSpell('g1', 'arcane_bolt', on: 'bran', damage: 9);

      expect(heroHealth('bran'), 0);
      expect(gm.askedDeath, null);
    });

    test('reach a mage whose device was away', () async {
      await meet();
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      aria.bus.isAway = true;
      await setHealth('g1', 0);
      await gm.confirmDeath();
      expect(heroHealth('aria'), 20);

      aria.bus.comeBack();
      await pumpEventQueue();
      expect(heroHealth('aria'), 21);
    });

    test('are paid once, though another device has the same sheets', () async {
      await meet();
      final other = SpellDeathsController(
        battleMap: gm.map,
        npcs: gm.npcs,
        heroes: gm.heroes,
        tests: gm.tests,
      );
      addTearDown(other.dispose);
      await cast('aria', 'death_magic');
      await hurtHero('aria', 20);
      await setHealth('g1', 0);
      await gm.confirmDeath();

      expect(heroHealth('aria'), 21);
    });
  });

  group('a hero marked dead', () {
    bool mayMark() {
      expectSameMaps();
      return gm.map.map.canMarkDead('bran');
    }

    Future<void> mark({bool isDeclined = false}) async {
      expect(mayMark(), isTrue);
      gm.map.perform(const MarkHeroDead('bran'), by: gameMaster);
      await pumpEventQueue();
      expect(gm.askedDeath, 'bran death_magic');
      await gm.confirmDeath(isDeclined: isDeclined);
      expect(gm.askedDeath, null);
    }

    // Genlock 1 gains from the deaths near it.
    Future<void> prepare({bool fights = true}) async {
      await meet(fights: fights);
      await cast('g1', 'death_magic');
      await setHealth('g1', 20);
    }

    for (final isDeclined in [false, true]) {
      final paid = isDeclined ? 20 : 21;

      for (final health in [0, 7]) {
        test('with $health Health is remembered until it rises, '
            '${isDeclined ? 'declined' : 'confirmed'}', () async {
          await prepare();
          await hurtHero('bran', health);
          await mark(isDeclined: isDeclined);
          expect(npcHealth('g1'), paid);
          await next(5);
          expect(spellsOn('g1'), ['death_magic']);
          expect(mayMark(), isFalse);
          expect(gm.askedDeath, null);
          expect(gm.awaited, isEmpty);
          expect(bran.awaited, isEmpty);

          // Another wound and a change of something else tell of nothing.
          await hurtHero('bran', 0);
          bran.change('bran', (hero) => hero.combat.spendMana(1));
          await pumpEventQueue();
          expect(mayMark(), isFalse);

          await hurtHero('bran', 5);
          await mark();
          expect(npcHealth('g1'), paid + 1);
        });
      }
    }

    test('pays twice in a turn when they were healed between', () async {
      await prepare();
      await mark();
      await hurtHero('bran', 0);
      await hurtHero('bran', 3);
      await mark();
      expect(npcHealth('g1'), 22);
    });

    test('and healed before the answer may be marked after it', () async {
      await prepare();
      await hurtHero('bran', 0);
      aria.mapExchange.losesEvents = true;
      gm.map.perform(const MarkHeroDead('bran'), by: gameMaster);
      await pumpEventQueue();
      await hurtHero('bran', 3);
      aria.mapExchange
        ..losesEvents = false
        ..comeBack();
      await pumpEventQueue();
      expect(gm.map.map.deaths.single.hasRisen, isTrue);
      expectSameMaps();
      expect(gm.askedDeath, 'bran death_magic');
      await gm.confirmDeath();
      expect(npcHealth('g1'), 21);
      expect(mayMark(), isTrue);
    });

    test('is not so after the rewind, with what it has paid', () async {
      await prepare();
      await next();
      await mark();
      expect(npcHealth('g1'), 21);
      gm.rewind();
      await pumpEventQueue();
      expect(npcHealth('g1'), 20);
      expect(gm.askedDeath, null);
      expect(mayMark(), isTrue);
    });

    test('stays so after the rewind of a later turn', () async {
      await prepare();
      await hurtHero('bran', 10);
      await mark();
      await next();
      // The Health that comes back with the turn is no rise.
      await hurtHero('bran', 4);
      gm.rewind();
      await pumpEventQueue();
      expect(heroHealth('bran'), 10);
      expect(mayMark(), isFalse);

      // The rise is taken back too.
      await hurtHero('bran', 12);
      expect(mayMark(), isTrue);
      gm.rewind();
      await pumpEventQueue();
      expect(heroHealth('bran'), 10);
      expect(mayMark(), isFalse);
    });

    test('is forgotten with the end of the fight', () async {
      await prepare();
      await mark();
      gm.map.perform(const EndEncounter(), by: gameMaster);
      await pumpEventQueue();
      expect(gm.map.map.deaths, isEmpty);
      expectSameMaps();
    });

    test('is remembered out of a fight as well', () async {
      await prepare(fights: false);
      await hurtHero('bran', 0);
      await mark();
      expect(npcHealth('g1'), 21);
      await setHealth('g1', 25);
      expect(mayMark(), isFalse);
      await hurtHero('bran', 1);
      await mark();
      expect(npcHealth('g1'), 26);
    });

    test('is so for a device that was away', () async {
      await prepare();
      aria.mapExchange.losesEvents = true;
      await mark();
      await next(2);
      aria.mapExchange
        ..losesEvents = false
        ..comeBack();
      await pumpEventQueue();
      expect(mayMark(), isFalse);
      expect(aria.map.map.canMarkDead('bran'), isFalse);
    });

    test('and healed while away may be marked once they are back', () async {
      await prepare();
      await hurtHero('bran', 0);
      await mark();
      await next();
      bran.mapExchange.losesEvents = true;
      await hurtHero('bran', 5);
      bran.mapExchange
        ..losesEvents = false
        ..comeBack();
      await pumpEventQueue();
      expect(mayMark(), isTrue);
    });
  });

  group('Life Ward', () {
    test(
      'of a hero waits for damage from another device that leaves less than 10 '
      'Health',
      () async {
        await meet();
        await cast('aria', 'life_ward', on: 'bran');
        await gm.hitWithSpell('g1', 'arcane_bolt', on: 'bran', damage: 30);
        expect(heroHealth('bran'), 10);
        expect(aria.awaited, isEmpty);

        await gm.hitWithSpell('g1', 'arcane_bolt', on: 'bran', damage: 4);
        expect(aria.awaited, ['life_ward ward aria']);
        expectSameMaps();

        await aria.ward(die: 3);
        expect(heroHealth('bran'), 12);
        expect(spellsOn('bran'), isEmpty);
        expect(aria.records('aria'), isEmpty);
      },
    );

    test('saves one brought to 0 Health', () async {
      await meet();
      await cast('g1', 'life_ward', on: 'g2');
      await cast('aria', 'death_magic');
      await setHealth('g2', 5);
      expect(gm.awaited, ['life_ward ward g1']);
      await aria.hitWithSpell('aria', 'arcane_bolt', on: 'g2', damage: 9);
      expect(gm.askedDeath, 'g2 death_magic');

      await gm.ward(die: 2);
      expect(npcHealth('g2'), 4);
      expect(gm.askedDeath, null);
    });

    test('waits again after a reroll that leaves enough Health', () async {
      await meet();
      await cast('aria', 'life_ward', on: 'bran');
      await hurtHero('bran', 15);
      final hit = await gm.hitWithSpell(
        'g1',
        'arcane_bolt',
        on: 'bran',
        damage: 9,
      );
      expect(aria.awaited, ['life_ward ward aria']);

      await gm.rerollDamage(gm.lastResolver, hit, damage: 3);
      expect(aria.awaited, isEmpty);
      expect(spellsOn('bran'), ['life_ward']);
    });

    test('heals nobody under Curse of Mortality, and is over', () async {
      await meet();
      await cast('aria', 'life_ward', on: 'bran');
      await cast('g1', 'curse_of_mortality', on: 'bran', passes: false);
      await hurtHero('bran', 12);
      await gm.hitWithSpell('g1', 'arcane_bolt', on: 'bran', damage: 5);
      await aria.ward(die: 3);

      expect(heroHealth('bran'), 7);
      expect(spellsOn('bran'), ['curse_of_mortality']);
    });
  });

  group('A spirit', () {
    BattleMapToken? spirit([SpellDevice? device]) => (device ?? gm)
        .map
        .map
        .tokens
        .where((token) => token.isSpirit)
        .firstOrNull;

    Future<void> raise(String spellId) async {
      await meet();
      await cast('aria', spellId, on: 'g1', passes: false);
      await setHealth('g1', 0);
      await gm.confirmDeath();
    }

    test(
      'mark deals its damage each turn, only to one who has failed',
      () async {
        await meet();
        await cast('aria', 'spirit_mark', on: 'g1', passes: false);
        await cast('aria', 'spirit_mark', on: 'g2', passes: true);
        expect(spellsOn('g2'), isEmpty);
        await next(2);
        expect(aria.awaited, ['spirit_mark roll aria']);
        expect(gm.roller.steps.whereType<SpellTurnTest>(), isEmpty);

        // 1d6 + Willpower.
        await aria.turnRoll('spirit_mark', die: 3);
        await pumpEventQueue();
        expect(npcHealth('g1'), 36);
      },
    );

    test('rises next to the dead one with their sheet and all their Health, on the '
        'side of the mage', () async {
      await meet();
      gm.change('g1', (npc) => npc.combat.spendMana(20));
      await cast('aria', 'spirit_mark', on: 'g1', passes: false);
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 spirit_mark');
      await gm.confirmDeath();

      final token = spirit()!;
      expect(token.name, 'Genlock (spirit)');
      expect((token.health, token.maxHealth), (40, 40));
      expect(token.side, BattleMapSide.players);
      expect(token.cell.distanceTo(gm.token('g1').cell), 1);
      expect(gm.sheet(token.id).combat.currentMana, 40);
      expect(aria.npcs.copyOf(token), null);
      expect(aria.records('aria'), isEmpty);
      expectSameMaps();
    });

    for (final spellId in ['spirit_mark', 'lasting_mark']) {
      test('of $spellId stands, though the dead one lay', () async {
        await meet();
        gm.change('g1', (npc) => npc.combat.isProne = true);
        await cast('aria', spellId, on: 'g1', passes: false);
        await setHealth('g1', 0);
        await gm.confirmDeath();

        expect(gm.sheet('g1').combat.isProne, isTrue);
        expect(gm.sheet(spirit()!.id).combat.isProne, isFalse);
      });
    }

    // The one of [bonus] below 0 acts after all, and above 0 before all.
    Future<void> rollFor(String id, {required int bonus}) async {
      gm.map.perform(
        RollInitiative(
          tokenId: id,
          roll: InitiativeRoll(dice: const [3, 3, 3], modifier: bonus),
        ),
        by: gameMaster,
      );
      await pumpEventQueue();
    }

    int? roundsLeft(String id) =>
        gm.map.map.roundsLeftOf(gm.map.map.effectsOn(id).single);

    // What the map says is left in each of its turns, until it is gone.
    Future<List<int?>> turnsOf(String id) async {
      final left = <int?>[];
      for (var turn = 0; turn < 20 && spirit() != null; turn++) {
        if (gm.map.map.encounter!.currentId == id) left.add(roundsLeft(id));
        await next();
        expectSameMaps();
      }
      expect(spirit(), null);
      return left;
    }

    for (final (spellId, turns) in [
      ('spirit_mark', [1]),
      ('lasting_mark', [2, 1]),
    ]) {
      for (final hasMageActed in [true, false]) {
        for (final isBeforeMage in [true, false]) {
          test('of $spellId has ${turns.length} turns of its own: the mage has '
              '${hasMageActed ? '' : 'not '}acted this round, the spirit goes '
              '${isBeforeMage ? 'before' : 'after'} them', () async {
            await meet();
            await cast('bran', spellId, on: 'g1', passes: false);
            // To the turn of the second Genlock.
            if (hasMageActed) await next(3);
            await setHealth('g1', 0);
            await gm.confirmDeath();
            final id = spirit()!.id;
            expect(roundsLeft(id), turns.first);
            await rollFor(id, bonus: isBeforeMage ? 20 : -5);

            expect(await turnsOf(id), turns);
          });
        }
      }
    }

    test('has all its turns when its initiative is rolled late', () async {
      await raise('lasting_mark');
      final id = spirit()!.id;
      // Aria acts again.
      await next(3);
      expect(roundsLeft(id), 1);
      await rollFor(id, bonus: -5);
      expect(roundsLeft(id), 2);

      expect(await turnsOf(id), [2, 1]);
    });

    test(
      'is back in its last turn after a step back, and has it once',
      () async {
        await raise('spirit_mark');
        final id = spirit()!.id;
        await rollFor(id, bonus: -5);
        await next(3);
        expect(gm.map.map.encounter!.currentId, id);
        void stepBack() => gm.map.perform(
          StepTurnBack(gm.map.map.encounter!.turn),
          by: gameMaster,
        );

        // To the second Genlock, before the turn of the spirit.
        stepBack();
        await pumpEventQueue();
        expect(roundsLeft(id), 1);
        await next(2);
        // It has no turns left, and stays until the next one would start.
        expect(gm.map.map.encounter!.currentId, 'aria');
        expect(roundsLeft(id), null);
        stepBack();
        await pumpEventQueue();
        expect(gm.map.map.encounter!.currentId, id);
        expect(roundsLeft(id), 1);

        expect(await turnsOf(id), [1]);
      },
    );

    test('has its last turn again after the rewind of it', () async {
      await raise('spirit_mark');
      final id = spirit()!.id;
      await rollFor(id, bonus: -5);
      await next(3);
      await setHealth(id, 7);
      gm.rewind();
      await pumpEventQueue();
      expect(npcHealth(id), 40);
      expectSameMaps();

      expect(await turnsOf(id), [1]);
    });

    test(
      'that is defeated leaves by the rounds of the mage, but may be let live '
      'by a reroll first',
      () async {
        await raise('spirit_mark');
        final id = spirit()!.id;
        await rollFor(id, bonus: -5);
        // After its only turn.
        await next(4);
        await setHealth(id, 0);
        expect(spirit(), isNotNull);
        await setHealth(id, 3);
        expect(spirit(), isNotNull);
        await setHealth(id, 0);

        await next(3);
        expect(gm.map.map.encounter!.currentId, 'aria');
        expect(spirit(), null);
        expectSameMaps();
      },
    );

    test(
      'without initiative leaves after Willpower rounds of the mage',
      () async {
        await raise('spirit_mark');
        // Bran and the second Genlock.
        await next(2);
        expect(spirit(), isNotNull);

        await next();
        expect(spirit(), null);
        expectSameMaps();
      },
    );

    test(
      'of Lasting Mark stays twice as long, with +2 to attack and damage',
      () async {
        await raise('lasting_mark');
        final id = spirit()!.id;
        final npc = gm.sheet(id);
        int bonusOf(DiceRoll roll) => ActiveSpellService.rollEffects(
          roll,
          character: npc,
          nameOf: (spell) => spell.id,
        ).fold(0, (sum, effect) => sum + effect.bonus);
        final weapon = EquipmentCatalog.rangedWeapons.first;

        expect(
          bonusOf(
            DiceRoll(
              type: DiceRollType.attack,
              diceCount: 3,
              subject: AttackRollSubject(
                weaponName: weapon.name,
                weapon: weapon,
              ),
            ),
          ),
          2,
        );
        expect(
          bonusOf(
            DiceRoll(
              type: DiceRollType.damage,
              diceCount: 1,
              subject: DamageRollSubject(
                weaponName: weapon.name,
                weapon: weapon,
              ),
            ),
          ),
          2,
        );

        await next(4);
        expect(spirit(), isNotNull);
        await next(4);
        expect(spirit(), null);
      },
    );

    test('leaves with the end of the fight', () async {
      await raise('lasting_mark');
      gm.map.perform(const EndEncounter(), by: gameMaster);
      await pumpEventQueue();

      expect(spirit(), null);
    });

    test('of a mage against the heroes is their enemy', () async {
      await meet();
      await cast('g2', 'spirit_mark', on: 'g1', passes: false);
      await setHealth('g1', 0);
      await gm.confirmDeath();

      expect(spirit()!.side, BattleMapSide.enemies);
    });

    test('does not rise from a hero, whatever the mark', () async {
      await meet();
      await cast('g1', 'spirit_mark', on: 'bran', passes: false);

      expect(gm.map.map.canMarkDead('bran'), false);
    });

    test('is hurt by spells and enchanted weapons, and by others only when the game '
        'master says so', () async {
      await raise('spirit_mark');
      final id = spirit()!.id;
      final sword = EquipmentCatalog.meleeWeapons.first;

      final hit = await aria.hitWithWeapon('aria', sword, on: id, damage: 7);
      expect(npcHealth(id), 40);
      expect(gm.deaths.sparedHits.single.damage, 7);

      // The reroll takes the place of the hit.
      await aria.rerollDamage(aria.lastResolver, hit, damage: 9);
      expect(npcHealth(id), 40);
      expect(gm.deaths.sparedHits.single.damage, 9);
      gm.deaths.countHit(gm.deaths.sparedHits.single);
      await pumpEventQueue();
      expect(npcHealth(id), 31);
      expect(gm.deaths.sparedHits, isEmpty);

      await aria.hitWithSpell('aria', 'arcane_bolt', on: id, damage: 5);
      expect(npcHealth(id), 26);

      await cast('aria', 'frost_weapons');
      await aria.hitWithWeapon('aria', sword, on: id, damage: 6);
      expect(npcHealth(id), 20);
      expect(gm.deaths.sparedHits, isEmpty);

      await gm.hitWithWeapon('g2', sword, on: id, damage: 6);
      expect(npcHealth(id), 20);
      expect(gm.deaths.sparedHits.single.damage, 6);
      await next();
      expect(gm.deaths.sparedHits, isEmpty);
    });
  });

  group('a death that waits for the game master', () {
    Character sheet(String id) => ownerOf(id).sheet(id);
    int health(String id) =>
        id == 'g2' ? npcHealth(id)! : sheet(id).combat.currentHealth;
    int mana(String id) => sheet(id).combat.currentMana!;
    int spirits() => gm.map.map.tokens.where((token) => token.isSpirit).length;

    // [mage] has cast the spell and is hurt, and the first Genlock is killed.
    Future<void> kill(String mage, String spellId) async {
      await meet();
      final isMark = spellId.endsWith('mark');
      await cast(
        mage,
        spellId,
        on: isMark ? 'g1' : null,
        passes: isMark ? false : null,
      );
      mage == 'g2' ? await setHealth(mage, 20) : await hurtHero(mage, 20);
      ownerOf(mage).change(mage, (one) => one.combat.spendMana(20));
      await pumpEventQueue();
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 $spellId');
    }

    bool isOnMap(String spellId) =>
        gm.map.map.effects.any((effect) => effect.spellId == spellId);

    Future<void> untilOver(String spellId) async {
      for (var turn = 0; turn < 30 && isOnMap(spellId); turn++) {
        await next();
      }
      expect(isOnMap(spellId), isFalse);
    }

    // What the death gives [mage] for [spellId], once.
    Future<void> expectGain(String mage, String spellId) async {
      final before = (health(mage), mana(mage), spirits());
      await gm.confirmDeath();
      final (oldHealth, oldMana, _) = before;
      expect(
        (health(mage), mana(mage), spirits()),
        switch (spellId) {
          'death_magic' => (oldHealth + 1, oldMana, 0),
          'death_syphon' => (oldHealth, oldMana + 4, 0),
          _ => (oldHealth, oldMana, 1),
        },
      );
      expect(gm.askedDeath, null);
      expectSameMaps();
    }

    const spellIds = [
      'death_magic',
      'death_syphon',
      'spirit_mark',
      'lasting_mark',
    ];
    for (final mage in ['aria', 'g2']) {
      for (final spellId in spellIds) {
        test('keeps $spellId of $mage when its rounds are over', () async {
          await kill(mage, spellId);
          await untilOver(spellId);
          expect(ownerOf(mage).records(mage), isEmpty);
          expect(gm.askedDeath, 'g1 $spellId');
          await expectGain(mage, spellId);
        });

        test('keeps $spellId of $mage when it is over and cast anew', () async {
          await kill(mage, spellId);
          await untilOver(spellId);
          final isMark = spellId.endsWith('mark');
          await cast(
            mage,
            spellId,
            on: isMark ? 'g1' : null,
            passes: isMark ? false : null,
          );
          expect(isOnMap(spellId), isTrue);
          await expectGain(mage, spellId);
        });

        test('forgets $spellId of $mage that was dispelled', () async {
          await kill(mage, spellId);
          final effect = gm.map.map.effects.single;
          gm.map.perform(
            DispelSpells(
              casterId: 'g2',
              spells: [(castId: effect.castId, targetId: effect.targetId)],
            ),
            by: gameMaster,
          );
          await pumpEventQueue();
          expect(gm.map.map.deaths, isEmpty);
          expect(gm.deaths.awaited, null);
          expect(ownerOf(mage).records(mage), isEmpty);
          expectSameMaps();
        });

        test('forgets $spellId of $mage that was ended by hand', () async {
          await kill(mage, spellId);
          ownerOf(mage).change(
            mage,
            (one) => one.combat.endSpell(one.combat.spells.single),
          );
          await pumpEventQueue();
          expect(isOnMap(spellId), isFalse);
          expect(gm.map.map.deaths, isEmpty);
          expectSameMaps();
        });

        test(
          'forgets $spellId of $mage that the game master has ended',
          () async {
            await kill(mage, spellId);
            final effect = gm.map.map.effects.single;
            gm.map.perform(
              RemoveSpellEffects(effect.castId, targetId: effect.targetId),
              by: gameMaster,
            );
            await pumpEventQueue();
            expect(gm.map.map.deaths, isEmpty);
            expectSameMaps();
          },
        );
      }

      for (final (first, second) in [
        ('death_magic', 'death_syphon'),
        ('death_syphon', 'death_magic'),
      ]) {
        test('keeps $first of $mage that gave way to $second', () async {
          await kill(mage, first);
          await cast(mage, second);
          expect(isOnMap(first), isFalse);
          expect(gm.askedDeath, 'g1 $first');
          await expectGain(mage, first);
        });
      }
    }

    test('goes on for the spells that were not dispelled', () async {
      await meet();
      await cast('aria', 'death_magic');
      await cast('bran', 'death_syphon');
      bran.change('bran', (hero) => hero.combat.spendMana(10));
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 death_magic death_syphon');
      final effect = gm.map.map.effectsOn('aria').single;
      gm.map.perform(
        DispelSpells(
          casterId: 'g2',
          spells: [(castId: effect.castId, targetId: 'aria')],
        ),
        by: gameMaster,
      );
      await pumpEventQueue();

      expect(gm.askedDeath, 'g1 death_syphon');
      await gm.confirmDeath();
      expect(heroHealth('aria'), 40);
      expect(bran.mana('bran'), 54);
    });

    test('is not asked about once the swarm has no rounds left', () async {
      await meet();
      await cast('aria', 'stinging_swarm', on: 'g1');
      await setHealth('g1', 0);
      expect(gm.askedDeath, 'g1 stinging_swarm');
      await untilOver('stinging_swarm');

      expect(gm.map.map.deaths, isEmpty);
      expectSameMaps();
    });

    test('gives once to a mage who was away when the spell was over', () async {
      await kill('aria', 'death_magic');
      for (var turn = 0; turn < 10; turn++) {
        await next();
      }
      aria.mapExchange.losesEvents = true;
      aria.bus.isAway = true;
      await untilOver('death_magic');
      await gm.confirmDeath();
      expect(heroHealth('aria'), 20);

      aria.mapExchange
        ..losesEvents = false
        ..comeBack();
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(aria.records('aria'), isEmpty);
      expect(heroHealth('aria'), 21);
      expectSameMaps();
      await next(3);
      expect(heroHealth('aria'), 21);
      expect(gm.askedDeath, null);
    });

    test('is the same for a device that was away', () async {
      await kill('aria', 'death_magic');
      bran.mapExchange.losesEvents = true;
      await untilOver('death_magic');
      bran.mapExchange
        ..losesEvents = false
        ..comeBack();
      await pumpEventQueue();
      expectSameMaps();
      await expectGain('aria', 'death_magic');
    });

    test('waits again after the rewind of the turn, and gives once', () async {
      await kill('aria', 'death_magic');
      await untilOver('death_magic');
      await gm.confirmDeath();
      expect(heroHealth('aria'), 21);

      gm.rewind();
      await pumpEventQueue();
      expect(heroHealth('aria'), 20);
      expect(gm.askedDeath, 'g1 death_magic');
      await expectGain('aria', 'death_magic');
    });

    // Whether the end of the turn asks first, for one with no action left.
    Future<bool> asksOnEnd(
      SpellDevice device, {
      required BattleMapActor by,
    }) async {
      final id = gm.map.map.encounter!.currentId!;
      ownerOf(id).change(id, (one) => one.combat.majorActionsUsed = 1);
      await pumpEventQueue();
      var hasAsked = false;
      device.turns
          .endOf(by: by)!
          .ask(
            confirm: () async {
              hasAsked = true;
              return false;
            },
            onFailed: () {},
          );
      await pumpEventQueue();
      return hasAsked;
    }

    test('makes the end of the turn ask, on the device of a player', () async {
      const byAria = BattleMapActor.hero('aria');
      await kill('aria', 'death_magic');
      expect(await asksOnEnd(aria, by: byAria), isTrue);
      expect(gm.map.map.encounter!.currentId, 'aria');

      await gm.confirmDeath();
      expect(await asksOnEnd(aria, by: byAria), isFalse);
      expect(gm.map.map.encounter!.currentId, 'bran');
    });

    test('a hit on a spirit makes it ask on the device of the game master '
        'alone', () async {
      const byAria = BattleMapActor.hero('aria');
      await kill('aria', 'spirit_mark');
      await gm.confirmDeath();
      final id = gm.map.map.tokens.firstWhere((token) => token.isSpirit).id;
      final sword = EquipmentCatalog.meleeWeapons.first;
      await aria.hitWithWeapon('aria', sword, on: id, damage: 7);
      expect(await asksOnEnd(gm, by: gameMaster), isTrue);
      expect(gm.map.map.encounter!.currentId, 'aria');

      gm.deaths.dismissHit(gm.deaths.sparedHits.single);
      await aria.hitWithWeapon('aria', sword, on: id, damage: 7);
      expect(await asksOnEnd(aria, by: byAria), isFalse);
      expect(gm.map.map.encounter!.currentId, 'bran');
      expect(await asksOnEnd(gm, by: gameMaster), isFalse);
    });
  });

  group('the rewind of the turn', () {
    test('takes back the spirit, the Health, the Mana and the blast', () async {
      await meet();
      await cast('aria', 'spirit_mark', on: 'g1', passes: false);
      await cast('aria', 'virulent_walking_bomb', on: 'g1');
      await cast('aria', 'death_magic');
      await cast('bran', 'death_syphon');
      await hurtHero('aria', 20);
      bran.change('bran', (hero) => hero.combat.spendMana(10));
      await setHealth('g1', 5);
      await next();
      final before = gm.map.map;

      await setHealth('g1', 0);
      await gm.confirmDeath();
      await aria.blast(die: 1);
      expect(gm.map.map.tokens.length, 5);
      expect(heroHealth('aria'), 19);
      expect(bran.mana('bran'), 54);

      gm.rewind();
      await pumpEventQueue();
      expect(gm.map.map.tokens, unorderedEquals(before.tokens));
      expect(gm.map.map.effects, unorderedEquals(before.effects));
      expect(gm.map.map.deaths, isEmpty);
      expect(heroHealth('aria'), 20);
      expect(heroHealth('bran'), 40);
      expect(bran.mana('bran'), 50);
      expectSameMaps();

      // The same death can come again, and works anew.
      await setHealth('g1', 0);
      await gm.confirmDeath();
      expect(heroHealth('aria'), 21);
      expect(bran.mana('bran'), 54);
    });

    test('gives Life Ward back', () async {
      await meet();
      await cast('aria', 'life_ward', on: 'bran');
      await hurtHero('bran', 12);
      await next();
      await gm.hitWithSpell('g1', 'arcane_bolt', on: 'bran', damage: 5);
      await aria.ward(die: 3);
      expect(heroHealth('bran'), 13);

      gm.rewind();
      await pumpEventQueue();
      expect(heroHealth('bran'), 12);
      expect(spellsOn('bran'), ['life_ward']);
      expect(aria.awaited, isEmpty);
    });
  });

  test(
    'a device that comes late has the deaths and what waits for them',
    () async {
      await meet();
      bran.mapExchange.losesEvents = true;
      await cast('aria', 'stinging_swarm', on: 'g1');
      await setHealth('g1', 0);
      await gm.confirmDeath();
      bran.mapExchange
        ..losesEvents = false
        ..comeBack();
      await pumpEventQueue();

      expectSameMaps();
    },
  );
}
