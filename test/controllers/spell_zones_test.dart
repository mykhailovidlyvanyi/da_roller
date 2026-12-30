//test/controllers/spell_zones_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';

import '../helpers/spell_devices.dart';
import '../repositories/fake_battle_map_table.dart';

// The spells that last in a place and those that move the tokens, between the devices
// of Aria, of Bran and of the game master with the Genlocks. The turns go: Aria, Bran,
// g1, g2. They stand in this order in a row, two metres apart, Aria at (8, 8).
// Everybody has 40 Health, Magic 4 and spellpower 14.
void main() {
  late FakeBattleMapTable maps;
  late SpellBus events;
  late SpellDevice gm;
  late SpellDevice aria;
  late SpellDevice bran;

  const ids = ['aria', 'bran', 'g1', 'g2'];
  const round = 4;

  // Far from all of them.
  const away = HexCell(22, 8);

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

  Future<void> begin({List<String> order = ids}) async {
    for (final (index, id) in order.indexed) {
      gm.map.perform(
        RollInitiative(
          tokenId: id,
          roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
        ),
        by: gameMaster,
      );
    }
    gm.map.perform(const BeginEncounter(), by: gameMaster);
    await pumpEventQueue();
  }

  Future<void> meet({bool fights = true}) async {
    for (final (index, id) in ids.indexed) {
      final isNpc = id.startsWith('g');
      gm.map.perform(
        AddBattleMapToken(
          tokenId: id,
          kind: isNpc ? BattleMapTokenKind.npc : BattleMapTokenKind.hero,
          sourceId: isNpc ? 'genlock-npc' : id,
          name: isNpc ? 'Genlock' : id,
          health: isNpc ? 40 : null,
          maxHealth: isNpc ? 40 : null,
          cell: HexCell(8 + index, 8),
        ),
        by: gameMaster,
      );
    }
    await pumpEventQueue();
    if (fights) await begin();
  }

  SpellDevice ownerOf(String id) => switch (id) {
    'aria' => aria,
    'bran' => bran,
    _ => gm,
  };
  Character sheet(String id) => ownerOf(id).sheet(id);
  BattleMap map() => gm.map.map;
  HexCell cellOf(String id) => map().tokenById(id)!.cell;

  Future<void> move(String id, HexCell to) async {
    expect(
      gm.map.perform(
        MoveBattleMapToken(tokenId: id, to: to),
        by: gameMaster,
      ),
      isTrue,
    );
    await pumpEventQueue();
  }

  Future<void> side(String id, BattleMapSide side) async {
    expect(
      gm.map.perform(
        SetBattleMapTokenSide(tokenId: id, side: side),
        by: gameMaster,
      ),
      isTrue,
    );
    await pumpEventQueue();
  }

  Future<void> next([int turns = 1]) async {
    for (var turn = 0; turn < turns; turn++) {
      gm.next();
      await pumpEventQueue();
    }
  }

  // Casts it at [place] or around the caster. Each of [on] rolls the test of the cast.
  Future<String> cast(
    String spellId, {
    String by = 'aria',
    HexCell? place,
    List<String> on = const [],
    Set<String> passing = const {},
  }) async {
    final id = ownerOf(by).cast(by, spellId, alsoOn: on, place: place);
    await pumpEventQueue();
    if (findSpellById(spellId)!.test?.isAskedOnCast ?? false) {
      for (final target in on) {
        ownerOf(target).answer(target, passes: passing.contains(target));
        await pumpEventQueue();
      }
    }
    return id;
  }

  Future<void> pay(String id, String spellId) async {
    ownerOf(id).change(id, (one) {
      final record = one.combat.spells.firstWhere(
        (spell) => spell.spellId == spellId,
      );
      expect(one.combat.extendSpell(record), isTrue);
    });
    await pumpEventQueue();
  }

  Future<void> zoneTest(
    String id,
    String spellId, {
    required bool passes,
  }) async {
    await ownerOf(id).zoneTest(spellId, by: id, passes: passes);
    await pumpEventQueue();
  }

  Future<void> zoneRoll(String id, String spellId, {required int die}) async {
    await ownerOf(id).zoneRoll(spellId, die: die);
    await pumpEventQueue();
  }

  int health(String id) => id.startsWith('g')
      ? map().tokenById(id)!.health!
      : sheet(id).combat.currentHealth;
  bool isProne(String id) => sheet(id).combat.isProne;
  int defence(String id) => CharacterStatusService.defence(sheet(id));
  int distance(String id, String actionId) =>
      CharacterActionsService.actions(sheet(id))
          .firstWhere((action) => action.id == actionId)
          .distance!;
  int bonusOf(String id, DiceRoll roll) => ActiveSpellService.rollEffects(
    roll,
    character: sheet(id),
    nameOf: (spell) => spell.id,
  ).fold(0, (sum, effect) => sum + effect.bonus);
  int total(String id, int Function(SpellModifiers) value) =>
      ActiveSpellService.spellsInEffect(sheet(id)).total(value);
  List<String> spellsOn(String id) => [
    for (final effect in map().effects)
      if (effect.targetId == id) effect.spellId,
  ];
  List<String> zones() => [for (final zone in map().zones) zone.spellId];

  void expectSameEverywhere() {
    for (final device in [aria, bran]) {
      expect(device.map.map, map());
      expect(device.map.map.checksum, map().checksum);
    }
  }

  const attack = DiceRoll(type: DiceRollType.attack, diceCount: 3);

  group('damage of those who come and who start their turn there', () {
    setUp(meet);

    for (final (:spellId, :failed, :passed, :isPenetrating) in [
      (spellId: 'inferno', failed: 3, passed: 2, isPenetrating: false),
      (spellId: 'death_cloud', failed: 3, passed: 2, isPenetrating: true),
      (spellId: 'tempest', failed: 2, passed: 1, isPenetrating: true),
    ]) {
      test(spellId, () async {
        await cast(spellId, place: away);
        expect(zones(), [spellId]);
        expect(aria.records('aria').single.isOnMap, isTrue);
        expect(aria.awaited, isEmpty);

        await move('g1', away);
        expect(gm.awaited, ['$spellId test g1', '$spellId roll aria?']);
        expect(aria.awaited, gm.awaited);
        await zoneTest('g1', spellId, passes: false);
        expect(aria.awaited, ['$spellId roll aria']);
        await zoneRoll('aria', spellId, die: 2);
        expect(health('g1'), 40 - failed * 2 - 4);
        expect(isProne('g1'), isFalse);
        expect(
          events.devices[1].sent.whereType<DamageDealt>().last.isPenetrating,
          isPenetrating,
        );
        expect(aria.awaited, isEmpty);

        // Moving about inside changes nothing.
        await move('g1', const HexCell(21, 8));
        expect(aria.awaited, isEmpty);

        await move('bran', away);
        await zoneTest('bran', spellId, passes: true);
        await zoneRoll('aria', spellId, die: 3);
        expect(health('bran'), 40 - passed * 3);
        expect(isProne('bran'), spellId == 'inferno');

        // The start of the turn of Bran, who is still inside.
        await next();
        expect(bran.awaited, ['$spellId test bran', '$spellId roll aria?']);
        await zoneTest('bran', spellId, passes: false);
        await zoneRoll('aria', spellId, die: 1);
        expect(health('bran'), 40 - passed * 3 - failed - 4);
        expectSameEverywhere();
      });
    }

    test('nobody but those who come inside is asked', () async {
      await cast('tempest', place: const HexCell(20, 8));
      // Four metres on every side of it.
      await move('g1', const HexCell(23, 8));
      expect(aria.awaited, isEmpty);
      // Through the zone and out on the other side.
      await move('g1', const HexCell(17, 8));
      expect(aria.awaited, isEmpty);
      await move('g1', const HexCell(18, 8));
      expect(aria.awaited, hasLength(2));
    });

    test('every entry counts, though one still waits', () async {
      await cast('tempest', place: away);
      await move('g1', away);
      await move('g1', const HexCell(12, 4));
      await move('g1', away);
      expect(aria.awaited, hasLength(4));
      for (var time = 0; time < 2; time++) {
        await zoneTest('g1', 'tempest', passes: false);
        await zoneRoll('aria', 'tempest', die: 1);
      }
      expect(health('g1'), 40 - 6 - 6);
    });

    test('those inside at the cast get what the cast does alone', () async {
      await cast('tempest', place: cellOf('g1'), on: ['bran', 'g1', 'g2']);
      expect(aria.awaited, isEmpty);
      expect(zones(), ['tempest']);
    });

    test('an NPC casts, and a hero comes into it', () async {
      await cast('death_cloud', by: 'g1', place: away);
      await move('bran', away);
      expect(bran.awaited, ['death_cloud test bran', 'death_cloud roll g1?']);
      await zoneTest('bran', 'death_cloud', passes: false);
      await zoneRoll('g1', 'death_cloud', die: 1);
      expect(health('bran'), 33);
      expectSameEverywhere();
    });

    test('two storms over each other work once', () async {
      await cast('tempest', place: away);
      await cast('tempest', by: 'g2', place: away);
      expect(zones(), hasLength(2));
      await move('bran', away);
      expect(bran.awaited.where((one) => one.contains('test')), hasLength(1));
    });

    test('out of a fight it works too', () async {
      gm.map.perform(const EndEncounter(), by: gameMaster);
      await pumpEventQueue();
      await cast('tempest', place: away);
      await move('g1', away);
      await zoneTest('g1', 'tempest', passes: false);
      await zoneRoll('aria', 'tempest', die: 1);
      expect(health('g1'), 34);
    });
  });

  for (final spellId in ['inferno', 'death_cloud']) {
    group('$spellId does nothing by the cast itself', () {
      setUp(meet);

      test('but at the start of a turn and on those who come', () async {
        await cast(spellId, place: cellOf('g1'), on: ['aria', 'bran', 'g1']);
        expect(aria.tests.involving('aria'), isEmpty);
        expect(aria.awaited, isEmpty);
        expect([for (final id in ids) health(id)], [40, 40, 40, 40]);
        expect([for (final id in ids) isProne(id)], everyElement(isFalse));
        expect(map().effects, isEmpty);
        expect(zones(), [spellId]);

        await next();
        expect(bran.awaited, ['$spellId test bran', '$spellId roll aria?']);
        await zoneTest('bran', spellId, passes: false);
        await zoneRoll('aria', spellId, die: 1);
        expect(health('bran'), 33);

        await move('g2', away);
        expect(aria.awaited, isEmpty);
        await move('g2', const HexCell(11, 8));
        expect(gm.awaited, ['$spellId test g2', '$spellId roll aria?']);
        await zoneTest('g2', spellId, passes: false);
        await zoneRoll('aria', spellId, die: 1);
        expect(health('g2'), 33);
        expectSameEverywhere();
      });

      test('so a Spell Shield pays nothing for it', () async {
        await cast('spell_shield', by: 'bran');
        final mana = sheet('bran').combat.currentMana;
        await cast(spellId, place: cellOf('bran'), on: ['bran']);
        expect(sheet('bran').combat.currentMana, mana);
        expect(spellsOn('bran'), ['spell_shield']);
      });
    });
  }

  test('what a zone asks for stays until the fight begins', () async {
    await meet(fights: false);
    await cast('tempest', place: away);
    await move('g1', away);
    final awaited = ['tempest test g1', 'tempest roll aria?'];
    expect(gm.awaited, awaited);

    for (final (index, id) in ids.indexed) {
      gm.map.perform(
        RollInitiative(
          tokenId: id,
          roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
        ),
        by: gameMaster,
      );
      await pumpEventQueue();
      expect(gm.awaited, awaited);
    }
    await zoneTest('g1', 'tempest', passes: false);
    expect(aria.awaited, ['tempest roll aria']);

    gm.map.perform(const BeginEncounter(), by: gameMaster);
    await pumpEventQueue();
    expect(aria.awaited, isEmpty);
    expect(map().zoneEvents, isEmpty);
    expect(zones(), ['tempest']);
    expectSameEverywhere();
  });

  group('Inferno', () {
    setUp(meet);

    test('burns on who leaves, until they pass a test', () async {
      await cast('inferno', place: away);
      await move('bran', away);
      await zoneTest('bran', 'inferno', passes: false);
      await zoneRoll('aria', 'inferno', die: 1);
      expect(health('bran'), 33);
      await move('bran', const HexCell(9, 8));
      expect(spellsOn('bran'), ['inferno']);

      await next();
      expect(bran.awaited, ['inferno test bran', 'inferno roll aria?']);
      await bran.turnTest('inferno', passes: false);
      await pumpEventQueue();
      await aria.turnRoll('inferno', die: 5);
      await pumpEventQueue();
      expect(health('bran'), 28);

      // It goes on when the zone is gone.
      await next(2 * round);
      expect(zones(), isEmpty);
      await bran.turnTest('inferno', passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), isEmpty);
      expect(health('bran'), 28);
      expect(aria.awaited, isEmpty);
      expectSameEverywhere();
    });

    test('goes out on the one who is back inside', () async {
      await cast('inferno', place: away);
      await move('g1', away);
      await move('g1', const HexCell(10, 8));
      expect(spellsOn('g1'), ['inferno']);
      await move('g1', away);
      expect(spellsOn('g1'), isEmpty);
    });

    test('is extended once', () async {
      await cast('inferno', place: away);
      await next(round);
      expect(map().roundsLeftOf(map().zones.single), 0);
      await pay('aria', 'inferno');
      expect(map().roundsLeftOf(map().zones.single), 1);
      expect(aria.records('aria').single.canExtend, isFalse);
      await next(round);
      expect(zones(), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });
  });

  group('Blizzard', () {
    setUp(meet);

    test('knocks down on the cast and at the start of a turn', () async {
      await cast(
        'blizzard',
        place: cellOf('g1'),
        on: ['g1', 'g2'],
        passing: {'g2'},
      );
      expect(isProne('g1'), isTrue);
      expect(isProne('g2'), isFalse);

      await next();
      // The damage is the same whatever the test, so nobody waits for it.
      expect(bran.awaited, ['blizzard test bran', 'blizzard roll aria']);
      await zoneRoll('aria', 'blizzard', die: 4);
      expect(health('bran'), 36);
      await zoneTest('bran', 'blizzard', passes: false);
      expect(isProne('bran'), isTrue);
      expect(aria.awaited, isEmpty);
    });

    test('two of them hinder as one, whoever casts them', () async {
      await cast('blizzard', place: away);
      await cast('blizzard', by: 'g1', place: away);
      expect(zones(), hasLength(2));
      await move('bran', away);
      expect(bonusOf('bran', attack), -2);
      expect(total('bran', (m) => m.rangedAttack), -5);
    });

    test('hinders attacks while one stands in it', () async {
      await cast('blizzard', place: away);
      expect(bonusOf('bran', attack), 0);
      await move('bran', away);
      expect(aria.awaited, isEmpty);
      expect(bonusOf('bran', attack), -2);
      expect(total('bran', (m) => m.rangedAttack), -5);
      expect(
        SpellEffectService.effectsOn(map(), 'bran').single.isFromZone,
        isTrue,
      );
      await move('bran', const HexCell(9, 8));
      expect(bonusOf('bran', attack), 0);
    });
  });

  group('Earthquake', () {
    setUp(meet);

    test('shakes those who are in it now', () async {
      final before = (defence('g1'), distance('g1', 'move'));
      await cast(
        'earthquake',
        place: cellOf('g1'),
        on: ['g1', 'g2'],
        passing: {'g1'},
      );
      expect(isProne('g1'), isFalse);
      expect(isProne('g2'), isTrue);
      expect(defence('g1'), before.$1 - 2);
      expect(distance('g1', 'move'), before.$2 - 5);

      await move('g1', const HexCell(24, 8));
      expect(defence('g1'), before.$1);
      await move('g1', const HexCell(10, 8));
      expect(gm.awaited, ['earthquake test g1']);
      await zoneTest('g1', 'earthquake', passes: false);
      expect(isProne('g1'), isTrue);

      await next();
      expect(bran.awaited, ['earthquake test bran']);
      await zoneTest('bran', 'earthquake', passes: true);
      expect(isProne('bran'), isFalse);
      expectSameEverywhere();
    });

    test('lasts as long as it is paid for', () async {
      await cast('earthquake', place: away);
      await next(round);
      await pay('aria', 'earthquake');
      await next(round);
      expect(zones(), ['earthquake']);
      // Not paid for this time.
      await move('g1', away);
      expect(gm.awaited, isEmpty);
      await next(round);
      expect(zones(), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });

    test('starts the turn of the caster once they have paid', () async {
      await cast('earthquake', place: cellOf('aria'));
      await next(round);
      expect(aria.awaited, isEmpty);
      await pay('aria', 'earthquake');
      expect(aria.awaited, ['earthquake test aria']);
      await zoneTest('aria', 'earthquake', passes: false);
      expect(isProne('aria'), isTrue);
    });
  });

  group('Grease', () {
    setUp(meet);

    test('trips on the cast, on entering and on moving inside', () async {
      await cast('grease', place: cellOf('g2'), on: ['g1', 'g2']);
      expect(isProne('g1'), isTrue);
      expect(aria.awaited, isEmpty);
      gm.change('g2', (one) => one.combat.isProne = false);

      await move('g2', const HexCell(12, 8));
      expect(gm.awaited, ['grease test g2']);
      await zoneTest('g2', 'grease', passes: false);
      expect(isProne('g2'), isTrue);

      await next(3 * round);
      expect(aria.awaited, isEmpty);
      expect(zones(), ['grease']);
      expectSameEverywhere();
    });

    test('burns all inside at once, then each turn for Magic rounds', () async {
      await cast('grease', place: cellOf('g2'));
      final zone = map().zones.single;
      aria.map.perform(
        IgniteSpellZone(zone.castId),
        by: const BattleMapActor.hero('aria'),
      );
      await pumpEventQueue();
      // One roll for the three of them: Aria stands six metres away.
      expect(aria.awaited, ['grease roll aria']);
      await zoneRoll('aria', 'grease', die: 5);
      expect([for (final id in ids) health(id)], [40, 35, 35, 35]);
      expect(aria.awaited, isEmpty);

      await next();
      expect(aria.awaited, ['grease roll aria']);
      await zoneRoll('aria', 'grease', die: 2);
      expect(health('bran'), 33);

      await next(3 * round - 1);
      expect(zones(), ['grease']);
      await next(round);
      expect(zones(), isEmpty);
      expectSameEverywhere();
    });

    test('is set on fire by the caster or the game master alone', () async {
      await cast('grease', place: away);
      final action = IgniteSpellZone(map().zones.single.castId);
      expect(
        bran.map.perform(action, by: const BattleMapActor.hero('bran')),
        isFalse,
      );
      expect(gm.map.perform(action, by: gameMaster), isTrue);
    });
  });

  group('Miasma', () {
    setUp(meet);

    test('weakens the enemies who come or start a turn in it', () async {
      await move('g1', const HexCell(16, 8));
      await cast('miasma');
      expect(zones(), ['miasma']);
      expect(aria.awaited, isEmpty);

      final before = defence('g1');
      await move('g1', const HexCell(12, 8));
      expect(gm.awaited, ['miasma test g1']);
      await zoneTest('g1', 'miasma', passes: false);
      expect(defence('g1'), before - 2);
      expect(bonusOf('g1', attack), -2);

      // It stays with one who has left, until the start of their next turn.
      await move('g1', const HexCell(20, 8));
      expect(defence('g1'), before - 2);
      await next(2);
      expect(spellsOn('g1'), isEmpty);
      expect(defence('g1'), before);
      expect(gm.awaited, isEmpty);

      await next();
      expect(gm.awaited, ['miasma test g2']);
      await zoneTest('g2', 'miasma', passes: true);
      expect(spellsOn('g2'), isEmpty);
      expectSameEverywhere();
    });

    test(
      'goes with the caster, and whom they come to has not entered',
      () async {
        await move('g1', away);
        await cast('miasma');
        await move('aria', const HexCell(20, 8));
        expect(aria.awaited, isEmpty);
        expect(map().isInZone(map().zones.single, away), isTrue);
        await next(2);
        expect(gm.awaited, ['miasma test g1']);
      },
    );

    test('does not take the ally of the caster', () async {
      await cast('miasma');
      await next();
      expect(bran.awaited, isEmpty);
    });

    test('is not cast again while it works, but is once it waits', () async {
      await cast('miasma');
      await cast('miasma');
      expect(zones(), ['miasma']);
      expect(aria.records('aria'), hasLength(1));
      await next(round);
      await cast('miasma');
      expect(zones(), ['miasma']);
      expect(aria.records('aria'), hasLength(1));
      expect(map().roundsLeftOf(map().zones.single), 1);
    });
  });

  test('Wrath of the Elvhen hurts the enemies by half of Magic', () async {
    await meet();
    await cast('wrath_of_the_elvhen');
    await next();
    expect(bran.awaited, isEmpty);
    await next();
    expect(gm.awaited, ['wrath_of_the_elvhen test g1']);
    await zoneTest('g1', 'wrath_of_the_elvhen', passes: false);
    expect(health('g1'), 38);
    expect(aria.awaited, isEmpty);
    await next();
    // Six metres away.
    expect(gm.awaited, isEmpty);
    await next();
    await pay('aria', 'wrath_of_the_elvhen');
    await next(2);
    await zoneTest('g1', 'wrath_of_the_elvhen', passes: true);
    expect(health('g1'), 38);
    expectSameEverywhere();
  });

  test('Wrath of the Elvhen of an NPC hurts a hero', () async {
    await meet();
    await cast('wrath_of_the_elvhen', by: 'g1');
    await next();
    await zoneTest('bran', 'wrath_of_the_elvhen', passes: false);
    expect(health('bran'), 38);
  });

  group('Entropic Cloud', () {
    int stuntPoints(String id) => total(id, (m) => m.stuntPoints);
    List<int> attacks() => [for (final id in ids) bonusOf(id, attack)];
    Future<void> testCloud(String id, {required bool passes}) =>
        zoneTest(id, 'entropic_cloud', passes: passes);

    // Casts it over all four, where g1 fails the test and g2 passes it.
    Future<String> castCloud({String by = 'aria'}) async {
      final id = await cast('entropic_cloud', by: by);
      await testCloud(by == 'aria' ? 'g1' : 'aria', passes: false);
      await testCloud(by == 'aria' ? 'g2' : 'bran', passes: true);
      return id;
    }

    test('helps the allies in it and hinders those who failed', () async {
      await meet();
      await cast('entropic_cloud');
      expect(gm.awaited, ['entropic_cloud test g1', 'entropic_cloud test g2']);
      expect(bran.awaited, isEmpty);
      // Nothing until the test.
      expect(attacks(), [2, 2, 0, 0]);
      await testCloud('g1', passes: false);
      await testCloud('g2', passes: true);
      expect(attacks(), [2, 2, -2, 0]);
      expect([for (final id in ids) stuntPoints(id)], [1, 1, -1, 0]);

      // Nobody is asked again while they stay.
      await next(4 * round);
      expect(gm.awaited, isEmpty);
      expect(attacks(), [2, 2, -2, 0]);

      gm.map.perform(const EndEncounter(), by: gameMaster);
      await pumpEventQueue();
      expect(zones(), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expect(attacks(), [0, 0, 0, 0]);
      expectSameEverywhere();
    });

    test('changes the sheet of a hero with their side, both ways', () async {
      await meet();
      await castCloud();
      (int, int) onSheet() => (bonusOf('bran', attack), stuntPoints('bran'));
      final helped = onSheet();
      expect(helped, (2, 1));

      await side('bran', BattleMapSide.enemies);
      expect(onSheet(), (0, 0));
      await testCloud('bran', passes: false);
      expect(onSheet(), (-2, -1));

      await side('bran', BattleMapSide.players);
      expect(onSheet(), helped);
      expectSameEverywhere();

      // What changes nothing for them leaves the sheet as it is.
      final before = sheet('bran');
      await move('g2', away);
      expect(sheet('bran'), same(before));
    });

    test('forgets the test of one who leaves, passed or failed', () async {
      await meet();
      await castCloud();
      for (final id in ['g1', 'g2', 'bran']) {
        await move(id, HexCell(22, 7 + ids.indexOf(id)));
        expect(bonusOf(id, attack), 0);
      }
      expect(gm.awaited, isEmpty);

      await move('g1', const HexCell(17, 8));
      expect(gm.awaited, ['entropic_cloud test g1']);
      expect(bonusOf('g1', attack), 0);
      await testCloud('g1', passes: true);
      expect(bonusOf('g1', attack), 0);
      await move('g2', const HexCell(16, 8));
      await testCloud('g2', passes: false);
      expect(bonusOf('g2', attack), -2);
      await move('bran', const HexCell(15, 8));
      expect(bran.awaited, isEmpty);
      expect(bonusOf('bran', attack), 2);

      // About inside.
      await move('g1', const HexCell(12, 8));
      await move('g2', const HexCell(12, 7));
      expect(gm.awaited, isEmpty);
      expectSameEverywhere();
    });

    test('asks no more of one who has left before the test', () async {
      await meet();
      await cast('entropic_cloud');
      await move('g1', away);
      expect(gm.awaited, ['entropic_cloud test g2']);
      await move('g1', const HexCell(10, 8));
      expect(gm.awaited, hasLength(2));
    });

    test('tests one who was pushed into it', () async {
      await meet();
      await move('g1', const HexCell(19, 8));
      await move('bran', const HexCell(20, 8));
      await cast('entropic_cloud');
      await testCloud('g2', passes: true);
      expect(gm.awaited, isEmpty);
      await cast('glyph_of_repulsion', by: 'bran', on: ['g1']);
      expect(map().isInZone(map().zones.first, cellOf('g1')), isTrue);
      expect(gm.awaited, ['entropic_cloud test g1']);
    });

    test('stays where it was cast, without its mage too', () async {
      await meet();
      await castCloud();
      await move('aria', away);
      expect(map().zones.single.center, const HexCell(8, 8));
      expect(attacks(), [0, 2, -2, 0]);
      await move('g2', const HexCell(23, 8));
      await move('aria', const HexCell(9, 7));
      expect(attacks(), [2, 2, -2, 0]);

      gm.map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
      await pumpEventQueue();
      expect(zones(), ['entropic_cloud']);
      expect(bonusOf('bran', attack), 2);
      expect(bonusOf('g1', attack), -2);
      expectSameEverywhere();
    });

    test('of a mage who came to the map with it is where they came', () async {
      aria.change('aria', (one) {
        one.combat.addSpell(
          const ActiveSpell(spellId: 'entropic_cloud', endsWithEncounter: true),
        );
      });
      await meet(fights: false);
      expect(map().zones.single.center, const HexCell(8, 8));
      expect(aria.records('aria').single.isOnMap, isTrue);
      expect(bonusOf('bran', attack), 2);
    });

    test('asks at the start of a turn those whose test the fight has taken '
        'away', () async {
      await meet(fights: false);
      await cast('entropic_cloud');
      await testCloud('g1', passes: false);
      expect(gm.awaited, ['entropic_cloud test g2']);
      await begin();
      expect(gm.awaited, isEmpty);
      expect(attacks(), [2, 2, -2, 0]);

      await next(2);
      expect(gm.awaited, isEmpty);
      await next();
      expect(gm.awaited, ['entropic_cloud test g2']);
      await testCloud('g2', passes: false);
      expect(bonusOf('g2', attack), -2);
      await next(round);
      expect(gm.awaited, isEmpty);
      expectSameEverywhere();
    });

    test('a test that may be made again waits for its end', () async {
      await meet();
      bran.learnToReroll();
      await cast('entropic_cloud', by: 'g1');
      await zoneTest('bran', 'entropic_cloud', passes: false);
      expect(bonusOf('bran', attack), 0);
      await bran.rerollTest(passes: true);
      await pumpEventQueue();
      expect(bran.awaited, isNot(contains('entropic_cloud test bran')));
      expect(bonusOf('bran', attack), 0);
    });

    test('of one mage may be many, each with tests of its own', () async {
      await meet();
      // The first one covers all but g2.
      await move('g2', const HexCell(20, 8));
      final first = await cast('entropic_cloud');
      await testCloud('g1', passes: false);
      await move('aria', const HexCell(12, 8));
      final second = await cast('entropic_cloud');
      expect(map().zones.map((zone) => zone.castId), [first, second]);
      expect(aria.records('aria').map((one) => one.castId), [first, second]);
      expect(gm.awaited, ['entropic_cloud test g1', 'entropic_cloud test g2']);
      await testCloud('g1', passes: true);
      await testCloud('g2', passes: false);

      // Where they lie over each other they count once, and one failure is enough.
      expect(attacks(), [2, 2, -2, -2]);
      expect(stuntPoints('g1'), -1);
      expect(SpellEffectService.effectsOn(map(), 'bran'), hasLength(2));

      // Only the first one is there, then only the second one.
      await move('bran', const HexCell(0, 8));
      expect(bonusOf('bran', attack), 2);
      await move('bran', const HexCell(21, 8));
      expect(bonusOf('bran', attack), 2);

      // The caster ends the first one alone.
      aria.change('aria', (one) {
        one.combat.removeSpell(
          one.combat.spells.firstWhere((spell) => spell.castId == first),
        );
      });
      await pumpEventQueue();
      expect(map().zones.single.castId, second);
      expect(aria.records('aria').single.castId, second);
      expect(attacks(), [2, 2, 0, -2]);
      expectSameEverywhere();
    });

    test('of an ally and of an enemy make nothing together', () async {
      await meet();
      await castCloud();
      await castCloud(by: 'g1');
      // Bran and g2 have passed the test of the enemy.
      expect(attacks(), [0, 2, 0, 2]);
      expect([for (final id in ids) stuntPoints(id)], [0, 1, 0, 1]);
      expectSameEverywhere();
    });

    test('of two allies help as one', () async {
      await meet();
      await cast('entropic_cloud');
      await cast('entropic_cloud', by: 'bran');
      expect(zones(), hasLength(2));
      expect([bonusOf('aria', attack), bonusOf('bran', attack)], [2, 2]);
      expect([stuntPoints('aria'), stuntPoints('bran')], [1, 1]);
    });

    test('takes a change of side for an entry or an exit', () async {
      await meet();
      await castCloud();

      await side('bran', BattleMapSide.enemies);
      expect(bonusOf('bran', attack), 0);
      expect(bran.awaited, ['entropic_cloud test bran']);
      await testCloud('bran', passes: false);
      expect(bonusOf('bran', attack), -2);

      await side('g1', BattleMapSide.players);
      expect(bonusOf('g1', attack), 2);
      expect(gm.awaited, isEmpty);
      // Back again, it is a new test.
      await side('g1', BattleMapSide.enemies);
      expect(bonusOf('g1', attack), 0);
      expect(gm.awaited, ['entropic_cloud test g1']);
      await side('g1', BattleMapSide.players);
      expect(gm.awaited, isEmpty);
      expectSameEverywhere();
    });

    test('takes the change of side of its mage for that of all', () async {
      await meet();
      await castCloud();
      await side('aria', BattleMapSide.enemies);
      expect(attacks(), [2, 0, 2, 2]);
      expect(aria.awaited, ['entropic_cloud test bran']);
      await testCloud('bran', passes: false);
      expect(attacks(), [2, -2, 2, 2]);
      expectSameEverywhere();
    });
  });

  group('the side of a token', () {
    setUp(meet);

    // A hireling of the heroes, and a hero against them.
    Future<void> turnOver() async {
      await side('g1', BattleMapSide.players);
      await side('bran', BattleMapSide.enemies);
    }

    test('tells whom Miasma weakens', () async {
      await turnOver();
      await cast('miasma');
      await next();
      expect(bran.awaited, ['miasma test bran']);
      await zoneTest('bran', 'miasma', passes: false);
      expect(spellsOn('bran'), ['miasma']);
      await next();
      expect(gm.awaited, isEmpty);
      await move('g1', away);
      await move('g1', const HexCell(11, 7));
      expect(gm.awaited, isEmpty);

      // What is on them already stays, and what waits for a test does not.
      await side('bran', BattleMapSide.players);
      expect(spellsOn('bran'), ['miasma']);
      await next();
      expect(gm.awaited, ['miasma test g2']);
      await side('g2', BattleMapSide.players);
      expect(gm.awaited, isEmpty);
      expectSameEverywhere();
    });

    test('tells whom Wrath of the Elvhen hurts', () async {
      await turnOver();
      await cast('wrath_of_the_elvhen');
      await next();
      await zoneTest('bran', 'wrath_of_the_elvhen', passes: false);
      expect(health('bran'), 38);
      await next();
      expect(gm.awaited, isEmpty);
    });

    test('tells who sets off Glyph of Paralysis', () async {
      await turnOver();
      await cast('glyph_of_paralysis', place: const HexCell(8, 1));
      await move('g1', const HexCell(8, 2));
      expect(zones(), ['glyph_of_paralysis']);
      expect(map().zoneEvents, isEmpty);
      await move('bran', const HexCell(9, 1));
      // It is set off for good, whoever is an enemy now.
      await side('bran', BattleMapSide.players);
      expect(bran.awaited, ['glyph_of_paralysis test bran']);
      await zoneTest('bran', 'glyph_of_paralysis', passes: false);
      expect(spellsOn('bran'), ['glyph_of_paralysis']);
      expect(zones(), isEmpty);
      expectSameEverywhere();
    });

    test('tells whom Glyph of Warding protects', () async {
      const willpower = DiceRoll(
        type: DiceRollType.attribute,
        diceCount: 3,
        subject: AttributeRollSubject('WILLPOWER'),
      );
      await turnOver();
      await cast('glyph_of_warding', place: cellOf('bran'));
      expect([for (final id in ids) bonusOf(id, willpower)], [2, 0, 2, 0]);
      await side('aria', BattleMapSide.enemies);
      expect([for (final id in ids) bonusOf(id, willpower)], [2, 2, 0, 0]);
    });

    test('tells whom Invigorate reaches', () async {
      await turnOver();
      await cast('invigorate');
      int points(String id) => total(id, (m) => m.stuntPoints);
      expect([for (final id in ids) points(id)], [1, 0, 1, 0]);
      // It is on her still, and helps those she is with now.
      await side('aria', BattleMapSide.enemies);
      expect([for (final id in ids) points(id)], [1, 1, 0, 1]);
      expectSameEverywhere();
    });

    test('tells whom Entropic Cloud tests', () async {
      await turnOver();
      await cast('entropic_cloud');
      expect([for (final id in ids) bonusOf(id, attack)], [2, 0, 2, 0]);
      expect(aria.awaited, [
        'entropic_cloud test bran',
        'entropic_cloud test g2',
      ]);
    });

    test('tells whom a spell for all allies near its caster is on', () async {
      await turnOver();
      await cast('frost_weapons');
      expect(
        [for (final id in ids) spellsOn(id)],
        [
          ['frost_weapons'],
          isEmpty,
          ['frost_weapons'],
          isEmpty,
        ],
      );
    });

    test('of a mage who is gone stays with their zones', () async {
      await side('aria', BattleMapSide.enemies);
      await cast('entropic_cloud');
      gm.map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
      await pumpEventQueue();
      expect(map().zones.single.casterSide, BattleMapSide.enemies);
      expect(bonusOf('g1', attack), 2);
      await side('g1', BattleMapSide.players);
      expect(bonusOf('g1', attack), 0);
      expect(gm.awaited, ['entropic_cloud test g1']);
      expectSameEverywhere();
    });

    test('changed in the middle of a turn comes back with it', () async {
      await cast('entropic_cloud');
      await zoneTest('g1', 'entropic_cloud', passes: false);
      await zoneTest('g2', 'entropic_cloud', passes: true);
      await next();
      final before = map();

      await turnOver();
      await zoneTest('bran', 'entropic_cloud', passes: false);
      expect([for (final id in ids) bonusOf(id, attack)], [2, -2, 2, 0]);
      expectSameEverywhere();

      gm.rewind();
      await pumpEventQueue();
      expect(map().tokens, before.tokens);
      expect(map().tokens.any((token) => token.isOnOtherSide), isFalse);
      expect([for (final id in ids) bonusOf(id, attack)], [2, 2, -2, 0]);
      expect(map().zoneEvents, isEmpty);
      expectSameEverywhere();
    });

    test('is known to one who comes later', () async {
      await turnOver();
      final late = SpellDevice(hero: spellHero('Cara'));
      addTearDown(late.dispose);
      await late.sit(maps, events, 'cara');
      await pumpEventQueue();
      expect(late.map.map, map());
      expect(late.token('g1').side, BattleMapSide.players);
      expect(late.token('bran').side, BattleMapSide.enemies);
    });

    test('is not changed by a player', () async {
      for (final id in ['bran', 'g1']) {
        expect(
          bran.map.perform(
            SetBattleMapTokenSide(
              tokenId: id,
              side: id == 'bran'
                  ? BattleMapSide.enemies
                  : BattleMapSide.players,
            ),
            by: const BattleMapActor.hero('bran'),
          ),
          isFalse,
        );
      }
      await pumpEventQueue();
      expect(map().tokens.any((token) => token.isOnOtherSide), isFalse);
      expectSameEverywhere();
    });
  });

  group('Glyph of Warding', () {
    const willpower = DiceRoll(
      type: DiceRollType.attribute,
      diceCount: 3,
      subject: AttributeRollSubject('WILLPOWER'),
    );

    test('protects the allies who stand in it', () async {
      await meet();
      await cast('glyph_of_warding', place: cellOf('bran'));
      for (final id in ['aria', 'bran']) {
        expect(bonusOf(id, willpower), 2);
        expect(total(id, (m) => m.rangedDefence), 2);
        expect(total(id, (m) => m.defence), 0);
      }
      expect(bonusOf('g1', willpower), 0);

      // Another one over it adds nothing.
      await cast('glyph_of_warding', place: cellOf('aria'));
      expect(zones(), hasLength(2));
      expect(bonusOf('bran', willpower), 2);
      expect(aria.records('aria'), hasLength(2));

      await move('bran', const HexCell(20, 8));
      expect(bonusOf('bran', willpower), 0);
      expectSameEverywhere();
    });

    test('the oldest goes when there are more than Magic', () async {
      await meet();
      final first = await cast('glyph_of_warding', place: cellOf('aria'));
      for (var glyph = 0; glyph < 4; glyph++) {
        await cast('glyph_of_warding', place: cellOf('aria'));
      }
      expect(map().zones, hasLength(4));
      expect(map().zoneOf(first), isNull);
      expect(aria.records('aria'), hasLength(4));
    });
  });

  group('Glyph of Paralysis', () {
    test('waits for the first enemy, and works once', () async {
      await meet(fights: false);
      await cast('glyph_of_paralysis', place: const HexCell(8, 7));
      await move('g1', const HexCell(20, 8));
      await begin();
      expect(zones(), ['glyph_of_paralysis']);

      await move('bran', const HexCell(8, 6));
      expect(bran.awaited, isEmpty);
      await move('g1', const HexCell(9, 7));
      expect(gm.awaited, ['glyph_of_paralysis test g1']);
      await zoneTest('g1', 'glyph_of_paralysis', passes: false);
      expect(zones(), isEmpty);
      expect(spellsOn('g1'), ['glyph_of_paralysis']);
      expect(defence('g1'), 7);

      await move('g2', const HexCell(7, 7));
      expect(gm.awaited, isEmpty);
      // Three turns of g1, the most of 1d3, and none of them has begun yet.
      await next(3 * round + 1);
      expect(spellsOn('g1'), ['glyph_of_paralysis']);
      await next();
      expect(spellsOn('g1'), isEmpty);
      expectSameEverywhere();
    });

    test('is used up by one who passes the test too', () async {
      await meet();
      await cast('glyph_of_paralysis', place: const HexCell(8, 7));
      await move('g1', const HexCell(9, 7));
      await zoneTest('g1', 'glyph_of_paralysis', passes: true);
      expect(zones(), isEmpty);
      expect(spellsOn('g1'), isEmpty);
    });
  });

  group('Glyph of Paralysis before a fight', () {
    // Aria is at (8, 8), one hexagon from it, and the others farther away.
    const glyph = HexCell(8, 7);
    const beside = HexCell(8, 6);

    // Whether [by] may move the token of [id] to [to].
    Future<bool> goes(String id, HexCell to, {BattleMapActor? by}) async {
      final device = by == null ? ownerOf(id) : gm;
      final isMoved = device.map.perform(
        MoveBattleMapToken(tokenId: id, to: to),
        by: by ?? (id.startsWith('g') ? gameMaster : BattleMapActor.hero(id)),
      );
      await pumpEventQueue();
      expectSameEverywhere();
      return isMoved;
    }

    void rollInitiative() {
      for (final (index, id) in ids.indexed) {
        gm.map.perform(
          RollInitiative(
            tokenId: id,
            roll: InitiativeRoll(dice: List.filled(3, 6 - index), modifier: 0),
          ),
          by: gameMaster,
        );
      }
    }

    setUp(() async {
      await meet(fights: false);
      await cast('glyph_of_paralysis', place: glyph);
    });

    test('keeps away all but its caster, until the fight begins', () async {
      Future<void> expectClosed() async {
        for (final id in ['bran', 'g1']) {
          expect(await goes(id, glyph), isFalse, reason: id);
          expect(await goes(id, beside), isFalse, reason: id);
          // Nor by the hand of the game master.
          expect(await goes(id, beside, by: gameMaster), isFalse, reason: id);
        }
        expect(await goes('aria', glyph), isTrue);
        expect(await goes('aria', const HexCell(8, 8)), isTrue);
        expect(aria.awaited, isEmpty);
        expect(zones(), ['glyph_of_paralysis']);
      }

      await expectClosed();
      // Past it, to a place farther than two metres.
      expect(await goes('g1', const HexCell(8, 5)), isTrue);
      rollInitiative();
      await pumpEventQueue();
      await expectClosed();

      gm.map.perform(const BeginEncounter(), by: gameMaster);
      await pumpEventQueue();
      // The ally of the caster does not set it off.
      expect(await goes('bran', const HexCell(7, 7)), isTrue);
      expect(aria.awaited, isEmpty);
      expect(await goes('g1', beside), isTrue);
      expect(gm.awaited, ['glyph_of_paralysis test g1']);
      await zoneTest('g1', 'glyph_of_paralysis', passes: false);
      expect(spellsOn('g1'), ['glyph_of_paralysis']);
    });

    test('of an NPC keeps away the other NPCs too', () async {
      await cast('glyph_of_paralysis', by: 'g2', place: const HexCell(12, 8));
      const near = HexCell(12, 7);
      for (final id in ['aria', 'bran', 'g1']) {
        expect(await goes(id, near), isFalse, reason: id);
      }
      expect(await goes('g2', near), isTrue);
    });

    test('lets one who stood there stay, leave, and be tested at the start of '
        'their turn', () async {
      await cast('glyph_of_paralysis', place: const HexCell(10, 7));
      // g1 and g2 stand beside it now.
      expect(map().isInZone(map().zones.last, cellOf('g1')), isTrue);
      expect(map().isInZone(map().zones.last, cellOf('g2')), isTrue);
      expect(await goes('g1', const HexCell(10, 10)), isTrue);
      // There is no way back.
      expect(await goes('g1', const HexCell(10, 8)), isFalse);

      await begin();
      expect(gm.awaited, isEmpty);
      await next(3);
      expect(gm.awaited, ['glyph_of_paralysis test g2']);
    });

    test('a token added to the map does not get there', () async {
      Future<HexCell> add(String id, {HexCell? cell}) async {
        gm.map.perform(
          AddBattleMapToken(
            tokenId: id,
            kind: BattleMapTokenKind.hero,
            sourceId: id,
            name: id,
            cell: cell,
          ),
          by: gameMaster,
        );
        await pumpEventQueue();
        expectSameEverywhere();
        return cellOf(id);
      }

      final spawn = await add('cara');
      gm.map.perform(const RemoveBattleMapToken('cara'), by: gameMaster);
      await cast('glyph_of_paralysis', place: spawn);
      expect(map().zones, hasLength(2));
      for (final (id, cell) in [('dara', null), ('emma', spawn)]) {
        final got = await add(id, cell: cell);
        expect(BattleMap.metersBetween(got, spawn), greaterThan(2));
      }
    });

    test('a push stops before it, with nothing hit there', () async {
      await cast('glyph_of_paralysis', place: const HexCell(14, 8));
      await cast('glyph_of_repulsion', on: ['g1', 'g2'], passing: {'g1', 'g2'});
      expect(
        (cellOf('g1'), cellOf('g2')),
        (const HexCell(11, 8), const HexCell(12, 8)),
      );
      // g1 has run into g2, and g2 into nothing.
      expect([for (final bump in gm.roller.bumps) bump.target.id], ['g1']);
      expectSameEverywhere();
    });

    test('a push takes one who stood there out, or not at all', () async {
      await cast('glyph_of_paralysis', place: const HexCell(11, 8));
      await move('g1', const HexCell(10, 12));
      await cast('glyph_of_repulsion', on: ['g2'], passing: {'g2'});
      expect(cellOf('g2'), const HexCell(16, 8));

      // Somebody stands right behind the glyph, so g1 would stay beside it.
      await move('g1', const HexCell(15, 8));
      await cast('glyph_of_paralysis', place: const HexCell(15, 8));
      await cast('glyph_of_repulsion', on: ['g1'], passing: {'g1'});
      expect(cellOf('g1'), const HexCell(15, 8));
      expectSameEverywhere();
    });

    test('a pull stops before it', () async {
      await move('g2', const HexCell(14, 8));
      await cast('glyph_of_paralysis', by: 'g1', place: const HexCell(11, 8));
      await cast('ensnare', on: ['g2']);
      expect(cellOf('g2'), const HexCell(13, 8));
    });
  });

  test('Glyph of Warding keeps nobody away before a fight', () async {
    await meet(fights: false);
    await cast('glyph_of_warding', place: const HexCell(8, 7));
    await move('g1', const HexCell(8, 7));
    expect(cellOf('g1'), const HexCell(8, 7));
  });

  group('spells that move', () {
    setUp(meet);

    test('Glyph of Repulsion pushes all the enemies ten metres', () async {
      await cast('glyph_of_repulsion', on: ['g1', 'g2'], passing: {'g1'});
      expect(cellOf('g1'), const HexCell(15, 8));
      expect(cellOf('g2'), const HexCell(16, 8));
      expect(cellOf('bran'), const HexCell(9, 8));
      expect(isProne('g1'), isFalse);
      expect(isProne('g2'), isTrue);
      expect(gm.roller.bumps, isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });

    test('an NPC pushes the heroes, up to what is in the way', () async {
      // To the left there are only ten metres of the map.
      await move('g1', const HexCell(10, 9));
      await move('g1', const HexCell(10, 8));
      await cast('glyph_of_repulsion', by: 'g1', on: ['aria', 'bran']);
      expect(cellOf('aria'), const HexCell(3, 8));
      expect(cellOf('bran'), const HexCell(4, 8));

      await cast('glyph_of_repulsion', by: 'g1', on: ['aria', 'bran']);
      expect(cellOf('aria'), const HexCell(0, 8));
      expect(cellOf('bran'), const HexCell(1, 8));
      expect([
        for (final bump in gm.roller.bumps) bump.target.id,
      ], unorderedEquals(['aria', 'bran']));
      for (final bump in gm.roller.bumps) {
        gm.roller.dismiss(bump.event);
      }
      await pumpEventQueue();
      expect(gm.roller.bumps, isEmpty);
      expectSameEverywhere();
    });

    test('Telekinetic Burst throws those who fail to its edge', () async {
      await cast(
        'telekinetic_burst',
        place: const HexCell(10, 8),
        on: ids,
        passing: {'aria'},
      );
      expect(ids.every(isProne), isTrue);
      expect(cellOf('aria'), const HexCell(8, 8));
      // The place on the edge is taken by Aria.
      expect(cellOf('bran'), const HexCell(9, 8));
      expect(cellOf('g2'), const HexCell(12, 8));
      // Out of the very middle.
      expect(cellOf('g1').distanceTo(const HexCell(10, 8)), 2);
      expect([for (final bump in gm.roller.bumps) bump.target.id], ['bran']);
      expectSameEverywhere();
    });

    test('Ensnare pulls to the caster and hurts by a low Dragon Die', () async {
      await move('bran', const HexCell(8, 12));
      await cast('ensnare', on: ['g1', 'g2'], passing: {'g2'});
      expect(cellOf('g1'), const HexCell(9, 8));
      expect(cellOf('g2'), const HexCell(11, 8));
      // The Dragon Die of the failed test is 1.
      expect(health('g1'), 38);
      expect(health('g2'), 40);
      expectSameEverywhere();
    });

    test(
      'Ensnare of an NPC pulls several, each to a place of their own',
      () async {
        await cast('ensnare', by: 'g2', on: ['aria', 'bran']);
        // g1 stands between them.
        expect(cellOf('bran'), const HexCell(9, 8));
        expect(cellOf('aria'), const HexCell(8, 8));
        expect((health('aria'), health('bran')), (38, 38));
        expectSameEverywhere();
      },
    );

    test('Pull of the Abyss pulls to its middle and weakens', () async {
      const spellcasting = DiceRoll(
        type: DiceRollType.spellcasting,
        diceCount: 3,
      );
      final before = distance('g1', 'move');
      await cast(
        'pull_of_the_abyss',
        place: const HexCell(12, 8),
        on: ['bran', 'g1', 'g2'],
        passing: {'bran'},
      );
      expect(cellOf('g2'), const HexCell(12, 8));
      expect(cellOf('g1'), const HexCell(11, 8));
      expect(cellOf('bran'), const HexCell(9, 8));
      expect((bonusOf('g1', attack), bonusOf('g1', spellcasting)), (-2, -2));
      expect(
        (bonusOf('bran', attack), bonusOf('bran', spellcasting)),
        (-1, -1),
      );
      expect(distance('g1', 'move'), before - 6);
      expect(CharacterActionsService.moveAllowance(sheet('g1'))!.run, 0);
      expect(
        CharacterActionsService.moveAllowance(sheet('bran'))!.run,
        greaterThan(0),
      );
      await next(round);
      expect(map().effects, isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });

    test('one thrown into a zone has entered it', () async {
      await cast('tempest', by: 'g2', place: const HexCell(17, 8));
      await move('g2', const HexCell(20, 2));
      await cast('glyph_of_repulsion', on: ['g1']);
      expect(cellOf('g1'), const HexCell(15, 8));
      expect(gm.awaited, ['tempest test g1', 'tempest roll g2?']);
    });
  });

  group('what the table shares', () {
    setUp(meet);

    test('a turn taken back brings back zones, places and falls', () async {
      await cast('earthquake', place: away);
      await next();
      final before = map();
      await move('g1', away);
      await zoneTest('g1', 'earthquake', passes: false);
      await cast('glyph_of_repulsion', by: 'g2', on: ['bran']);
      await cast('grease', by: 'g2', place: cellOf('aria'));
      expect(isProne('g1'), isTrue);
      expect(zones(), hasLength(2));

      gm.rewind();
      await pumpEventQueue();
      expect(zones(), ['earthquake']);
      expect(map().tokens, before.tokens);
      expect(map().zoneEvents, isEmpty);
      expect(isProne('g1'), isFalse);
      expect(isProne('bran'), isFalse);
      expectSameEverywhere();

      // It works again after that.
      await move('g1', away);
      expect(gm.awaited, ['earthquake test g1']);
      await zoneTest('g1', 'earthquake', passes: false);
      expect(isProne('g1'), isTrue);
    });

    test('a used glyph is there again after its turn is taken back', () async {
      await cast('glyph_of_paralysis', place: const HexCell(8, 7));
      await next();
      await move('g1', const HexCell(9, 7));
      await zoneTest('g1', 'glyph_of_paralysis', passes: false);
      expect(zones(), isEmpty);
      gm.rewind();
      await pumpEventQueue();
      expect(zones(), ['glyph_of_paralysis']);
      expect(spellsOn('g1'), isEmpty);
      expectSameEverywhere();
    });

    test('the damage of a zone is taken back with its turn', () async {
      await cast('tempest', place: away);
      await next();
      await move('bran', away);
      await zoneTest('bran', 'tempest', passes: false);
      await zoneRoll('aria', 'tempest', die: 3);
      expect(health('bran'), 30);
      gm.rewind();
      await pumpEventQueue();
      expect(health('bran'), 40);
    });

    test('one who comes later sees the zones and what they wait for', () async {
      await cast('tempest', place: away);
      await move('g1', away);
      final late = SpellDevice(hero: spellHero('Cara'));
      addTearDown(late.dispose);
      await late.sit(maps, events, 'cara');
      await pumpEventQueue();
      expect(late.map.map, map());
      expect(
        [for (final step in SpellTurnService.stepsOf(late.map.map)) step.key],
        [for (final step in aria.roller.steps) step.key],
      );
    });

    test('the target hears of the damage once they are back', () async {
      await cast('tempest', place: away);
      await move('bran', away);
      await zoneTest('bran', 'tempest', passes: false);
      bran.bus.isAway = true;
      await zoneRoll('aria', 'tempest', die: 1);
      expect(health('bran'), 40);
      bran.bus.comeBack();
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(health('bran'), 34);
      expect(aria.awaited, isEmpty);
    });

    test('an event that comes twice counts once', () async {
      await cast('tempest', place: away);
      await move('bran', away);
      await zoneTest('bran', 'tempest', passes: false);
      await zoneRoll('aria', 'tempest', die: 1);
      final before = map();
      [...maps.sent].forEach(gm.mapExchange.repeat);
      [...aria.bus.sent].forEach(events.bring);
      await pumpEventQueue();
      expect(map(), before);
      expect(health('bran'), 34);
    });

    test('what was not rolled goes with the turn, after a warning', () async {
      await cast('tempest', place: away);
      await move('g1', away);
      var isWarned = false;
      gm.turns
          .endOf(by: gameMaster)!
          .ask(confirm: () async => isWarned = true, onFailed: () {});
      await pumpEventQueue();
      expect(isWarned, isTrue);
      expect(map().zoneEvents, isEmpty);
      expect(aria.awaited, isEmpty);
      expect(health('g1'), 40);
      expect(zones(), ['tempest']);
    });

    test('a failed test that may be rolled again holds the fall', () async {
      bran.learnToReroll();
      await cast('earthquake', place: away);
      await move('bran', away);
      await zoneTest('bran', 'earthquake', passes: false);
      expect(isProne('bran'), isFalse);
      final step = aria.roller.steps.whereType<SpellZoneTestStep>().single;
      expect(step.isRerollAwaited, isTrue);
      expect(bran.awaited, ['earthquake test bran']);

      await bran.rerollTest(passes: true);
      await pumpEventQueue();
      expect(isProne('bran'), isFalse);
      expect(aria.awaited, isEmpty);
    });

    test('a zone goes when the caster ends it or the game master', () async {
      final own = await cast('tempest', place: away);
      aria.change('aria', (one) {
        one.combat.removeSpell(one.combat.spells.single);
      });
      await pumpEventQueue();
      expect(map().zoneOf(own), isNull);

      final other = await cast('tempest', place: away);
      gm.map.perform(RemoveSpellEffects(other), by: gameMaster);
      await pumpEventQueue();
      expect(zones(), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });

    test('keeps the caster and the spellpower, for those who dispel', () async {
      await cast('tempest', place: away);
      final zone = map().zones.single;
      expect((zone.casterId, zone.magic, zone.spellpower), ('aria', 4, 14));
      expect(zone.casterSide, BattleMapSide.players);
    });

    test('a zone in a place stays when its caster leaves the map', () async {
      await cast('glyph_of_warding', place: cellOf('bran'));
      await cast('miasma');
      gm.map.perform(const RemoveBattleMapToken('aria'), by: gameMaster);
      await pumpEventQueue();
      expect(zones(), ['glyph_of_warding']);
      expectSameEverywhere();
    });

    test('a defeated Genlock waits for nothing', () async {
      await cast('tempest', place: away);
      gm.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'g1', change: -40),
        by: gameMaster,
      );
      await move('g1', away);
      expect(gm.awaited, isEmpty);
    });
  });

  test('the glyphs are put within two metres of the caster', () {
    for (final id in ['glyph_of_paralysis', 'glyph_of_warding']) {
      final spell = findSpellById(id)!;
      expect(spell.reach.single.meters, 2);
      expect(spell.area, isA<CircleAtPoint>());
      expect(spell.isPickedOnMap, isTrue);
    }
    expect(
      findSpellById('glyph_of_paralysis')!.castingTime,
      SpellCastingTime.oneMinute,
    );
  });
}
