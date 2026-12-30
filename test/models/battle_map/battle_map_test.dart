//test/models/battle_map/battle_map_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';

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

  group('BattleMap adding a token with a place of its own', () {
    AddBattleMapToken placed(
      String id, {
      BattleMapTokenKind kind = BattleMapTokenKind.hero,
      String? name,
      required HexCell cell,
      required int number,
    }) => AddBattleMapToken(
      tokenId: id,
      kind: kind,
      sourceId: id,
      name: name ?? id,
      cell: cell,
      number: number,
    );

    test('puts it there under its number while both are free', () {
      final map = _mapWith([
        placed('alistair', cell: const HexCell(12, 3), number: 4),
      ]);

      expect(map.heroToken('alistair')!.cell, const HexCell(12, 3));
      expect(map.heroToken('alistair')!.number, 4);
    });

    test('gives the second of two who came at once the next free ones', () {
      final alistair = const BattleMap().placed(_hero('alistair'))!;
      final morrigan = const BattleMap().placed(_hero('morrigan'))!;
      expect(morrigan.cell, alistair.cell);

      final map = _mapWith([alistair, morrigan]);

      final first = map.heroToken('alistair')!;
      final second = map.heroToken('morrigan')!;
      expect((first.cell, first.number), (alistair.cell, 1));
      expect(second.cell.distanceTo(first.cell), 1);
      expect(second.number, 2);
    });

    test('lets NPCs of other names share a number', () {
      const npc = BattleMapTokenKind.npc;
      final map = _mapWith([
        placed(
          'n1',
          kind: npc,
          name: 'Genlock',
          cell: const HexCell(1, 1),
          number: 2,
        ),
        placed(
          'n2',
          kind: npc,
          name: 'Ogre',
          cell: const HexCell(2, 1),
          number: 2,
        ),
        placed(
          'n3',
          kind: npc,
          name: 'Genlock',
          cell: const HexCell(3, 1),
          number: 2,
        ),
      ]);

      expect(map.tokens.map((t) => t.label), [
        'Genlock 2',
        'Ogre 2',
        'Genlock 3',
      ]);
    });

    test('falls back to the spawn zone from a hexagon off the map', () {
      final map = _mapWith([
        placed('alistair', cell: const HexCell(-1, 0), number: 0),
      ]);

      final token = map.heroToken('alistair')!;
      expect(BattleMap.isInSpawnZone(token.cell, token.kind), isTrue);
      expect(token.number, 1);
    });
  });

  group('BattleMap checksum', () {
    test('is the same for the same tokens in another order', () {
      final map = _mapWith([_hero('alistair'), _npc('n1')]);
      final other = BattleMap.ofTokens(map.tokens.reversed.toList())!;

      expect(other.checksum, map.checksum);
    });

    // Fixed, as devices on other platforms have to get the same one.
    test('does not depend on the run of the app', () {
      expect(const BattleMap().checksum, 0x811c9dc5);
      expect(_mapWith([_hero('alistair')]).checksum, 2570695260);
    });

    test('tells apart maps where two tokens swapped their hexagons', () {
      BattleMap map(HexCell first, HexCell second) => BattleMap.ofTokens([
        for (final (id, cell) in [('n1', first), ('n2', second)])
          BattleMapToken(
            id: id,
            kind: BattleMapTokenKind.npc,
            sourceId: 'genlock',
            name: 'Genlock',
            cell: cell,
          ),
      ])!;

      const size = 8;
      const cells = size * size;
      HexCell cellOf(int i) => HexCell(i % size, i ~/ size);

      for (var i = 0; i < cells; i++) {
        for (var j = i + 1; j < cells; j++) {
          final (a, b) = (cellOf(i), cellOf(j));
          expect(map(a, b).checksum, isNot(map(b, a).checksum));
        }
      }
    });

    test('tells apart maps that took two new heroes in another order', () {
      var before = const BattleMap();
      for (var i = 0; i < 14; i++) {
        final a = before.placed(_hero('new1'))!;
        final b = before.placed(_hero('new2'))!;
        BattleMap after(List<BattleMapAction> actions) =>
            actions.fold(before, (map, action) => map.apply(action, by: _gm)!);

        expect(after([a, b]).checksum, isNot(after([b, a]).checksum));
        before = after([_hero('h$i')]);
      }
    });

    test('changes with a move and with Health', () {
      final map = _mapWith([
        AddBattleMapToken(
          tokenId: 'n1',
          kind: BattleMapTokenKind.npc,
          sourceId: 'genlock',
          name: 'Genlock',
          health: 10,
          maxHealth: 10,
        ),
      ]);

      for (final action in const [
        MoveBattleMapToken(tokenId: 'n1', to: HexCell(5, 5)),
        ChangeBattleMapTokenHealth(tokenId: 'n1', change: -1),
      ]) {
        expect(map.apply(action, by: _gm)!.checksum, isNot(map.checksum));
      }
    });
  });

  group('BattleMap sides', () {
    const hire = SetBattleMapTokenSide(
      tokenId: 'n1',
      side: BattleMapSide.players,
    );
    const betray = SetBattleMapTokenSide(
      tokenId: 'alistair',
      side: BattleMapSide.enemies,
    );
    BattleMapSide sideOf(BattleMap map, String id) => map.tokenById(id)!.side;
    final before = _mapWith([_hero('alistair'), _npc('n1'), _npc('n2')]);

    test('are the heroes and the NPCs, until the game master changes them', () {
      expect(
        [for (final token in before.tokens) token.side],
        [BattleMapSide.players, BattleMapSide.enemies, BattleMapSide.enemies],
      );
      final after = [
        hire,
        betray,
      ].fold(before, (map, action) => map.apply(action, by: _gm)!);
      // Each copy on its own.
      expect(
        [for (final token in after.tokens) token.side],
        [BattleMapSide.enemies, BattleMapSide.players, BattleMapSide.enemies],
      );
      expect(after, isNot(before));
      expect(after.checksum, isNot(before.checksum));

      expect(after.apply(hire, by: _gm), isNull);
      final back = after.apply(
        const SetBattleMapTokenSide(tokenId: 'n1', side: BattleMapSide.enemies),
        by: _gm,
      )!;
      expect(back.tokenById('n1'), before.tokenById('n1'));
    });

    test('are not for a player to change, not even their own', () {
      expect(before.apply(betray, by: _alistair), isNull);
      expect(before.apply(hire, by: _alistair), isNull);
    });

    test('stay after a move, a step back and the end of the fight', () {
      var map = before;
      void perform(BattleMapAction action) => map = map.apply(action, by: _gm)!;

      for (final id in ['alistair', 'n1', 'n2']) {
        perform(
          RollInitiative(
            encounterId: 'f1',
            tokenId: id,
            roll: InitiativeRoll(dice: const [3, 3, 3], modifier: 0),
          ),
        );
      }
      perform(const BeginEncounter());
      perform(const EndTurn(1));
      perform(hire);
      perform(const MoveBattleMapToken(tokenId: 'n1', to: HexCell(5, 5)));
      perform(StepTurnBack(map.encounter!.turn));
      expect(sideOf(map, 'n1'), BattleMapSide.players);
      perform(const EndEncounter());
      expect(sideOf(map, 'n1'), BattleMapSide.players);
    });

    test('are those by default for a token removed and added again', () {
      final map = [
        hire,
        betray,
        const RemoveBattleMapToken('n1'),
        const RemoveBattleMapToken('alistair'),
        _npc('n1'),
        _hero('alistair'),
      ].fold(before, (map, action) => map.apply(action, by: _gm)!);
      expect(sideOf(map, 'n1'), BattleMapSide.enemies);
      expect(sideOf(map, 'alistair'), BattleMapSide.players);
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
