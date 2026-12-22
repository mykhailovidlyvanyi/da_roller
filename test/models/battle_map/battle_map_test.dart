//test/models/battle_map/battle_map_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';

const _gm = BattleMapActor.gameMaster();
const _alistair = BattleMapActor.hero('alistair');

AddBattleMapToken _hero(String id) => AddBattleMapToken(
  tokenId: id,
  kind: BattleMapTokenKind.hero,
  sourceId: id,
  name: id,
);

AddBattleMapToken _npc(String tokenId, {String name = 'Genlock'}) =>
    AddBattleMapToken(
      tokenId: tokenId,
      kind: BattleMapTokenKind.npc,
      sourceId: name,
      name: name,
    );

BattleMap _mapWith(List<BattleMapAction> actions) => actions.fold(
  const BattleMap(),
  (map, action) => map.apply(action, by: _gm)!,
);

void main() {
  group('BattleMap adding', () {
    test('puts heroes and NPCs into their own spawn zones', () {
      final map = _mapWith([_hero('alistair'), _npc('n1')]);

      final hero = map.tokenById('alistair')!;
      final npc = map.tokenById('n1')!;
      expect(BattleMap.isInSpawnZone(hero.cell, hero.kind), isTrue);
      expect(BattleMap.isInSpawnZone(npc.cell, npc.kind), isTrue);
      expect(BattleMap.isInSpawnZone(hero.cell, npc.kind), isFalse);
    });

    test('allows one token per hero', () {
      final map = _mapWith([_hero('alistair')]);
      final again = AddBattleMapToken(
        kind: BattleMapTokenKind.hero,
        sourceId: 'alistair',
        name: 'Alistair',
      );

      expect(map.apply(again, by: _alistair), isNull);
    });

    test('gives every hero a number of their own and a plain label', () {
      final map = _mapWith([
        _hero('alistair'),
        _hero('morrigan'),
        _hero('leliana'),
        const RemoveBattleMapToken('morrigan'),
        _hero('sten'),
      ]);

      expect(map.heroToken('leliana')!.number, 3);
      expect(map.heroToken('sten')!.number, 2);
      expect(map.heroToken('sten')!.label, 'sten');
    });

    test('numbers NPCs of the same name', () {
      final map = _mapWith([_npc('n1'), _npc('n2'), _npc('o', name: 'Ogre')]);

      expect(map.tokens.map((t) => t.label), ['Genlock', 'Genlock 2', 'Ogre']);
    });

    test('does not give a number away while a later one is on the map', () {
      final map = _mapWith([
        _npc('n1'),
        _npc('n2'),
        const RemoveBattleMapToken('n1'),
        _npc('n3'),
      ]);

      expect(map.tokens.map((t) => t.label), ['Genlock 2', 'Genlock 3']);
    });

    for (final kind in BattleMapTokenKind.values) {
      test('fills the ${kind.name} zone, then the column next to it', () {
        const zoneSize = BattleMap.spawnZoneColumns * BattleMap.rows;
        final map = _mapWith([
          for (var i = 0; i <= zoneSize; i++)
            AddBattleMapToken(kind: kind, sourceId: '$i', name: '$i'),
        ]);

        expect(map.tokens.map((t) => t.cell).toSet(), hasLength(zoneSize + 1));
        expect(
          map.tokens
              .take(zoneSize)
              .every((t) => BattleMap.isInSpawnZone(t.cell, kind)),
          isTrue,
        );
        expect(
          map.tokens.last.cell.column,
          kind == BattleMapTokenKind.hero
              ? anyOf(
                  BattleMap.heroZoneFirstColumn - 1,
                  BattleMap.heroZoneFirstColumn + BattleMap.spawnZoneColumns,
                )
              : BattleMap.columns - BattleMap.spawnZoneColumns - 1,
        );
      });
    }

    test('refuses a token when the whole map is taken', () {
      final map = _mapWith([
        for (var i = 0; i < BattleMap.columns * BattleMap.rows; i++)
          _npc('n$i'),
      ]);

      expect(map.apply(_npc('extra'), by: _gm), isNull);
    });
  });

  group('BattleMap moving', () {
    test('moves a token and leaves the map before it unchanged', () {
      final before = _mapWith([_hero('alistair')]);
      final start = before.tokenById('alistair')!.cell;

      final after = before.apply(
        const MoveBattleMapToken(tokenId: 'alistair', to: HexCell(10, 10)),
        by: _alistair,
      )!;

      expect(after.tokenAt(const HexCell(10, 10))!.id, 'alistair');
      expect(after.tokenAt(start), isNull);
      expect(before.tokenById('alistair')!.cell, start);
    });

    test('refuses a taken hexagon, the same one and one off the map', () {
      final map = _mapWith([_hero('alistair'), _npc('n1')]);

      for (final to in [
        map.tokenById('n1')!.cell,
        map.tokenById('alistair')!.cell,
        const HexCell(-1, 0),
        const HexCell(BattleMap.columns, 0),
        const HexCell(0, BattleMap.rows),
      ]) {
        final move = MoveBattleMapToken(tokenId: 'alistair', to: to);
        expect(map.apply(move, by: _gm), isNull, reason: '$to');
      }
    });

    test('measures two metres per hexagon', () {
      expect(
        BattleMap.metersBetween(const HexCell(3, 3), const HexCell(7, 3)),
        8,
      );
    });
  });

  group('BattleMap rights', () {
    test('a hero changes only their own token', () {
      final map = _mapWith([_hero('morrigan'), _npc('n1')]);

      for (final action in [
        _hero('leliana'),
        _npc('n2'),
        const MoveBattleMapToken(tokenId: 'morrigan', to: HexCell(10, 10)),
        const MoveBattleMapToken(tokenId: 'n1', to: HexCell(10, 10)),
        const RemoveBattleMapToken('morrigan'),
        const ClearBattleMap(),
      ]) {
        expect(
          map.apply(action, by: _alistair),
          isNull,
          reason: '${action.runtimeType}',
        );
      }

      final added = map.apply(_hero('alistair'), by: _alistair)!;
      final removed = added.apply(
        const RemoveBattleMapToken('alistair'),
        by: _alistair,
      )!;
      expect(added.heroToken('alistair'), isNotNull);
      expect(removed.heroToken('alistair'), isNull);
    });

    test('an NPC with the id of a hero is still not theirs', () {
      final map = _mapWith([_npc('n1', name: 'alistair')]);

      expect(
        map.apply(const RemoveBattleMapToken('n1'), by: _alistair),
        isNull,
      );
    });
  });

  group('BattleMap Health of a token', () {
    AddBattleMapToken wounded(String tokenId, {int health = 20}) =>
        AddBattleMapToken(
          tokenId: tokenId,
          kind: BattleMapTokenKind.npc,
          sourceId: 'Genlock',
          name: 'Genlock',
          health: health,
          maxHealth: 20,
        );
    ChangeBattleMapTokenHealth change(String tokenId, int by) =>
        ChangeBattleMapTokenHealth(tokenId: tokenId, change: by);

    test('is its own for every copy of an NPC', () {
      final map = _mapWith([wounded('n1'), wounded('n2')])
          .apply(change('n1', -7), by: _alistair)!;

      expect(map.tokenById('n1')!.health, 13);
      expect(map.tokenById('n2')!.health, 20);
    });

    test('stays from 0 to the maximum', () {
      final map = _mapWith([wounded('n1', health: 5)]);

      expect(map.apply(change('n1', -9), by: _gm)!.tokenById('n1')!.health, 0);
      expect(map.apply(change('n1', 30), by: _gm)!.tokenById('n1')!.health, 20);
    });

    test('changes nothing on a hero, nor past 0 or the maximum', () {
      final map = _mapWith([_hero('alistair'), wounded('n1', health: 0)]);

      expect(map.tokenById('alistair')!.health, isNull);
      expect(map.apply(change('alistair', -3), by: _gm), isNull);
      expect(map.apply(change('n1', -3), by: _gm), isNull);
      expect(_mapWith([wounded('n2')]).apply(change('n2', 3), by: _gm), isNull);
    });

    test('at 0 defeats the token, but not one that has none', () {
      final map = _mapWith([
        _hero('alistair'),
        wounded('n1', health: 1),
        AddBattleMapToken(
          tokenId: 'n2',
          kind: BattleMapTokenKind.npc,
          sourceId: 'Statue',
          name: 'Statue',
          health: 0,
          maxHealth: 0,
        ),
      ]);
      expect(map.tokens.where((token) => token.isDefeated), isEmpty);

      final hit = map.apply(change('n1', -1), by: _gm)!;
      expect(hit.tokenById('n1')!.isDefeated, isTrue);
      final healed = hit.apply(change('n1', 2), by: _gm)!;
      expect(healed.tokenById('n1')!.isDefeated, isFalse);
    });

    test('is set with its maximum by the game master only', () {
      final map = _mapWith([_hero('alistair'), wounded('n1')]);
      SetBattleMapTokenHealth set(String id, int health, int max) =>
          SetBattleMapTokenHealth(tokenId: id, health: health, maxHealth: max);

      final token = map.apply(set('n1', 25, 30), by: _gm)!.tokenById('n1')!;
      expect((token.health, token.maxHealth), (25, 30));
      expect(map.apply(set('n1', 25, 30), by: _alistair), isNull);
      expect(map.apply(set('n1', 20, 20), by: _gm), isNull);
      expect(map.apply(set('alistair', 5, 5), by: _gm), isNull);
    });

    test('is kept by a move', () {
      final map = _mapWith([wounded('n1', health: 8)]);
      final moved = map.apply(
        const MoveBattleMapToken(tokenId: 'n1', to: HexCell(10, 10)),
        by: _gm,
      )!;

      expect(moved.tokenById('n1')!.health, 8);
      expect(moved.tokenById('n1')!.maxHealth, 20);
    });
  });
}
