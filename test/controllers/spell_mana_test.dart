//test/controllers/spell_mana_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';

import '../helpers/spell_devices.dart';
import '../repositories/fake_battle_map_table.dart';

// The spells that change Mana, stop the spells of others and take them off, between
// the devices of Aria, of Bran and of the game master with the Genlocks. The turns go:
// Aria, Bran, g1, g2. They stand in this order in a row, two metres apart, Aria at
// (8, 8). Everybody has 40 Health, 60 Mana, Magic 4 and spellpower 14.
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

  Future<void> begin() async {
    for (final (index, id) in ids.indexed) {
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

  Future<void> meet({
    bool fights = true,
    Set<String> withoutMana = const {},
  }) async {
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
          hasMana: !withoutMana.contains(id),
        ),
        by: gameMaster,
      );
    }
    await pumpEventQueue();
    if (fights) await begin();
  }

  setUp(() async {
    maps = FakeBattleMapTable();
    events = SpellBus();
    gm = SpellDevice(spendsMana: true);
    aria = SpellDevice(hero: spellHero('Aria'), spendsMana: true);
    bran = SpellDevice(hero: spellHero('Bran'), spendsMana: true);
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

  SpellDevice ownerOf(String id) => switch (id) {
    'aria' => aria,
    'bran' => bran,
    _ => gm,
  };
  Character sheet(String id) => ownerOf(id).sheet(id);
  int mana(String id) => ownerOf(id).mana(id);
  BattleMap map() => gm.map.map;
  int health(String id) => id.startsWith('g')
      ? map().tokenById(id)!.health!
      : sheet(id).combat.currentHealth;
  List<String> spellsOn(String id) => [
    for (final effect in map().effects)
      if (effect.targetId == id) effect.spellId,
  ];
  List<String> zones() => [for (final zone in map().zones) zone.spellId];

  Future<String> cast(
    String spellId, {
    String by = 'aria',
    String? on,
    List<String> alsoOn = const [],
    HexCell? place,
    int step = 0,
  }) async {
    final id = ownerOf(by)
        .cast(by, spellId, on: on, alsoOn: alsoOn, place: place, step: step);
    await pumpEventQueue();
    return id;
  }

  Future<void> answer(String id, {required bool passes}) async {
    ownerOf(id).answer(id, passes: passes);
    await pumpEventQueue();
  }

  Future<void> next([int turns = 1]) async {
    for (var turn = 0; turn < turns; turn++) {
      gm.next();
      await pumpEventQueue();
    }
  }

  Future<void> rewind() async {
    gm.rewind();
    await pumpEventQueue();
  }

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

  Future<void> zoneRoll(String by, String spellId, {required int die}) async {
    await ownerOf(by).zoneRoll(spellId, die: die);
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

  int questions(SpellDevice device) =>
      device.casts.questionsFor((_) => true).length;
  Iterable<TargetTestEvent> sent() => [
    for (final device in events.devices) ...device.sent,
  ];
  bool canCast(String id) =>
      ActiveSpellService.spellsInEffect(sheet(id)).forbiddingCasts.isEmpty;

  void expectSameEverywhere() {
    for (final device in [aria, bran]) {
      expect(device.map.map, map());
      expect(device.map.map.checksum, map().checksum);
    }
  }

  group('Mana Clash', () {
    test('takes 2 Mana for every 2 paid above the price', () async {
      await meet();
      await cast('mana_clash', on: 'bran', step: 3);
      expect(mana('aria'), 60 - 16);
      expect(mana('bran'), 60 - 6);
      expect(bran.tests.awaitingRollOf('bran'), hasLength(1));

      // Whatever comes of the test.
      await answer('bran', passes: true);
      expect(mana('bran'), 54);
      // The mage does not see what is left.
      expect(aria.history.entries.whereType<ManaNote>(), isEmpty);
    });

    test('an NPC loses Mana, and one with less loses what they have', () async {
      await meet();
      gm.change('g1', (one) => one.combat.currentMana = 3);
      await cast('mana_clash', on: 'g1', step: 2);
      expect(mana('g1'), 0);
      expect(mana('g2'), 60);

      await cast('mana_clash', by: 'g2', on: 'bran', step: 1);
      expect(mana('bran'), 58);
    });

    test('does nothing to one without Mana', () async {
      await meet(withoutMana: {'g1'});
      await cast('mana_clash', on: 'g1', step: 2);
      expect(aria.tests.involving('g1'), isEmpty);
      expect(aria.rolls.spellStages['mana_clash'], EffectRollStage.done);
      expect(sent().whereType<ManaChanged>(), isEmpty);
      expect(aria.notes, ['withoutMana Genlock']);
    });

    test('a rewind gives all of it back', () async {
      await meet();
      await cast('mana_clash', on: 'bran', step: 3);
      await cast('mana_clash', on: 'g1', step: 1);
      expect((mana('bran'), mana('g1')), (54, 58));
      await rewind();
      expect([for (final id in ids) mana(id)], [60, 60, 60, 60]);
    });

    test('counts once for one who was away, and one told twice', () async {
      await meet();
      bran.bus.isAway = true;
      await cast('mana_clash', on: 'bran', step: 3);
      expect(mana('bran'), 60);
      bran.bus.comeBack();
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(mana('bran'), 54);

      events.bring(sent().whereType<ManaChanged>().first);
      await pumpEventQueue();
      expect(mana('bran'), 54);
    });

    test('Mana lost in a turn that is over goes with that turn', () async {
      await meet();
      bran.bus.isAway = true;
      await cast('mana_clash', on: 'bran', step: 3);
      await next();
      bran.bus.comeBack();
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(mana('bran'), 54);

      // The turn of Bran is taken back, but not that of Aria.
      await rewind();
      expect(mana('bran'), 54);
    });
  });

  group('Mana Drain', () {
    setUp(meet);

    test('makes the casts dearer and gives the mage the difference', () async {
      await cast('mana_drain', on: 'bran');
      expect(mana('aria'), 57);
      expect(spellsOn('bran'), isEmpty);
      await answer('bran', passes: false);
      expect(spellsOn('bran'), ['mana_drain']);
      expect(
        ActiveSpellService.spellsInEffect(sheet('bran'))
            .total((modifiers) => modifiers.castingCost),
        1,
      );

      await cast('arcane_shield', by: 'bran');
      expect((mana('bran'), mana('aria')), (55, 58));
      await cast('arcane_shield', by: 'bran');
      expect((mana('bran'), mana('aria')), (50, 59));
    });

    test('nothing comes of it when the target passes the test', () async {
      await cast('mana_drain', on: 'bran');
      await answer('bran', passes: true);
      expect(spellsOn('bran'), isEmpty);
      await cast('arcane_shield', by: 'bran');
      expect((mana('bran'), mana('aria')), (56, 57));
    });

    test('an NPC drains a hero, each copy for itself', () async {
      await cast('mana_drain', by: 'g1', on: 'bran');
      await answer('bran', passes: false);
      expect((mana('g1'), mana('g2')), (57, 60));
      await cast('arcane_shield', by: 'bran');
      expect((mana('g1'), mana('g2')), (58, 60));
    });

    test('gives no more than the mage has room for', () async {
      await cast('mana_drain', on: 'g1');
      await answer('g1', passes: false);
      aria.change('aria', (one) => one.combat.currentMana = 60);
      await cast('arcane_shield', by: 'g1');
      expect(mana('aria'), 60);
    });

    test('a rewind takes back what was drained', () async {
      await cast('mana_drain', on: 'bran');
      await answer('bran', passes: false);
      await next();
      await cast('arcane_shield', by: 'bran');
      expect((mana('bran'), mana('aria')), (55, 58));
      await rewind();
      expect((mana('bran'), mana('aria')), (60, 57));
      expect(spellsOn('bran'), ['mana_drain']);
    });
  });

  group('Spell Shield', () {
    setUp(meet);

    test('pays the price and keeps the spell off, and no longer', () async {
      await cast('spell_shield', by: 'bran');
      expect(spellsOn('bran'), ['spell_shield']);
      expect(mana('bran'), 56);

      await cast('weakness', on: 'bran');
      final cost = findSpellById('weakness')!.manaCostAt(0);
      expect(mana('bran'), 56 - cost);
      expect(aria.tests.involving('bran'), isEmpty);
      expect(spellsOn('bran'), ['spell_shield']);
      expect(aria.notes, ['shielded bran']);
      expect(aria.rolls.spellStages['weakness'], EffectRollStage.done);

      // It lasts as many rounds as the Magic of the mage.
      await next(4 * round + 1);
      expect(spellsOn('bran'), isEmpty);
    });

    test('the others get theirs', () async {
      await cast('spell_shield', by: 'g1');
      await cast(
        'mind_blast',
        place: map().tokenById('g1')!.cell,
        alsoOn: ['bran', 'g1'],
      );
      expect(
        [
          for (final request in aria.tests.involving('aria'))
            request.target.tokenId,
        ],
        ['bran'],
      );
      expect(mana('g1'), 60 - 4 - 3);
    });

    test('without enough Mana it is gone and the spell works', () async {
      await cast('spell_shield', by: 'bran');
      bran.change('bran', (one) => one.combat.currentMana = 1);
      await cast('weakness', on: 'bran');
      expect(mana('bran'), 1);
      expect(spellsOn('bran'), isEmpty);
      expect(bran.records('bran'), isEmpty);
      expect(bran.tests.awaitingRollOf('bran'), hasLength(1));
    });

    test('keeps off the spells of friends, but not its own mage', () async {
      await cast('spell_shield', by: 'bran');
      await cast('heroic_offense', on: 'bran');
      expect(spellsOn('bran'), ['spell_shield']);
      await cast('arcane_shield', by: 'bran');
      expect(spellsOn('bran'), containsAll(['spell_shield', 'arcane_shield']));
    });

    test('pays the price without what the caster pays above it', () async {
      await cast('mana_drain', on: 'g1');
      await answer('g1', passes: false);
      await cast('spell_shield', by: 'bran');
      final before = mana('bran');
      final caster = mana('g1');
      await cast('weakness', by: 'g1', on: 'bran');
      final cost = findSpellById('weakness')!.manaCostAt(0);
      expect(before - mana('bran'), cost);
      expect(caster - mana('g1'), cost + 1);
    });

    test(
      'a cast on one who is away waits, and works on nobody later',
      () async {
        await cast('spell_shield', by: 'bran');
        bran.bus.isAway = true;
        final id = await cast('weakness', on: 'bran');
        final before = mana('aria');
        expect(aria.casts.casterOf('aria')!.awaited.single.names, ['bran']);
        expect(aria.tests.involving('bran'), isEmpty);

        await next();
        expect(aria.casts.casterOf('aria')!.awaited, isEmpty);
        expect(aria.stopped, [id]);
        expect(mana('aria'), before);

        bran.bus.comeBack();
        await pumpEventQueue();
        expect(mana('bran'), 56);
        expect(spellsOn('bran'), ['spell_shield']);
      },
    );

    test('a cast goes on when the one who was away comes back', () async {
      await cast('spell_shield', by: 'bran');
      bran.bus.isAway = true;
      await cast('weakness', on: 'bran');
      bran.bus.comeBack();
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(aria.casts.casterOf('aria')!.awaited, isEmpty);
      expect(aria.notes, ['shielded bran']);
    });

    test('a rewind gives the Mana back to both', () async {
      await cast('spell_shield', by: 'bran');
      await next();
      await cast('weakness', on: 'bran');
      expect(mana('bran'), lessThan(56));
      await rewind();
      expect((mana('aria'), mana('bran')), (60, 56));
      expect(spellsOn('bran'), ['spell_shield']);
    });
  });

  group('Spell Shield in a zone', () {
    setUp(meet);

    int costOf(String spellId) => findSpellById(spellId)!.manaCostAt(0);
    HexCell cellOf(String id) => map().tokenById(id)!.cell;
    bool isUnderZones(String id) =>
        SpellEffectService.effectsOn(map(), id).any((one) => one.isFromZone);

    // To the next turn of Aria, who pays the upkeep of her zone.
    Future<void> keepUp(String spellId, {required int turns}) async {
      await next(turns);
      expect(map().currentToken!.id, 'aria');
      aria.change('aria', (one) {
        for (final record in [...one.combat.spells]) {
          if (record.spellId == spellId && record.canExtend) {
            one.combat.extendSpell(record);
          }
        }
      });
      await pumpEventQueue();
    }

    for (final spellId in ['tempest', 'blizzard']) {
      test('pays once for $spellId cast on its mage', () async {
        await cast('spell_shield', by: 'bran');
        await cast(spellId, place: cellOf('bran'), alsoOn: ['bran']);
        final left = 56 - costOf(spellId);
        expect(mana('bran'), left);
        expect(isUnderZones('bran'), isFalse);

        // Neither the start of the turn nor a new entry counts.
        await next();
        expect(bran.awaited, isEmpty);
        await move('bran', away);
        await move('bran', const HexCell(9, 9));
        expect(bran.awaited, isEmpty);

        // Nor does the upkeep of the zone.
        await keepUp(spellId, turns: 3);
        await next();
        expect(zones(), [spellId]);
        expect(bran.awaited, isEmpty);
        expect(mana('bran'), left);
        expect(aria.tests.involving('bran'), isEmpty);
        expectSameEverywhere();
      });
    }

    for (final spellId in ['inferno', 'death_cloud', 'grease']) {
      test('pays for $spellId when its mage comes in, and once', () async {
        await cast('spell_shield', by: 'bran');
        await cast(spellId, place: away);
        expect(mana('bran'), 56);

        await move('bran', away);
        final left = 56 - costOf(spellId);
        expect(mana('bran'), left);
        expect(aria.awaited, isEmpty);
        expect(bran.notes, ['shielded bran']);

        await keepUp(spellId, turns: round);
        await next();
        expect(zones(), [spellId]);
        expect(aria.awaited, isEmpty);
        await move('bran', const HexCell(9, 8));
        await move('bran', away);
        expect(mana('bran'), left);
        // Nothing of the fire goes along.
        expect(spellsOn('bran'), ['spell_shield']);
        expect(health('bran'), 40);
        expectSameEverywhere();
      });
    }

    test('pays at the start of the turn for one who stood there', () async {
      await cast('spell_shield', by: 'bran');
      await cast('inferno', place: cellOf('bran'));
      expect(mana('bran'), 56);
      await next();
      expect(mana('bran'), 56 - costOf('inferno'));
      expect(aria.awaited, isEmpty);

      // The start of the turn is a part of it.
      await rewind();
      expect(mana('bran'), 56 - costOf('inferno'));
      expect(aria.awaited, isEmpty);
      expectSameEverywhere();
    });

    test('pays after the dice of its mage, and once with a rewind', () async {
      await cast('spell_shield', by: 'bran');
      await cast('inferno', place: cellOf('bran'));
      final release = bran.turns.hold();
      await next();
      release();
      await pumpEventQueue();
      expect(mana('bran'), 56 - costOf('inferno'));

      await rewind();
      expect(mana('bran'), 56 - costOf('inferno'));
      expectSameEverywhere();
    });

    test('pays once while the table is out of reach', () async {
      await cast('spell_shield', by: 'bran');
      await cast('inferno', place: cellOf('bran'));
      bran.mapExchange.isBroken = true;
      await next();
      expect(mana('bran'), 56 - costOf('inferno'));

      bran.mapExchange.isBroken = false;
      // The next try is in some seconds.
      await Future<void>.delayed(const Duration(seconds: 6));
      await pumpEventQueue();
      expect(mana('bran'), 56 - costOf('inferno'));
      expect(bran.awaited, isEmpty);
      expect(spellsOn('bran'), ['spell_shield']);
      expectSameEverywhere();
    });

    test('a rewind gives back what a move has cost', () async {
      await cast('spell_shield', by: 'bran');
      await cast('inferno', place: away);
      await next();
      await move('bran', away);
      expect(mana('bran'), 56 - costOf('inferno'));
      await rewind();
      expect(mana('bran'), 56);

      await move('bran', away);
      expect(mana('bran'), 56 - costOf('inferno'));
      expectSameEverywhere();
    });

    test('the zone works again when the shield is over', () async {
      await cast('spell_shield', by: 'bran');
      await cast('inferno', place: cellOf('bran'));
      await next();
      final left = mana('bran');
      gm.map.perform(
        RemoveSpellEffects(
          map().effectsOn('bran').single.castId,
          targetId: 'bran',
        ),
        by: gameMaster,
      );
      await keepUp('inferno', turns: 3);
      await next();
      expect(bran.awaited, contains('inferno test bran'));
      expect(mana('bran'), left);

      // A new shield pays anew.
      await cast('spell_shield', by: 'bran');
      expect(bran.awaited, isEmpty);
      expect(mana('bran'), left - 4 - costOf('inferno'));
      expectSameEverywhere();
    });

    test('without enough Mana it is gone and the zone works', () async {
      await cast('spell_shield', by: 'bran');
      bran.change('bran', (one) => one.combat.currentMana = 5);
      await cast('inferno', place: away);
      await move('bran', away);
      expect(mana('bran'), 5);
      expect(spellsOn('bran'), isEmpty);
      expect(bran.awaited, contains('inferno test bran'));
      expectSameEverywhere();
    });

    test('does not touch the zones of its own mage', () async {
      await cast('spell_shield', by: 'bran');
      await cast('inferno', by: 'bran', place: cellOf('bran'));
      await next();
      expect(mana('bran'), 56 - costOf('inferno'));
      expect(bran.awaited, contains('inferno test bran'));
    });

    test('of an NPC pays for the glyph it sets off', () async {
      await cast('spell_shield', by: 'g1');
      await cast('glyph_of_paralysis', place: away);
      await move('g1', away);
      expect(mana('g1'), 56 - costOf('glyph_of_paralysis'));
      expect(gm.awaited, isEmpty);
      expect(spellsOn('g1'), ['spell_shield']);
      expect(zones(), isEmpty);
      expectSameEverywhere();
    });

    test('keeps one mage out of a glyph that works on the others', () async {
      await cast('spell_shield', by: 'bran');
      await cast('glyph_of_neutralization', place: const HexCell(7, 8));
      await move('g2', const HexCell(6, 8));
      expect(mana('bran'), 56 - costOf('glyph_of_neutralization'));
      expect(
        aria.awaited.where((one) => one.contains('test')),
        ['aria', 'g1', 'g2'].map((id) => 'glyph_of_neutralization test $id'),
      );
      expect(canCast('bran'), isTrue);
    });

    test('pays for a zone that only changes its mage', () async {
      await cast('spell_shield', by: 'g1');
      await cast('entropic_cloud');
      final left = 56 - costOf('entropic_cloud');
      expect(mana('g1'), left);
      expect(gm.awaited, ['entropic_cloud test g2']);
      await zoneTest('g2', 'entropic_cloud', passes: false);
      expect((isUnderZones('g1'), isUnderZones('g2')), (false, true));

      // An ally of the mage pays too.
      await cast('spell_shield', by: 'bran');
      expect(mana('bran'), 56 - costOf('entropic_cloud'));
      expect(isUnderZones('bran'), isFalse);
      await next(round);
      expect(mana('g1'), left);

      // With the shield gone they are in the cloud again.
      gm.map.perform(RemoveSpellEffects(map().shieldOn('g1')!), by: gameMaster);
      await pumpEventQueue();
      expect(gm.awaited, ['entropic_cloud test g1']);
      expectSameEverywhere();
    });

    test(
      'Entropic Cloud is where its mage cast it, though it waited',
      () async {
        await cast('mana_cleanse', by: 'bran');
        await cast('entropic_cloud');
        expect(zones(), isEmpty);
        gm.map.perform(
          const MoveBattleMapToken(tokenId: 'aria', to: away),
          by: gameMaster,
        );
        await pumpEventQueue();
        await bran.stopCast(isStopped: false);
        expect(map().zones.single.center, const HexCell(8, 8));
        expect(aria.records('aria').single.isOnMap, isTrue);
        expectSameEverywhere();
      },
    );

    test('Anti-Magic Burst takes off a cloud, Dispel Magic does not', () async {
      await cast('entropic_cloud');
      await zoneTest('g1', 'entropic_cloud', passes: false);
      await cast('dispel_magic', by: 'bran', on: 'aria');
      expect(bran.casts.dispelsFor((_) => true), isEmpty);
      await cast('anti_magic_burst', by: 'bran');
      await bran.dispel('bran');
      expect(zones(), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expectSameEverywhere();
    });
  });

  for (final spellId in ['glyph_of_paralysis', 'glyph_of_neutralization']) {
    // The turns go: Aria, Bran, g1, g2.
    group('$spellId for one turn', () {
      Future<void> setOff({required int passed}) async {
        await meet();
        // Far enough from all but the one who comes near.
        await cast(spellId, place: const HexCell(8, 1));
        await next(passed);
        gm.rounds = 1;
        await move('g1', const HexCell(8, 2));
        await zoneTest('g1', spellId, passes: false);
        expect(spellsOn('g1'), [spellId]);
        expect(map().roundsLeftOf(map().effects.single), 1);
      }

      // Holds g1 in their turn that is [turns] turns away, and not in the next one.
      Future<void> expectHeldIn(int turns) async {
        await next(turns);
        expect(map().currentToken!.id, 'g1');
        expect(spellsOn('g1'), [spellId]);
        await next(round);
        expect(map().currentToken!.id, 'g1');
        expect(spellsOn('g1'), isEmpty);
        expectSameEverywhere();
      }

      test('takes the turn in which its target has come to it', () async {
        await setOff(passed: 2);
        await expectHeldIn(0);
      });

      test('takes the turn of the next round of one who has acted', () async {
        await setOff(passed: 3);
        await expectHeldIn(3);
      });

      test('takes the turn its target has still in this round', () async {
        await setOff(passed: 1);
        await expectHeldIn(1);
      });
    });
  }

  group('the end of the turn', () {
    setUp(meet);

    // Whether the end of the turn of Aria, who has used the major action, asks first.
    Future<bool> asks() async {
      aria.change('aria', (one) {
        if (one.combat.hasMajorAction) one.combat.useAction(ActionCost.major);
      });
      var hasAsked = false;
      aria.turns
          .endOf(by: const BattleMapActor.hero('aria'), tokenId: 'aria')!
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

    test('asks while there are spells to roll against', () async {
      await cast('arcane_shield', by: 'bran');
      await cast('dispel_magic', on: 'bran');
      expect(await asks(), isTrue);
      expect(map().currentToken!.id, 'aria');

      await aria.dispel('aria', die: 1);
      expect(await asks(), isFalse);
      expect(map().currentToken!.id, 'bran');
    });

    test('asks while a cast waits for an answer', () async {
      await cast('mana_cleanse', by: 'bran');
      await cast('arcane_shield');
      expect(await asks(), isTrue);

      await bran.stopCast(isStopped: true);
      expect(await asks(), isFalse);
      expect(map().currentToken!.id, 'bran');
    });
  });

  group('Mana Cleanse', () {
    setUp(meet);

    test('stops a cast for as much Mana, and shows only how much', () async {
      await cast('mana_cleanse', by: 'bran');
      expect(mana('bran'), 53);
      final id = await cast('weakness', on: 'g1');
      final cost = findSpellById('weakness')!.manaCostAt(0);

      final ask = bran.casts.questionsFor((_) => true).single;
      expect(ask.cost, cost);
      expect(aria.casts.casterOf('aria')!.awaited.single.names, ['bran']);
      expect(aria.tests.involving('g1'), isEmpty);

      await bran.stopCast(isStopped: true);
      expect(mana('bran'), 53 - cost);
      expect(mana('aria'), 60 - cost);
      expect(aria.stopped, [id]);
      expect(aria.notes, ['stopped bran']);
      expect(aria.tests.involving('g1'), isEmpty);
      expect(aria.casts.casterOf('aria')!.awaited, isEmpty);
      expect(spellsOn('bran'), ['mana_cleanse']);
    });

    test('lets a cast be, and it works as ever', () async {
      await cast('mana_cleanse', by: 'bran');
      await cast('weakness', on: 'g1');
      await bran.stopCast(isStopped: false);
      expect(mana('bran'), 53);
      await answer('g1', passes: false);
      expect(spellsOn('g1'), ['weakness']);

      // A spell on the caster and a zone wait too.
      await cast('arcane_shield');
      expect(spellsOn('aria'), isEmpty);
      await bran.stopCast(isStopped: false);
      expect(aria.records('aria').last.spellId, 'arcane_shield');
      expect(spellsOn('aria'), ['arcane_shield']);

      await cast('tempest', place: away);
      expect(zones(), isEmpty);
      await bran.stopCast(isStopped: false);
      expect(zones(), ['tempest']);
      expectSameEverywhere();
    });

    test('a stopped spell leaves nothing on the sheet or the map', () async {
      await cast('mana_cleanse', by: 'g1');
      await cast('arcane_shield');
      await gm.stopCast(isStopped: true);
      await cast('tempest', place: away);
      await gm.stopCast(isStopped: true);
      expect(aria.records('aria'), isEmpty);
      expect(zones(), isEmpty);
      expect(spellsOn('aria'), isEmpty);
    });

    test('asks only within 16 metres, and nobody without the Mana', () async {
      await cast('mana_cleanse', by: 'bran');
      await move('bran', const HexCell(17, 8));
      await cast('arcane_shield');
      expect(questions(bran), 0);
      expect(spellsOn('aria'), ['arcane_shield']);

      await move('bran', const HexCell(16, 8));
      await cast('arcane_shield');
      expect(questions(bran), 1);
      await bran.stopCast(isStopped: false);

      bran.change('bran', (one) => one.combat.currentMana = 1);
      await cast('weakness', on: 'g1');
      expect(questions(bran), 0);
      expect(aria.tests.involving('g1'), hasLength(1));
    });

    test('an upkeep waits, and a stopped one ends the spell', () async {
      await cast('haste', on: 'g2');
      expect(spellsOn('g2'), ['haste']);
      await cast('mana_cleanse', by: 'bran');
      // The last round of it.
      var record = aria.records('aria').single;
      while (!record.needsUpkeep) {
        await next(round);
        record = aria.records('aria').single;
      }
      final before = mana('aria');
      final caster = aria.casts.casterOf('aria')!;
      expect(caster.holdUpkeep(record), isTrue);
      expect(caster.isUpkeepHeld(record), isTrue);
      await pumpEventQueue();
      final ask = bran.casts.questionsFor((_) => true).single;
      expect(ask.cost, record.upkeep);
      expect(mana('aria'), before - record.upkeep!);

      await bran.stopCast(isStopped: true);
      expect(aria.records('aria'), isEmpty);
      expect(spellsOn('g2'), isEmpty);
      expect(mana('aria'), before - record.upkeep!);
      expect(mana('bran'), 53 - record.upkeep!);
    });

    test('an upkeep that is let be goes on', () async {
      await cast('haste', on: 'g2');
      await cast('mana_cleanse', by: 'bran');
      while (!aria.records('aria').single.needsUpkeep) {
        await next(round);
      }
      final record = aria.records('aria').single;
      final before = mana('aria');
      aria.casts.casterOf('aria')!.holdUpkeep(record);
      await pumpEventQueue();
      await bran.stopCast(isStopped: false);
      expect(aria.records('aria').single.needsUpkeep, isFalse);
      expect(mana('aria'), before - record.upkeep!);
      expect(spellsOn('g2'), ['haste']);
    });

    test('with no answer by the end of the turn nothing comes of it', () async {
      await cast('mana_cleanse', by: 'bran');
      bran.bus.isAway = true;
      final id = await cast('arcane_shield');
      await next();
      expect(aria.stopped, [id]);
      expect(aria.records('aria'), isEmpty);
      expect(mana('aria'), 56);

      bran.bus.comeBack();
      aria.bus.comeBack();
      await pumpEventQueue();
      expect(questions(bran), 0);
      expect(mana('bran'), 53);
    });

    test('a rewind of an open or a stopped cast gives all back', () async {
      await cast('mana_cleanse', by: 'bran');
      await next();
      await cast('weakness', by: 'bran', on: 'g1');
      await cast('arcane_shield');
      expect(questions(bran), 1);
      await rewind();
      expect(questions(bran), 0);
      expect((mana('aria'), mana('bran')), (60, 53));

      await cast('arcane_shield');
      await bran.stopCast(isStopped: true);
      await rewind();
      expect((mana('aria'), mana('bran')), (60, 53));
      expect(aria.casts.casterOf('aria')!.awaited, isEmpty);
    });

    test('with a Spell Shield there is one clear end', () async {
      await cast('mana_cleanse', by: 'g1');
      await cast('spell_shield', by: 'bran');
      // The one who cleanses is asked first; they let the shield go up.
      await gm.stopCast(isStopped: false);
      expect(spellsOn('bran'), ['spell_shield']);
      final shieldMana = mana('bran');

      // Stopped: the shield pays nothing.
      await cast('weakness', on: 'bran');
      expect(mana('bran'), shieldMana);
      await gm.stopCast(isStopped: true);
      expect(mana('bran'), shieldMana);
      expect(aria.notes, ['stopped Genlock']);

      // Let be: the shield pays.
      await cast('weakness', on: 'bran');
      await gm.stopCast(isStopped: false);
      expect(
        mana('bran'),
        shieldMana - findSpellById('weakness')!.manaCostAt(0),
      );
      expect(aria.tests.involving('bran'), isEmpty);
    });

    test('asks one after the other, the nearest first', () async {
      await cast('mana_cleanse', by: 'g1');
      await cast('mana_cleanse', by: 'g2');
      // The first one may stop the second.
      await gm.stopCast(isStopped: false);
      await cast('arcane_shield');
      expect(gm.casts.questionsFor((_) => true).single.mage.tokenId, 'g1');
      await gm.stopCast(isStopped: false);
      expect(gm.casts.questionsFor((_) => true).single.mage.tokenId, 'g2');
      await gm.stopCast(isStopped: true);
      expect((mana('g1'), mana('g2')), (53, 53 - 4));
      expect(spellsOn('aria'), isEmpty);
    });

    test('hears twice of a cast and pays once', () async {
      await cast('mana_cleanse', by: 'bran');
      await cast('arcane_shield');
      final ask = sent().whereType<CastAsked>().last;
      await bran.stopCast(isStopped: true);
      events.bring(ask);
      await pumpEventQueue();
      expect(questions(bran), 0);
      expect(mana('bran'), 49);
    });
  });

  group('Spellbloom', () {
    setUp(meet);

    test('gives Mana to every mage who starts their turn in it', () async {
      for (final id in ['bran', 'g1']) {
        ownerOf(id).change(id, (one) => one.combat.currentMana = 20);
      }
      await cast('spellbloom', place: map().tokenById('bran')!.cell);
      expect(mana('aria'), 52);
      expect(aria.awaited, isEmpty);

      await next();
      expect(aria.awaited, ['spellbloom roll aria']);
      await zoneRoll('aria', 'spellbloom', die: 5);
      expect(mana('bran'), 25);
      expect(aria.awaited, isEmpty);

      // An enemy too.
      await next();
      await zoneRoll('aria', 'spellbloom', die: 6);
      expect(mana('g1'), 26);

      // The rewind takes it back.
      await rewind();
      expect(mana('g1'), 20);
      expect(zones(), ['spellbloom']);
    });

    test('ends for stunt points until the end of the turn', () async {
      await cast('spellbloom', place: away);
      final zone = map().zones.single;
      // It is the turn of Aria, who has Magic 4.
      final points = aria.casts.pointsOf(aria.map.map.zones.single)!;
      expect(points, 4);
      await next(round);
      expect(aria.casts.pointsOf(aria.map.map.zones.single), 3);
      aria.casts.dismissForPoints(
        aria.map.map.zones.single,
        by: aria.roller.by(),
      );
      await pumpEventQueue();
      expect(zone.spellId, 'spellbloom');
      expect(zones(), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expect(aria.casts.bloomPointsOf('aria'), 3);
      await next();
      expect(aria.casts.bloomPointsOf('aria'), isNull);
    });

    test('gives no points in the turn of another', () async {
      await cast('spellbloom', place: away);
      await next();
      expect(aria.casts.pointsOf(aria.map.map.zones.single), isNull);
    });
  });

  group('one without Mana', () {
    test('gets nothing from Spellbloom', () async {
      await meet(withoutMana: {'g1'});
      await cast('spellbloom', place: map().tokenById('g1')!.cell);
      await next(2);
      expect(aria.awaited, isEmpty);
    });
  });

  group('Glyph of Neutralization', () {
    // Aria at (8, 8) draws it two metres to the left of her.
    const place = HexCell(7, 8);

    test(
      'is set off by a hero against the others, not by a hireling',
      () async {
        await meet();
        for (final (id, side) in [
          ('g1', BattleMapSide.players),
          ('bran', BattleMapSide.enemies),
        ]) {
          gm.map.perform(
            SetBattleMapTokenSide(tokenId: id, side: side),
            by: gameMaster,
          );
        }
        await cast('glyph_of_neutralization', place: place);
        Future<void> come(String id, HexCell to) async {
          gm.map.perform(
            MoveBattleMapToken(tokenId: id, to: to),
            by: gameMaster,
          );
          await pumpEventQueue();
        }

        await come('g1', const HexCell(6, 8));
        expect(aria.awaited, isEmpty);
        await come('bran', const HexCell(7, 7));
        // All around lose Mana, whatever their side is.
        expect(
          aria.awaited.where((one) => one.contains('test')),
          ids.map((id) => 'glyph_of_neutralization test $id'),
        );
        expectSameEverywhere();
      },
    );

    test('takes Mana from all around and keeps them from casting', () async {
      await meet();
      await cast('glyph_of_neutralization', place: place);
      expect(mana('aria'), 40);
      // Within ten metres, but not near enough to set it off.
      expect(aria.awaited, isEmpty);

      await move('g2', const HexCell(6, 8));
      // One roll for all four of them, after their tests.
      expect(aria.awaited.where((one) => one.contains('test')), hasLength(4));
      for (final id in ids) {
        await zoneTest(id, 'glyph_of_neutralization', passes: id == 'bran');
      }
      await zoneRoll('aria', 'glyph_of_neutralization', die: 2);
      expect([for (final id in ids) mana(id)], [30, 50, 50, 50]);
      expect([for (final id in ids) canCast(id)], [false, true, false, false]);
      expect(zones(), isEmpty);
      expect(aria.awaited, isEmpty);
      expect([for (final id in ids) health(id)], [40, 40, 40, 40]);
      expectSameEverywhere();

      // The die of the rounds shows 3: for three own turns, this one of Aria among them.
      await next(2 * round);
      expect(canCast('aria'), isFalse);
      await next(round);
      expect(canCast('aria'), isTrue);
      expect(canCast('g1'), isFalse);
      await next(2);
      expect(canCast('g1'), isTrue);
    });

    test('a rewind gives back the glyph and the Mana', () async {
      await meet();
      await cast('glyph_of_neutralization', place: place);
      await next();
      await move('g2', const HexCell(6, 8));
      for (final id in ids) {
        await zoneTest(id, 'glyph_of_neutralization', passes: false);
      }
      await zoneRoll('aria', 'glyph_of_neutralization', die: 1);
      expect(mana('g1'), 53);
      await rewind();
      expect([for (final id in ids) mana(id)], [40, 60, 60, 60]);
      expect(zones(), ['glyph_of_neutralization']);
      expect([for (final id in ids) canCast(id)], everyElement(isTrue));
    });

    test('before the fight nobody comes near, but for its caster', () async {
      await meet(fights: false);
      await cast('glyph_of_neutralization', place: const HexCell(6, 8));
      bool moves(String id, HexCell to) => gm.map.perform(
        MoveBattleMapToken(tokenId: id, to: to),
        by: gameMaster,
      );
      expect(moves('g1', const HexCell(6, 8)), isFalse);
      expect(moves('g1', const HexCell(5, 8)), isFalse);
      // Inside of the ten metres of it.
      expect(moves('g1', const HexCell(4, 8)), isTrue);
      expect(moves('aria', const HexCell(6, 8)), isTrue);
      await pumpEventQueue();
      expect(aria.awaited, isEmpty);

      await begin();
      // Only an enemy sets it off.
      await move('bran', const HexCell(7, 8));
      expect(aria.awaited, isEmpty);
      await move('g1', const HexCell(5, 8));
      expect(aria.awaited, isNotEmpty);
    });

    test('works on one without Mana as if they were not there', () async {
      await meet(withoutMana: {'g1'});
      await cast('glyph_of_neutralization', place: place);
      await move('g1', const HexCell(6, 8));
      expect(aria.awaited.where((one) => one.contains('g1')), isEmpty);
      expect(aria.awaited.where((one) => one.contains('test')), hasLength(3));
    });
  });

  group('Dispel Magic', () {
    setUp(meet);

    test('takes each spell off by a test of its own', () async {
      await cast('arcane_shield', by: 'bran');
      await cast('weakness', by: 'g1', on: 'bran');
      await answer('bran', passes: false);
      expect(spellsOn('bran'), ['arcane_shield', 'weakness']);

      await cast('dispel_magic', on: 'bran');
      expect(mana('aria'), 52);
      await aria.dispel('aria', spellId: 'arcane_shield');
      expect(spellsOn('bran'), ['weakness']);
      // The sheet of its mage has lost it too.
      expect(bran.records('bran'), isEmpty);
      expect(aria.notes, ['dispelled bran']);

      await aria.dispel('aria', die: 1);
      expect(spellsOn('bran'), ['weakness']);
      expect(aria.casts.dispelsFor((_) => true), isEmpty);
      expectSameEverywhere();
    });

    test('leaves the spell on the others', () async {
      await cast('weakness', by: 'g1', on: 'bran');
      await answer('bran', passes: false);
      await cast('anti_magic_ward', by: 'g1');
      await cast('heroic_offense', by: 'bran', on: 'aria');
      await cast('heroic_offense', by: 'bran', on: 'bran');
      await cast('dispel_magic', on: 'bran');
      await aria.dispel('aria', spellId: 'weakness');
      expect(spellsOn('bran'), isNot(contains('weakness')));
      expect(spellsOn('g1'), ['anti_magic_ward']);
    });

    test('takes off what the game master has put by hand', () async {
      gm.map.perform(
        PutSpellEffects([
          const SpellEffect.magical(
            castId: 'curse',
            name: 'Прокляття',
            targetId: 'bran',
            resistance: 20,
          ),
        ]),
        by: gameMaster,
      );
      await pumpEventQueue();
      expect(aria.map.map.effects.single.name, 'Прокляття');

      await cast('dispel_magic', on: 'bran');
      final item = aria.casts.dispelsFor((_) => true).single.items.single;
      expect((item.name, item.spellpower), ('Прокляття', 20));
      await aria.dispel('aria');
      expect(map().effects, isEmpty);
    });

    test('a rewind brings the dispelled back everywhere', () async {
      await cast('arcane_shield', by: 'bran');
      await next();
      await cast('dispel_magic', by: 'g1', on: 'bran');
      await gm.dispel('g1');
      expect(spellsOn('bran'), isEmpty);
      await rewind();
      expect(spellsOn('bran'), ['arcane_shield']);
      expect(bran.records('bran').single.spellId, 'arcane_shield');
      expect(gm.casts.dispelsFor((_) => true), isEmpty);
    });

    test('a test that is made again takes off what it reaches', () async {
      aria.learnToReroll();
      await cast('arcane_shield', by: 'bran');
      await cast('dispel_magic', on: 'bran');
      await aria.dispel('aria', die: 1);
      expect(spellsOn('bran'), ['arcane_shield']);
      await aria.rerollTest(passes: true);
      await pumpEventQueue();
      expect(spellsOn('bran'), isEmpty);
    });

    test('is over with the turn', () async {
      await cast('arcane_shield', by: 'bran');
      await cast('dispel_magic', on: 'bran');
      expect(aria.casts.dispelsFor((_) => true), hasLength(1));
      await next();
      expect(aria.casts.dispelsFor((_) => true), isEmpty);
      expect(spellsOn('bran'), ['arcane_shield']);
    });
  });

  group('Anti-Magic Burst', () {
    setUp(meet);

    test('takes off all around with one test, the zones too', () async {
      await cast('arcane_shield', by: 'bran');
      await cast('arcane_shield');
      await cast('tempest', by: 'g1', place: const HexCell(8, 14));
      await cast('spellbloom', by: 'g2', place: away);
      await move('g2', const HexCell(21, 8));
      await cast('arcane_shield', by: 'g2');

      await cast('anti_magic_burst');
      final dispel = aria.casts.dispelsFor((_) => true).single;
      expect(dispel.isShared, isTrue);
      expect(dispel.items, hasLength(3));
      await aria.dispel('aria');
      expect(spellsOn('bran'), isEmpty);
      expect(spellsOn('aria'), isEmpty);
      expect(aria.records('aria'), isEmpty);
      expect(bran.records('bran'), isEmpty);
      // What is far away stays.
      expect(zones(), ['spellbloom']);
      expect(spellsOn('g2'), ['arcane_shield']);
      expect([for (final one in gm.records('g1')) one.spellId], isEmpty);
      expectSameEverywhere();
    });

    test('works around the place where it was cast', () async {
      await cast('arcane_shield', by: 'g1');
      await cast('tempest', by: 'g1', place: const HexCell(8, 14));
      await cast('arcane_shield', by: 'g2');
      await cast('mana_cleanse', by: 'bran');

      await cast('anti_magic_burst');
      await move('aria', away);
      await bran.stopCast(isStopped: false);
      final items = aria.casts.dispelsFor((_) => true).single.items;
      expect(
        [for (final item in items) (item.spellId, item.key.targetId)],
        unorderedEquals([
          ('mana_cleanse', 'bran'),
          ('arcane_shield', 'g1'),
          ('arcane_shield', 'g2'),
          ('tempest', null),
        ]),
      );
    });

    test('a shield keeps the spells of its mage', () async {
      await cast('spell_shield', by: 'bran');
      await cast('arcane_shield', by: 'bran');
      final before = mana('bran');
      await cast('anti_magic_burst');
      expect(mana('bran'), before - 20);
      expect(aria.casts.dispelsFor((_) => true), isEmpty);
      expect(spellsOn('bran'), ['spell_shield', 'arcane_shield']);
    });

    test('a failed test takes off nothing', () async {
      await cast('arcane_shield', by: 'bran');
      await cast('anti_magic_burst');
      await aria.dispel('aria', die: 1);
      expect(spellsOn('bran'), ['arcane_shield']);
      expect(aria.casts.dispelsFor((_) => true), isEmpty);
    });
  });
}
