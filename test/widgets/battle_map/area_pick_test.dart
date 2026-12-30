//test/widgets/battle_map/area_pick_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/area_pick.dart';

void main() {
  const mageCell = HexCell(10, 8);

  BattleMapToken token(String id, HexCell cell, {bool isHero = true}) =>
      BattleMapToken(
        id: id,
        kind: isHero ? BattleMapTokenKind.hero : BattleMapTokenKind.npc,
        sourceId: id,
        name: id,
        cell: cell,
      );
  final mage = token('mage', mageCell);

  BattleMap mapOf(List<BattleMapToken> others) =>
      BattleMap.ofTokens([mage, ...others])!;

  AreaPick start(String spellId, {int? maxTargets}) {
    final spell = findSpellById(spellId)!;
    return AreaPick(
      AreaPickRequest(
        spellName: spellId,
        area: spell.area!,
        reach: spell.reach,
        maxTargets: () => maxTargets,
        canPickSelf: spell.canTargetSelf,
        termsOf: (_) => (cost: 0, isBlocked: false, isLate: false, note: null),
        onCast: (_, {mainTargetId, place}) {},
      ),
    );
  }

  List<String> targets(AreaPick pick, BattleMap map) => [
    for (final target in pick.targetsOn(map, map.tokenById('mage')!)) target.id,
  ];

  group('a circle at a point', () {
    final map = mapOf([
      token('foe', const HexCell(15, 8), isHero: false),
      token('friend', const HexCell(16, 8)),
      token('far', const HexCell(18, 8), isHero: false),
    ]);

    test('is ready once it has a place', () {
      final pick = start('shock');
      expect(pick.isReady(map, mage), isFalse);
      expect(pick.cellsOn(map, mage), isEmpty);

      final placed = pick.tapCell(const HexCell(15, 9), map, mage);
      expect(placed.isReady(map, mage), isTrue);
      expect(placed.cellsOn(map, mage), hasLength(7));
    });

    test('of Shock marks the enemies, and a tap changes a mark until the area '
        'moves', () {
      var pick = start('shock').tapCell(const HexCell(15, 8), map, mage);
      expect(targets(pick, map), ['foe']);

      pick = pick.tapToken(map.tokenById('friend')!, map, mage);
      expect(targets(pick, map), ['foe', 'friend']);
      pick = pick.tapToken(map.tokenById('foe')!, map, mage);
      expect(targets(pick, map), ['friend']);

      pick = pick.tapCell(const HexCell(15, 9), map, mage);
      expect(targets(pick, map), ['foe']);
    });

    test('of Shock marks a hero who is an enemy, and no hireling', () {
      final sides = mapOf([
        token(
          'hireling',
          const HexCell(15, 8),
          isHero: false,
        ).onSide(BattleMapSide.players),
        token('traitor', const HexCell(16, 8)).onSide(BattleMapSide.enemies),
      ]);
      var pick = start('shock').tapCell(const HexCell(15, 8), sides, mage);
      expect(targets(pick, sides), ['traitor']);
      // A mark is still changed by hand.
      pick = pick.tapToken(sides.tokenById('hireling')!, sides, mage);
      expect(targets(pick, sides), ['hireling', 'traitor']);
    });

    test('leaves out a dead NPC, who is still a target on their own', () {
      BattleMapToken npc(String id, HexCell cell, int health) => BattleMapToken(
        id: id,
        kind: BattleMapTokenKind.npc,
        sourceId: id,
        name: id,
        cell: cell,
        health: health,
        maxHealth: 20,
      );
      BattleMap mapWith(int health) => mapOf([
        npc('dead', const HexCell(13, 8), health),
        npc('alive', const HexCell(12, 8), 20),
        // A hero at 0 Health is only dying: the map does not even know.
        token('friend', const HexCell(13, 9)),
      ]);
      final withDead = mapWith(0);
      final fireball = start('fireball')
          .tapCell(const HexCell(14, 8), withDead, mage);
      expect(targets(fireball, withDead), ['alive', 'friend']);
      expect(targets(fireball, mapWith(1)), ['dead', 'alive', 'friend']);

      final picked = start(
        'hallucination',
        maxTargets: 2,
      ).tapToken(withDead.tokenById('dead')!, withDead, mage);
      expect(targets(picked, withDead), ['dead']);
    });

    test('moves to a token outside it', () {
      final pick = start('shock')
          .tapCell(const HexCell(15, 8), map, mage)
          .tapToken(map.tokenById('far')!, map, mage);
      expect(pick.place, const HexCell(18, 8));
      expect(targets(pick, map), ['far']);
    });

    test('for everyone takes in the mage, and a tap on a token moves it', () {
      var pick = start('fireball').tapCell(const HexCell(12, 8), map, mage);
      expect(targets(pick, map), ['mage']);

      pick = pick.tapToken(map.tokenById('foe')!, map, mage);
      expect(pick.place, const HexCell(15, 8));
      expect(targets(pick, map), ['foe', 'friend']);
      pick = pick.tapToken(map.tokenById('friend')!, map, mage);
      expect(targets(pick, map), containsAll(['foe', 'friend', 'far']));
    });

    test('stays in the reach of the spell and on the map', () {
      // Sleep reaches less far than the map is wide.
      final near = mapOf(const []);
      final pick = start('fireball').tapCell(const HexCell(29, 8), near, mage);
      final meters = pick.metersToPick!;
      expect(
        pick.isReady(near, mage),
        BattleMap.metersBetween(mageCell, const HexCell(29, 8)) <= meters,
      );
      expect(
        start('fireball')
            .tapCell(const HexCell(-1, 8), near, mage)
            .isReady(near, mage),
        isFalse,
      );
    });
  });

  group('a circle around a main target', () {
    // All but the last are within ten metres of each other.
    final map = mapOf([
      token('foe', const HexCell(14, 8), isHero: false),
      token('friend', const HexCell(12, 8)),
      token('other', const HexCell(13, 8)),
      token('away', const HexCell(28, 8), isHero: false),
    ]);
    AreaPick tap(AreaPick pick, String id, [BattleMap? on]) =>
        pick.tapToken((on ?? map).tokenById(id)!, on ?? map, mage);
    final hex = start('affliction_hex');

    test('needs one within reach', () {
      expect(hex.tapCell(const HexCell(12, 12), map, mage), same(hex));
      expect(tap(hex, 'away').isReady(map, mage), isFalse);
      expect(tap(hex, 'foe').isReady(map, mage), isTrue);
    });

    test('may be around an ally or the mage, who are marked then', () {
      final onFriend = tap(hex, 'friend');
      expect(onFriend.mainOn(map, mage)!.id, 'friend');
      expect(targets(onFriend, map), ['friend', 'foe']);

      final onMage = tap(hex, 'mage');
      expect(onMage.mainOn(map, mage)!.id, 'mage');
      expect(targets(onMage, map), ['mage', 'foe']);
    });

    test('marks the heroes for an NPC', () {
      final caster = map.tokenById('foe')!;
      final pick = hex.tapToken(caster, map, caster);
      expect(pick.targetsOn(map, caster).map((token) => token.id), [
        'foe',
        'mage',
        'friend',
        'other',
      ]);
    });

    test('takes in and takes out the others by a tap, the mage too', () {
      var pick = tap(tap(tap(hex, 'friend'), 'other'), 'mage');
      expect(targets(pick, map), ['friend', 'mage', 'foe', 'other']);
      pick = tap(tap(pick, 'foe'), 'mage');
      expect(targets(pick, map), ['friend', 'other']);
    });

    test('forgets all by a tap on the main target', () {
      final pick = tap(tap(tap(hex, 'friend'), 'other'), 'friend');
      expect(pick.isReady(map, mage), isFalse);
      expect(targets(pick, map), isEmpty);
      expect(targets(tap(pick, 'foe'), map), ['foe']);
    });

    test('goes with the main target while it is within reach', () {
      final pick = tap(tap(hex, 'friend'), 'other');
      BattleMap moved(HexCell to) => mapOf([
        for (final one in map.tokens)
          if (one.id == 'friend')
            token('friend', to)
          else if (one.id != 'mage')
            one,
      ]);
      final near = moved(const HexCell(17, 8));
      expect(pick.cellsOn(near, mage), contains(const HexCell(22, 8)));
      expect(targets(pick, near), ['friend', 'foe', 'other']);
      expect(pick.isReady(moved(const HexCell(27, 8)), mage), isFalse);
    });
  });

  test('a strip goes from the mage to any hexagon, without the mage', () {
    final map = mapOf([
      token('friend', const HexCell(11, 8)),
      token('foe', const HexCell(14, 8), isHero: false),
      token('past', const HexCell(15, 8), isHero: false),
    ]);
    final pick = start('flame_blast');
    expect(pick.isReady(map, mage), isFalse);
    expect(pick.tapToken(mage, map, mage).isReady(map, mage), isFalse);

    final aimed = pick.tapCell(const HexCell(25, 8), map, mage);
    expect(aimed.cellsOn(map, mage), {
      for (var column = 11; column <= 14; column++) HexCell(column, 8),
    });
    expect(targets(aimed, map), ['friend', 'foe']);

    final turned = aimed.tapCell(const HexCell(2, 8), map, mage);
    expect(targets(turned, map), isEmpty);
    expect(turned.isReady(map, mage), isTrue);
  });

  test('a circle around the mage is ready at once and goes with them', () {
    final pick = start('mass_paralysis');
    expect(pick.metersToPick, isNull);
    final foe = token('foe', const HexCell(12, 8), isHero: false);
    final map = mapOf([foe]);
    expect(pick.isReady(map, mage), isTrue);
    expect(targets(pick, map), ['foe']);
    // A tap on the field moves nothing.
    expect(pick.tapCell(const HexCell(3, 3), map, mage).cellsOn(map, mage), {
      ...pick.cellsOn(map, mage),
    });
  });

  group('targets picked one by one', () {
    final map = mapOf([
      token('near', const HexCell(11, 8)),
      token('edge', const HexCell(15, 8), isHero: false),
      token('far', const HexCell(16, 8)),
    ]);
    AreaPick tapAll(AreaPick pick, List<String> ids) => ids.fold(
      pick,
      (pick, id) => pick.tapToken(map.tokenById(id)!, map, mage),
    );

    test('are those in reach, the mage of Group Heal too', () {
      final pick = tapAll(start('group_heal', maxTargets: 6), [
        'near',
        'edge',
        'far',
        'mage',
      ]);
      expect(targets(pick, map), ['near', 'edge', 'mage']);
      expect(targets(tapAll(pick, ['edge']), map), ['near', 'mage']);
      expect(
        targets(
          tapAll(start('mass_rejuvenation', maxTargets: 6), ['mage']),
          map,
        ),
        isEmpty,
      );
    });

    test('are no more than the most', () {
      final pick = tapAll(start('group_heal', maxTargets: 1), ['near', 'mage']);
      expect(targets(pick, map), ['near']);
    });

    test('are not ready without one', () {
      final pick = start('group_heal', maxTargets: 6);
      expect(pick.isReady(map, mage), isFalse);
      expect(tapAll(pick, ['near']).isReady(map, mage), isTrue);
    });
  });
}
