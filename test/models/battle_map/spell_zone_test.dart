//test/models/battle_map/spell_zone_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';

const _gm = BattleMapActor.gameMaster();
const _middle = HexCell(15, 10);

BattleMap _map(Map<String, HexCell> cells) => cells.entries.fold(
  const BattleMap(),
  (map, entry) => map.apply(
    AddBattleMapToken(
      tokenId: entry.key,
      kind: entry.key == 'hero'
          ? BattleMapTokenKind.hero
          : BattleMapTokenKind.npc,
      sourceId: entry.key == 'hero' ? 'hero' : 'genlock',
      name: entry.key,
      health: entry.key == 'hero' ? null : 10,
      maxHealth: entry.key == 'hero' ? null : 10,
      cell: entry.value,
    ),
    by: _gm,
  )!,
);

SpellZone _zone({
  String castId = 'z1',
  String spellId = 'tempest',
  String casterId = 'hero',
  int radius = 4,
  HexCell? center = _middle,
}) => SpellZone(
  castId: castId,
  spellId: spellId,
  casterId: casterId,
  casterSide: BattleMapSide.players,
  magic: 2,
  spellpower: 14,
  span: SpellEffectSpan.untilRemoved,
  center: center,
  radius: radius,
);

MoveTokensBySpell _throw(SpellMove move, List<String> ids, {int meters = 10}) =>
    MoveTokensBySpell(
      castId: 'c1',
      spellId: 'glyph_of_repulsion',
      casterId: 'hero',
      center: _middle,
      move: move,
      meters: meters,
      targetIds: ids,
    );

void main() {
  for (final spellId in ['tempest', 'entropic_cloud']) {
    test('$spellId asks nothing of a dead NPC until they are healed', () {
      const dead = HexCell(15, 9);
      BattleMap after(BattleMap map, List<BattleMapAction> actions) =>
          actions.fold(map, (map, action) => map.apply(action, by: _gm)!);
      List<String> awaited(BattleMap map) =>
          [for (final event in map.zoneEvents) event.targetId]..sort();
      const enter = [
        MoveBattleMapToken(tokenId: 'dead', to: HexCell(25, 9)),
        MoveBattleMapToken(tokenId: 'dead', to: dead),
      ];

      var map = after(
        _map({
          'hero': const HexCell(2, 2),
          'dead': dead,
          'alive': const HexCell(16, 10),
        }),
        [
          const ChangeBattleMapTokenHealth(tokenId: 'dead', change: -10),
          PutSpellZone(_zone(spellId: spellId)),
        ],
      );
      map = after(map, enter);
      expect(awaited(map), isNot(contains('dead')));

      map = after(map, [
        const ChangeBattleMapTokenHealth(tokenId: 'dead', change: 5),
        ...enter,
      ]);
      expect(awaited(map), contains('dead'));
    });
  }

  group('a spell that moves tokens', () {
    test('pushes in every direction, straight away from the middle', () {
      final cells = {
        for (final (index, cell) in _middle.neighbours.indexed) 'n$index': cell,
      };
      final map = _map(cells);
      final moved = map.apply(
        _throw(SpellMove.away, [...cells.keys]),
        by: _gm,
      )!;
      for (final token in moved.tokens) {
        expect(_middle.distanceTo(token.cell), 6, reason: token.id);
        expect(cells[token.id]!.distanceTo(token.cell), 5, reason: token.id);
      }
      expect(moved.zoneEvents, isEmpty);
    });

    test('never puts two on one hexagon or anybody off the map', () {
      final cells = {
        'hero': const HexCell(1, 1),
        for (var index = 0; index < 12; index++)
          'n$index': HexCell(index % 4, 2 + index ~/ 4),
      };
      for (final move in SpellMove.values) {
        final moved = _map(cells).apply(
          MoveTokensBySpell(
            castId: 'c1',
            spellId: 'telekinetic_burst',
            casterId: 'hero',
            center: const HexCell(1, 3),
            move: move,
            meters: 10,
            targetIds: [...cells.keys],
          ),
          by: _gm,
        );
        final tokens = (moved ?? _map(cells)).tokens;
        expect({for (final token in tokens) token.cell}, hasLength(13));
        expect(tokens.every((token) => BattleMap.contains(token.cell)), isTrue);
      }
    });

    test('does not depend on the order of the targets', () {
      final map = _map({
        for (var index = 0; index < 5; index++)
          'n$index': HexCell(16 + index, 10),
      });
      final ids = [for (final token in map.tokens) token.id];
      for (final move in SpellMove.values) {
        expect(
          map.apply(_throw(move, ids), by: _gm),
          map.apply(_throw(move, ids.reversed.toList()), by: _gm),
        );
      }
    });

    test('is refused to those who do not have the caster', () {
      final map = _map({'hero': _middle, 'n1': const HexCell(16, 10)});
      final action = _throw(SpellMove.away, ['n1']);
      expect(map.apply(action, by: const BattleMapActor.hero('other')), isNull);
      expect(
        map.apply(action, by: const BattleMapActor.hero('hero')),
        isNotNull,
      );
    });
  });

  group('a zone', () {
    final map = _map({
      'hero': const HexCell(2, 2),
      'n1': const HexCell(25, 10),
    });

    test('takes a test once, and its roll once', () {
      final inside = [
        PutSpellZone(_zone()),
        const MoveBattleMapToken(tokenId: 'n1', to: _middle),
      ].fold(map, (map, action) => map.apply(action, by: _gm)!);
      final event = inside.zoneEvents.single;
      expect(event.trigger, SpellZoneTrigger.entered);
      // Nobody but the game master answers for a Genlock.
      final test = SettleSpellZoneTest(eventId: event.id, hasPassed: false);
      expect(inside.apply(test, by: const BattleMapActor.hero('hero')), isNull);
      final roll = UseSpellZoneRoll([event.id]);
      expect(inside.apply(roll, by: _gm), isNull);

      final failed = inside.apply(test, by: _gm)!;
      expect(failed.apply(test, by: _gm), isNull);
      final rolled = failed.apply(roll, by: _gm)!;
      expect(rolled.zoneEvents, isEmpty);
      expect(rolled.apply(roll, by: _gm), isNull);
    });

    test('is refused off the map, twice and to those without the caster', () {
      expect(
        map.apply(PutSpellZone(_zone(center: const HexCell(40, 1))), by: _gm),
        isNull,
      );
      final put = map.apply(PutSpellZone(_zone()), by: _gm)!;
      expect(put.apply(PutSpellZone(_zone()), by: _gm), isNull);
      expect(
        map.apply(
          PutSpellZone(_zone()),
          by: const BattleMapActor.hero('other'),
        ),
        isNull,
      );
      expect(
        put.apply(
          const RemoveSpellEffects('z1'),
          by: const BattleMapActor.hero('other'),
        ),
        anyOf(isNull, put),
      );
    });

    test('around the caster is gone with their token', () {
      final put = map.apply(
        PutSpellZone(_zone(spellId: 'miasma', center: null, radius: 10)),
        by: _gm,
      )!;
      expect(put.isInZone(put.zones.single, const HexCell(7, 2)), isTrue);
      expect(put.isInZone(put.zones.single, const HexCell(8, 2)), isFalse);
      expect(
        put.apply(const RemoveBattleMapToken('hero'), by: _gm)!.zones,
        isEmpty,
      );
    });

    test('counts in the checksum and in the equality of maps', () {
      final put = map.apply(PutSpellZone(_zone()), by: _gm)!;
      final other = map.apply(PutSpellZone(_zone(radius: 5)), by: _gm)!;
      expect(put, isNot(map));
      expect(put, isNot(other));
      expect({put.checksum, map.checksum, other.checksum}, hasLength(3));
    });
  });
}
