//test/controllers/battle_map_sharing_test.dart

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/repositories/battle_map_exchange.dart';

import '../repositories/fake_battle_map_table.dart';

const _gm = BattleMapActor.gameMaster();

typedef _Device = ({BattleMapController map, FakeBattleMapExchange exchange});

AddBattleMapToken _hero(String id) => AddBattleMapToken(
  tokenId: id,
  kind: BattleMapTokenKind.hero,
  sourceId: id,
  name: id,
);

AddBattleMapToken _npc(String id) => AddBattleMapToken(
  tokenId: id,
  kind: BattleMapTokenKind.npc,
  sourceId: 'genlock',
  name: 'Genlock',
  health: 20,
  maxHealth: 20,
);

RollInitiative _initiative(String id, int modifier) => RollInitiative(
  tokenId: id,
  roll: InitiativeRoll(dice: const [3, 3, 3], modifier: modifier),
);

MoveBattleMapToken _move(String id, int column, int row) =>
    MoveBattleMapToken(tokenId: id, to: HexCell(column, row));

void main() {
  late FakeBattleMapTable table;

  setUp(() => table = FakeBattleMapTable());

  // testWidgets, for its clock: the devices wait for each other's answers.
  Future<_Device> join(
    WidgetTester tester,
    String id, {
    List<BattleMapAction> before = const [],
  }) async {
    final map = BattleMapController();
    addTearDown(map.dispose);
    for (final action in before) {
      map.perform(action, by: _gm);
    }
    await tester.pump();

    final exchange = table.join(id);
    map.connect(exchange);
    await tester.pump();
    return (map: map, exchange: exchange);
  }

  HexCell? cellOf(_Device device, String id) =>
      device.map.map.tokenById(id)?.cell;

  void expectSame(List<_Device> devices) {
    for (final device in devices) {
      expect(device.map.map, devices.first.map.map);
    }
  }

  group('BattleMapController at a table', () {
    testWidgets('brings every action to the others in one message', (
      tester,
    ) async {
      final a = await join(tester, 'a');
      final b = await join(tester, 'b');
      table.sent.clear();

      a.map.perform(_hero('alistair'), by: _gm);
      await tester.pump();
      a.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();

      expect(cellOf(b, 'alistair'), const HexCell(9, 9));
      expect(table.sent, hasLength(2));
      expectSame([a, b]);
    });

    testWidgets('shows a move at once and settles it when it comes back', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      a.exchange.hold();
      final settled = <bool>[];

      a.map.perform(
        _move('alistair', 9, 9),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();
      expect(cellOf(a, 'alistair'), const HexCell(9, 9));
      expect(settled, isEmpty);

      a.exchange.release();
      await tester.pump();
      expect(settled, [true]);
    });

    testWidgets('gives a hexagon to the first who went there', (tester) async {
      final a = await join(
        tester,
        'a',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      final b = await join(tester, 'b');
      final start = cellOf(b, 'morrigan')!;
      final settled = <String, bool>{};

      a.exchange.hold();
      b.exchange.hold();
      a.map.perform(
        _move('alistair', 9, 9),
        by: _gm,
        onSettled: (isMoved, _) => settled['a'] = isMoved,
      );
      await tester.pump();
      b.map.perform(
        _move('morrigan', 9, 9),
        by: _gm,
        onSettled: (isMoved, _) => settled['b'] = isMoved,
      );
      final step = b.map.lastStep;
      await tester.pump();
      expect(cellOf(b, 'morrigan'), const HexCell(9, 9));

      a.exchange.release();
      b.exchange.release();
      await tester.pump();

      expect(settled, {'a': true, 'b': false});
      expect(cellOf(b, 'alistair'), const HexCell(9, 9));
      expect(cellOf(b, 'morrigan'), start);
      expect(b.map.isUndone(step), isTrue);
      expectSame([a, b]);
    });

    testWidgets('puts two who come at once side by side', (tester) async {
      final a = await join(tester, 'a');
      final b = await join(tester, 'b');

      a.exchange.hold();
      b.exchange.hold();
      a.map.perform(_hero('alistair'), by: _gm);
      await tester.pump();
      b.map.perform(_hero('morrigan'), by: _gm);
      await tester.pump();
      expect(cellOf(a, 'alistair'), cellOf(b, 'morrigan'));

      a.exchange.release();
      b.exchange.release();
      await tester.pump();

      expect(cellOf(a, 'alistair')!.distanceTo(cellOf(a, 'morrigan')!), 1);
      expect(a.map.map.heroToken('morrigan')!.number, 2);
      expectSame([a, b]);
    });

    testWidgets('takes back an action that could not be sent', (tester) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      final start = cellOf(a, 'alistair');
      final settled = <bool>[];

      a.exchange.isBroken = true;
      a.map.perform(
        _move('alistair', 9, 9),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();

      expect(settled, [false]);
      expect(cellOf(a, 'alistair'), start);
    });

    for (final (how, losesEvent) in [
      ('comes later', false),
      ('is on the map of another device', true),
    ]) {
      testWidgets('takes an action for sent after all when it $how', (
        tester,
      ) async {
        final a = await join(tester, 'a', before: [_hero('alistair')]);
        final b = await join(tester, 'b');
        final settled = <bool>[];

        a.exchange
          ..losesAnswers = true
          ..losesEvents = losesEvent
          ..hold();
        a.map.perform(
          _move('alistair', 9, 9),
          by: _gm,
          onSettled: (stands, _) => settled.add(stands),
        );
        final step = a.map.lastStep;
        await tester.pump();
        expect(settled, [false]);
        expect(a.map.isUndone(step), isTrue);

        a.exchange
          ..losesAnswers = false
          ..release()
          ..comeBack();
        await tester.pump(const Duration(seconds: 10));

        expect(settled, [false, true]);
        expect(a.map.isUndone(step), isFalse);
        expect(cellOf(a, 'alistair'), const HexCell(9, 9));
        expectSame([a, b]);
      });
    }

    testWidgets('does not apply what is brought again to one who has come '
        'with a map in between', (tester) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      final b = await join(tester, 'b');
      a.map.perform(const RemoveBattleMapToken('alistair'), by: _gm);
      await tester.pump();
      final removal = table.sent.last;

      final c = await join(tester, 'c', before: [_hero('alistair')]);
      await tester.pump(const Duration(seconds: 10));
      for (final device in [a, b, c]) {
        device.exchange.repeat(removal);
      }
      await tester.pump();

      expect(cellOf(c, 'alistair'), isNotNull);
      expectSame([a, b, c]);
    });

    testWidgets('an undo of a move that could not be sent leaves what others '
        'did', (tester) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      final b = await join(tester, 'b');
      final start = cellOf(gm, 'morrigan');

      gm.exchange.isBroken = true;
      gm.map.perform(_move('morrigan', 5, 5), by: _gm);
      // The network is back before the undo goes.
      gm.exchange.isBroken = false;
      expect(gm.map.undo(by: _gm), isTrue);
      b.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump(const Duration(seconds: 1));

      expect(cellOf(gm, 'alistair'), const HexCell(9, 9));
      expect(cellOf(gm, 'morrigan'), start);
      expectSame([gm, b]);
    });

    testWidgets('shows what others did after an undo of a move that was '
        'refused, though the answer was lost', (tester) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      final b = await join(tester, 'b');

      gm.exchange
        ..hold()
        ..losesAnswers = true
        ..answerTimeout = const Duration(seconds: 1);
      b.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();
      gm.map.perform(_move('morrigan', 9, 9), by: _gm);
      expect(gm.map.undo(by: _gm), isTrue);
      gm.exchange.release();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(cellOf(gm, 'alistair'), const HexCell(9, 9));
      expectSame([gm, b]);
    });

    testWidgets('undoes the same everywhere when a map is brought to the empty '
        'table meanwhile', (tester) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final gm = await join(tester, 'gm');
      gm.map.perform(const RemoveBattleMapToken('n1'), by: _gm);
      await tester.pump();

      gm.exchange.hold();
      final c = await join(tester, 'c', before: [_npc('n2')]);
      await tester.pump(const Duration(seconds: 10));
      expect(gm.map.undo(by: _gm), isTrue);
      await tester.pump();
      gm.exchange.release();
      await tester.pump();

      expect(cellOf(c, 'n1'), isNotNull);
      expectSame([a, gm, c]);
    });

    // The first by id answers: the one whose map wins, or the one that takes it.
    for (final (asked, ids) in [
      ('the winner', ['a', 'b', 'c']),
      ('the one that took its map', ['c', 'a', 'b']),
    ]) {
      testWidgets('does not tell that a hit stands which is not on the map the '
          'table goes on with, asked $asked first', (tester) async {
        final a = await join(tester, ids[0], before: [_npc('n1')]);
        final b = await join(tester, ids[1]);
        final c = await join(tester, ids[2]);
        ChangeBattleMapTokenHealth hit(int damage) =>
            ChangeBattleMapTokenHealth(tokenId: 'n1', change: -damage);
        final settled = <bool>[];

        b.exchange.losesEvents = true;
        c.exchange.losesEvents = true;
        for (var i = 0; i < 3; i++) {
          a.map.perform(hit(1), by: _gm);
          await tester.pump();
        }
        // Only b hears of the hit of c, and c does not know that it came.
        b.exchange.losesEvents = false;
        a.exchange.losesEvents = true;
        c.exchange.losesAnswers = true;
        c.map.perform(
          hit(10),
          by: _gm,
          onSettled: (stands, _) => settled.add(stands),
        );
        final step = c.map.lastStep;
        await tester.pump();
        c.exchange.losesAnswers = false;

        a.exchange.comeBack();
        await tester.pump(const Duration(seconds: 20));
        c.exchange.comeBack();
        await tester.pump(const Duration(seconds: 20));

        expectSame([a, b, c]);
        expect(c.map.map.tokenById('n1')!.health, 17);
        expect(settled, [false]);
        expect(c.map.isUndone(step), isTrue);
      });
    }

    testWidgets('tells the outcome after all when the device that was asked '
        'did not know it', (tester) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      final c = await join(tester, 'c');
      final settled = <bool>[];

      // Only a hears of the hit, and nobody hears a.
      b.exchange.losesEvents = true;
      c.exchange.losesEvents = true;
      b.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();
      a.exchange.isBroken = true;
      c.exchange.losesEvents = false;
      b.exchange.comeBack();
      await tester.pump(const Duration(seconds: 20));
      expect(settled, [false]);

      a.exchange
        ..isBroken = false
        ..comeBack();
      await tester.pump(const Duration(seconds: 20));
      b.exchange.comeBack();
      await tester.pump(const Duration(seconds: 20));

      expect(settled, [false, true]);
      expect(b.map.map.tokenById('n1')!.health, 15);
      expectSame([a, b, c]);
    });

    testWidgets('applies an event brought twice once', (tester) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');

      a.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
        by: _gm,
      );
      await tester.pump();
      b.exchange.repeat(table.sent.last);
      await tester.pump();

      expect(b.map.map.tokenById('n1')!.health, 15);
    });
  });

  group('BattleMapController coming to a table', () {
    testWidgets('takes the map of the table, in place of its own', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      final b = await join(tester, 'b', before: [_hero('morrigan')]);

      expect(b.map.map.tokens.single.id, 'alistair');
      expect(b.map.canUndo, isFalse);
      expectSame([a, b]);
    });

    testWidgets('gives its own map to an empty table', (tester) async {
      final a = await join(tester, 'a');
      final gm = await join(tester, 'gm', before: [_npc('n1'), _npc('n2')]);

      expect(a.map.map.tokens, hasLength(2));
      expect(gm.map.map.tokens, hasLength(2));
      expectSame([a, gm]);

      // The two go on without another question.
      table.sent.clear();
      a.map.perform(_hero('alistair'), by: _gm);
      await tester.pump();
      gm.map.perform(_move('n1', 9, 9), by: _gm);
      await tester.pump();
      expect(table.sent, hasLength(2));
      expectSame([a, gm]);
    });

    testWidgets('keeps what happens while the map is on its way', (
      tester,
    ) async {
      final a = await join(
        tester,
        'a',
        before: [_hero('alistair'), _npc('n1')],
      );
      final map = BattleMapController();
      addTearDown(map.dispose);
      final b = (map: map, exchange: table.join('b'));
      a.exchange.hold();
      map.connect(b.exchange);
      await tester.pump();
      final settled = <bool>[];

      // Before the answer to the request, which waits at [a].
      map.perform(
        _hero('morrigan'),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      a.map.perform(_move('n1', 9, 9), by: _gm);
      await tester.pump();
      expect(settled, isEmpty);

      a.exchange.release();
      await tester.pump();

      expect(settled, [true]);
      expect(cellOf(b, 'n1'), const HexCell(9, 9));
      expect(cellOf(b, 'morrigan'), isNotNull);
      expect(b.map.map.tokens, hasLength(3));
      expectSame([a, b]);
    });

    testWidgets('hears the next device when the first one is silent', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      final b = await join(tester, 'b');
      a.exchange.losesEvents = true;
      final c = await join(tester, 'c');
      expect(c.map.map.tokens, isEmpty);

      await tester.pump(BattleMapController.answerDelay);
      await tester.pump();

      expectSame([b, c]);
      expect(c.map.map.tokens, hasLength(1));
    });

    testWidgets('only the first device answers when it can', (tester) async {
      await join(tester, 'a', before: [_hero('alistair')]);
      await join(tester, 'b');
      table.sent.clear();
      await join(tester, 'c');
      await tester.pump(BattleMapController.answerDelay * 3);

      expect(table.sent, [isA<BattleMapRequested>(), isA<BattleMapAnswered>()]);
    });

    testWidgets('goes on with its own map when nobody answers', (tester) async {
      table.join('silent');
      final b = await join(tester, 'b', before: [_hero('alistair')]);
      final settled = <bool>[];
      b.map.perform(
        _move('alistair', 9, 9),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );

      for (var i = 0; i < BattleMapController.maxRequests; i++) {
        await tester.pump(
          BattleMapController.answerDelay + BattleMapController.answerTimeout,
        );
      }
      await tester.pump(const Duration(minutes: 1));

      expect(settled, [true]);
      expect(cellOf(b, 'alistair'), const HexCell(9, 9));
      expect(
        table.sent.whereType<BattleMapRequested>(),
        hasLength(BattleMapController.maxRequests),
      );
    });

    testWidgets('keeps the map after leaving the table', (tester) async {
      await join(tester, 'a', before: [_hero('alistair')]);
      final b = await join(tester, 'b');

      b.map.connect(FakeBattleMapTable().join('b'));
      b.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();

      expect(cellOf(b, 'alistair'), const HexCell(9, 9));
    });
  });

  group('BattleMapController that does not see the others', () {
    for (final before in [
      <BattleMapAction>[],
      [_hero('alistair'), _move('alistair', 3, 3)],
    ]) {
      for (final isMutual in [false, true]) {
        testWidgets('takes the map of the table in place of its '
            '${before.length} actions, ${isMutual ? 'unseen' : 'seen'} by it', (
          tester,
        ) async {
          final gm = await join(
            tester,
            'gm',
            before: [_hero('alistair'), _hero('morrigan')],
          );
          await tester.pump(const Duration(seconds: 10));
          if (isMutual) gm.exchange.unseenIds.add('aria');
          final map = gm.map.map;

          final aria = BattleMapController();
          addTearDown(aria.dispose);
          for (final action in before) {
            aria.perform(action, by: _gm);
          }
          aria.connect(table.join('aria')..unseenIds.add('gm'));
          await tester.pump();
          await tester.pump();
          await tester.pump();

          expect(aria.map, map);
          expect(gm.map.map, map);
        });
      }
    }

    testWidgets('takes the map of the one who came first when both come at '
        'once', (tester) async {
      final gm = BattleMapController();
      final aria = BattleMapController();
      addTearDown(gm.dispose);
      addTearDown(aria.dispose);
      gm.perform(_hero('alistair'), by: _gm);
      aria
        ..perform(_hero('alistair'), by: _gm)
        ..perform(_move('alistair', 3, 3), by: _gm);
      final map = gm.map;

      final gmExchange = table.join('gm')..unseenIds.add('aria');
      final ariaExchange = table.join('aria')..unseenIds.add('gm');
      gm.connect(gmExchange);
      aria.connect(ariaExchange);
      await tester.pump(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 30));

      expect(gm.map, map);
      expect(aria.map, map);
    });

    testWidgets('agrees with two more on a slow network', (tester) async {
      for (var seed = 0; seed < 25; seed++) {
        final random = Random(seed);
        final table = FakeBattleMapTable();
        final ids = ['gm', 'aria', 'bela']..shuffle(random);
        final maps = [for (final _ in ids) BattleMapController()];
        maps.first.perform(_hero('alistair'), by: _gm);
        for (final (index, id) in ids.indexed) {
          maps[index].connect(
            table.join(id)
              ..delay = Duration(milliseconds: 1000 + random.nextInt(800))
              ..unseenIds.addAll(ids.where((other) => other != id)),
          );
          await tester.pump(Duration(milliseconds: random.nextInt(5000)));
        }
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(seconds: 1));
        }

        for (final map in maps) {
          expect(map.map.tokens, hasLength(1), reason: 'seed $seed');
        }
        expect(table.sent.length, lessThan(60), reason: 'seed $seed');
        for (final map in maps) {
          map.dispose();
        }
        await tester.pump(const Duration(minutes: 5));
      }
    });

    testWidgets('takes the map of the table from a late answer', (
      tester,
    ) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      await tester.pump(const Duration(seconds: 10));
      final map = gm.map.map;
      gm.exchange.delay = const Duration(seconds: 7);

      final aria = BattleMapController();
      addTearDown(aria.dispose);
      aria
        ..perform(_hero('alistair'), by: _gm)
        ..perform(_move('alistair', 3, 3), by: _gm)
        ..connect(table.join('aria')..unseenIds.add('gm'));
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(aria.map, map);
      expect(gm.map.map, map);
    });
  });

  group('BattleMapController on a slow network', () {
    for (final seconds in [6, 20]) {
      testWidgets('takes the map of the table when it is back, though every '
          'answer takes $seconds seconds', (tester) async {
        final gm = await join(
          tester,
          'gm',
          before: [_hero('alistair'), _hero('morrigan')],
        );
        final aria = await join(tester, 'aria');
        aria.map.connect(LocalBattleMapExchange());
        aria.map.perform(_move('alistair', 3, 3), by: _gm);
        gm.map.perform(_move('morrigan', 12, 4), by: _gm);
        await tester.pump();

        gm.exchange.delay = Duration(seconds: seconds);
        aria.map.connect(table.join('aria'));
        for (var i = 0; i < 300; i++) {
          await tester.pump(const Duration(seconds: 1));
        }

        expect(cellOf(gm, 'alistair'), isNot(const HexCell(3, 3)));
        expect(cellOf(gm, 'morrigan'), const HexCell(12, 4));
        expect(aria.map.map, gm.map.map);
      });
    }
  });

  group('BattleMapController that missed something', () {
    testWidgets('asks for the map after a gap', (tester) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      final b = await join(tester, 'b');
      b.exchange.losesEvents = true;
      a.map.perform(_move('alistair', 9, 9), by: _gm);
      final settled = <bool>[];
      b.map.perform(
        _npc('n1'),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();

      b.exchange.comeBack();
      await tester.pump();

      expect(settled, [true]);
      expect(cellOf(b, 'alistair'), const HexCell(9, 9));
      expect(cellOf(b, 'n1'), isNotNull);
      expectSame([a, b]);
    });

    testWidgets('the first device asks after a gap too', (tester) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      final b = await join(tester, 'b');
      a.exchange.losesEvents = true;
      b.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();

      a.exchange.comeBack();
      await tester.pump();

      expect(cellOf(a, 'alistair'), const HexCell(9, 9));
      expectSame([a, b]);
    });

    testWidgets('settles its actions when it is alone after a gap', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_hero('alistair')]);
      a.exchange.losesEvents = true;
      final settled = <bool>[];
      a.map.perform(
        _move('alistair', 9, 9),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();

      a.exchange.comeBack();
      await tester.pump();

      expect(settled, [true]);
      expect(cellOf(a, 'alistair'), const HexCell(9, 9));
    });

    // One lost event with no sign of it, whoever acts next.
    for (final (loser, actor) in [
      ('a', 'a'),
      ('a', 'b'),
      ('b', 'a'),
      ('b', 'b'),
    ]) {
      testWidgets('$loser comes together with the table once $actor acts', (
        tester,
      ) async {
        final devices = {
          'a': await join(tester, 'a', before: [_hero('alistair'), _npc('n1')]),
          'b': await join(tester, 'b'),
        };
        final lost = devices[loser]!;
        final other = devices[loser == 'a' ? 'b' : 'a']!;

        lost.exchange.losesEvents = true;
        other.map.perform(_move('n1', 9, 9), by: _gm);
        await tester.pump();
        lost.exchange.losesEvents = false;

        // One event both have, then one that tells what the sender saw.
        for (final row in [1, 2, 3]) {
          devices[actor]!.map.perform(_move('alistair', 12, row), by: _gm);
          await tester.pump();
        }
        await tester.pump();

        expectSame([lost, other]);
        expect(cellOf(lost, 'alistair'), const HexCell(12, 3));
      });
    }

    testWidgets('two devices that got two moves in another order agree', (
      tester,
    ) async {
      final a = await join(
        tester,
        'a',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      final b = await join(tester, 'b');
      a.exchange.hold();
      b.exchange.hold();
      a.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();
      b.map.perform(_move('morrigan', 9, 9), by: _gm);
      await tester.pump();
      a.exchange.release();
      b.exchange.release(inOrder: (events) => events.reversed.toList());
      await tester.pump();
      expect(a.map.map, isNot(b.map.map));

      a.map.perform(_move('alistair', 12, 1), by: _gm);
      await tester.pump();
      b.map.perform(_move('morrigan', 14, 1), by: _gm);
      await tester.pump();
      await tester.pump();

      expectSame([a, b]);
    });
  });

  group('BattleMapController with nobody sure of the map', () {
    // The second one hears the request of the first one, or comes just after.
    for (final hears in [true, false]) {
      testWidgets('two who come at once take the map one of them set up, '
          '${hears ? 'at once' : 'after another request'}', (tester) async {
        final a = (map: BattleMapController(), exchange: table.join('a'));
        final gm = (map: BattleMapController(), exchange: table.join('gm'));
        addTearDown(a.map.dispose);
        addTearDown(gm.map.dispose);
        gm.map
          ..perform(_npc('n1'), by: _gm)
          ..perform(_npc('n2'), by: _gm);

        if (hears) {
          a.exchange.hold();
          gm.exchange.hold();
        }
        a.map.connect(a.exchange);
        gm.map.connect(gm.exchange);
        a.exchange.release();
        gm.exchange.release();
        await tester.pump();
        if (!hears) {
          await tester.pump(
            BattleMapController.answerDelay + BattleMapController.answerTimeout,
          );
          await tester.pump();
        }

        expect(a.map.map.tokens, hasLength(2));
        expectSame([a, gm]);

        gm.map.perform(_move('n1', 9, 9), by: _gm);
        await tester.pump();
        expect(cellOf(a, 'n1'), const HexCell(9, 9));
        expectSame([a, gm]);
      });
    }

    testWidgets('a map that was set up goes before an empty one with more '
        'changes', (tester) async {
      final a = (map: BattleMapController(), exchange: table.join('a'));
      final gm = (map: BattleMapController(), exchange: table.join('gm'));
      addTearDown(a.map.dispose);
      addTearDown(gm.map.dispose);
      a.map.perform(_hero('alistair'), by: _gm);
      for (var row = 1; row < 6; row++) {
        a.map.perform(_move('alistair', 9, row), by: _gm);
      }
      a.map.perform(const ClearBattleMap(), by: _gm);
      gm.map.perform(_npc('n1'), by: _gm);

      a.exchange.hold();
      gm.exchange.hold();
      a.map.connect(a.exchange);
      gm.map.connect(gm.exchange);
      a.exchange.release();
      gm.exchange.release();
      await tester.pump();

      expect(gm.map.map.tokens.single.id, 'n1');
      expectSame([a, gm]);
    });

    testWidgets('a map that was set up reaches those who asked before it '
        'came', (tester) async {
      // Alone, and cleared again.
      final a = BattleMapController()
        ..perform(_hero('alistair'), by: _gm)
        ..perform(_move('alistair', 9, 1), by: _gm)
        ..perform(_move('alistair', 9, 2), by: _gm)
        ..perform(const ClearBattleMap(), by: _gm);
      final b = BattleMapController();
      final c = BattleMapController()
        ..perform(_npc('n1'), by: _gm)
        ..perform(_npc('n2'), by: _gm);
      final maps = [a, b, c];
      final exchanges = [
        for (final id in ['a', 'b', 'c']) table.join(id),
      ];
      for (final (index, map) in maps.indexed) {
        addTearDown(map.dispose);
        exchanges[index].hold();
        // The third one does not hear the first two requests.
        if (index == 2) exchanges[2].release(inOrder: (_) => []);
        map.connect(exchanges[index]);
        await tester.pump();
      }
      for (final exchange in exchanges) {
        exchange.release();
      }
      await tester.pump(const Duration(seconds: 30));
      await tester.pump();

      for (final map in maps) {
        expect(map.map.tokens, hasLength(2));
        expect(map.map, c.map);
      }

      c.perform(_move('n1', 9, 9), by: _gm);
      await tester.pump();
      expect(a.map.tokenById('n1')!.cell, const HexCell(9, 9));
      expect(b.map, a.map);
      expect(c.map, a.map);
    });

    // The device with the battle hears of the others late, or misses that they
    // came.
    for (final isLost in [true, false]) {
      testWidgets('two who come while the battle is silent do not replace it, '
          '${isLost ? 'lost' : 'late'}', (tester) async {
        final a = await join(tester, 'a', before: [_hero('x'), _npc('n1')]);
        isLost ? a.exchange.losesEvents = true : a.exchange.hold();

        final b = BattleMapController();
        // More changes than the battle has.
        final c = BattleMapController()..perform(_hero('stale'), by: _gm);
        for (var i = 0; i < 20; i++) {
          c.perform(_move('stale', 9, i % 2), by: _gm);
        }
        final exchanges = [table.join('b')..hold(), table.join('c')..hold()];
        for (final (index, map) in [b, c].indexed) {
          addTearDown(map.dispose);
          map.connect(exchanges[index]);
        }
        for (final exchange in exchanges) {
          exchange.release();
        }
        await tester.pump(const Duration(milliseconds: 5900));
        a.exchange
          ..losesEvents = false
          ..release();
        await tester.pump(const Duration(seconds: 30));
        await tester.pump();

        expect(a.map.map.tokens.map((t) => t.id), ['x', 'n1']);
        expect(a.map.canUndo, isTrue);
        expect(b.map, a.map.map);
        expect(c.map, a.map.map);
      });
    }

    // Those who come have maps of their own, and the network is slow.
    for (var seed = 0; seed < 100; seed++) {
      testWidgets('nobody who comes replaces the battle, $seed', (
        tester,
      ) async {
        final random = Random(seed);
        final a = await join(tester, 'm', before: [_hero('x'), _npc('n1')]);
        final all = [a];
        for (final id in (['a', 'k', 'z']..shuffle(random)).take(2)) {
          final map = BattleMapController();
          addTearDown(map.dispose);
          if (random.nextBool()) {
            map.perform(_hero('own-$id'), by: _gm);
            for (var i = random.nextInt(9); i > 0; i--) {
              map.perform(_move('own-$id', 9, i), by: _gm);
            }
          }
          if (random.nextBool()) a.exchange.hold();
          final device = (map: map, exchange: table.join(id)..hold());
          all.add(device);
          map.connect(device.exchange);
          if (random.nextBool()) device.exchange.release();
          await tester.pump(Duration(milliseconds: random.nextInt(9000)));
        }
        for (final device in all) {
          device.exchange.release();
          await tester.pump(Duration(milliseconds: random.nextInt(3000)));
        }
        await tester.pump(const Duration(minutes: 1));
        for (var round = 0; round < 2; round++) {
          for (final (index, device) in all.indexed) {
            device.map.perform(_move('n1', 12 + index, round), by: _gm);
            await tester.pump(const Duration(seconds: 20));
          }
        }

        expect(a.map.map.tokens.map((t) => t.id).toSet(), {'x', 'n1'});
        expectSame(all);
      });
    }

    // Longer than the devices that come wait for an answer.
    const silence = Duration(seconds: 20);

    for (final hasGap in [true, false]) {
      testWidgets('a short battle comes back though others acted without it, '
          '${hasGap ? 'after a gap' : 'without a gap'}', (tester) async {
        final a = await join(tester, 'a', before: [_hero('x'), _npc('n1')]);
        a.exchange.losesEvents = true;
        final b = await join(tester, 'b', before: [_npc('stale')]);
        final c = await join(tester, 'c');
        await tester.pump(silence);
        for (var row = 0; row < 5; row++) {
          b.map.perform(_move('stale', 9, row), by: _gm);
          await tester.pump();
        }
        expectSame([b, c]);

        a.exchange.losesEvents = false;
        if (hasGap) {
          a.exchange.comeBack();
        } else {
          c.map.perform(_hero('late'), by: _gm);
          await tester.pump();
          // The one before was the first event the two have in common.
          a.map.perform(_move('x', 12, 12), by: _gm);
        }
        await tester.pump(silence);

        expect(a.map.map.tokens.map((t) => t.id), containsAll(['x', 'n1']));
        expect(a.map.map.tokenById('stale'), isNull);
        expectSame([a, b, c]);
      });
    }

    // The empty table was used before or not, and hears late what was done
    // meanwhile or never.
    for (final (wasUsed, isLost) in [
      (true, true),
      (true, false),
      (false, true),
      (false, false),
    ]) {
      testWidgets('an empty table that was silent takes the map all the same, '
          '${wasUsed ? 'cleared' : 'new'}, ${isLost ? 'lost' : 'late'}', (
        tester,
      ) async {
        final a = await join(tester, 'a');
        if (wasUsed) {
          a.map
            ..perform(_hero('old'), by: _gm)
            ..perform(const ClearBattleMap(), by: _gm);
          await tester.pump();
        }
        isLost ? a.exchange.losesEvents = true : a.exchange.hold();
        final gm = await join(tester, 'gm', before: [_npc('n1'), _npc('n2')]);
        await tester.pump(silence);
        gm.map.perform(_npc('n3'), by: _gm);
        await tester.pump();

        a.exchange
          ..losesEvents = false
          ..release();
        a.map.perform(_hero('alistair'), by: _gm);
        await tester.pump(silence);

        expect(gm.map.map.tokens.map((t) => t.id).toSet(), {
          'n1',
          'n2',
          'n3',
          'alistair',
        });
        expectSame([a, gm]);
      });
    }

    testWidgets('an old map of one that saw nobody does not replace the '
        'battle', (tester) async {
      final a = await join(tester, 'a', before: [_hero('x'), _npc('n1')]);
      a.map.perform(_move('x', 9, 9), by: _gm);
      await tester.pump();
      a.exchange.losesEvents = true;

      final b = (map: BattleMapController(), exchange: table.join('b'));
      addTearDown(b.map.dispose);
      b.map.perform(_hero('stale'), by: _gm);
      for (var i = 0; i < 20; i++) {
        b.map.perform(_move('stale', 9, i % 2), by: _gm);
      }
      b.exchange.unseenIds.add('a');
      b.map.connect(b.exchange);
      await tester.pump();
      b.exchange.unseenIds.clear();
      a.exchange.comeBack();
      await tester.pump(silence);
      a.map.perform(_move('x', 12, 12), by: _gm);
      await tester.pump(silence);

      expect(a.map.map.tokens.map((t) => t.id), ['x', 'n1']);
      expectSame([a, b]);
    });

    testWidgets('a long battle is not replaced by an old map of one that was '
        'silent when it began', (tester) async {
      final x = await join(tester, 'x', before: [_hero('old')]);
      x.exchange.losesEvents = true;
      final gm = await join(tester, 'gm', before: [_npc('n1')]);
      await tester.pump(silence);
      for (var i = 0; i < BattleMapController.maxGuessRevision; i++) {
        gm.map.perform(_move('n1', 9, i % 9), by: _gm);
        await tester.pump();
      }

      x.exchange.comeBack();
      await tester.pump(silence);

      expect(x.map.map.tokens.single.id, 'n1');
      expectSame([x, gm]);
    });

    testWidgets('an empty table that was silent takes a long battle too', (
      tester,
    ) async {
      final a = await join(tester, 'a');
      a.map.perform(_hero('old'), by: _gm);
      for (var i = 0; i < 2 * BattleMapController.maxGuessRevision; i++) {
        a.map.perform(_move('old', 9, i % 9), by: _gm);
      }
      a.map.perform(const ClearBattleMap(), by: _gm);
      await tester.pump();
      a.exchange.losesEvents = true;
      final gm = await join(tester, 'gm', before: [_npc('n1')]);
      await tester.pump(silence);
      for (var i = 0; i < BattleMapController.maxGuessRevision; i++) {
        gm.map.perform(_move('n1', 9, i % 9), by: _gm);
        await tester.pump();
      }

      a.exchange.comeBack();
      await tester.pump(silence);

      expect(a.map.map.tokens.single.id, 'n1');
      expectSame([a, gm]);
    });

    testWidgets('one who comes to a guess knows that it is, though the silent '
        'device is not seen any more', (tester) async {
      final a = await join(tester, 'a', before: [_hero('x'), _npc('n1')]);
      a.exchange.losesEvents = true;
      final b = await join(tester, 'b', before: [_hero('stale')]);
      await tester.pump(silence);
      b.exchange.unseenIds.add('a');
      final d = (map: BattleMapController(), exchange: table.join('d'));
      addTearDown(d.map.dispose);
      d.exchange.unseenIds.add('a');
      d.map.connect(d.exchange);
      await tester.pump(silence);
      for (var row = 0; row < 5; row++) {
        d.map.perform(_move('stale', 9, row), by: _gm);
        await tester.pump();
      }

      b.exchange.unseenIds.clear();
      d.exchange.unseenIds.clear();
      a.exchange.comeBack();
      await tester.pump(silence);

      expect(a.map.map.tokens.map((t) => t.id), ['x', 'n1']);
      expectSame([a, b, d]);
    });

    testWidgets('an empty map of one that missed the battle does not open the '
        'table to another map', (tester) async {
      final a = await join(tester, 'a');
      final d = await join(tester, 'd');
      a.exchange.losesEvents = true;
      d.map
        ..perform(_hero('x'), by: _gm)
        ..perform(_npc('n1'), by: _gm);
      await tester.pump();
      a.exchange.losesEvents = false;

      final b = await join(tester, 'b', before: [_hero('stale')]);
      await tester.pump(silence);
      d.map.perform(_move('x', 9, 9), by: _gm);
      await tester.pump(silence);

      expect(d.map.map.tokens.map((t) => t.id), ['x', 'n1']);
      expectSame([a, b, d]);
    });

    testWidgets('one that has heard nothing but an answer offers its map', (
      tester,
    ) async {
      final a = await join(tester, 'a');
      final b = (map: BattleMapController(), exchange: table.join('b'));
      addTearDown(b.map.dispose);
      b.map.perform(_npc('n1'), by: _gm);
      b.exchange.losesEvents = true;
      b.map.connect(b.exchange);
      await tester.pump(silence);
      final d = await join(tester, 'd');
      await tester.pump(silence);

      b.exchange.losesEvents = false;
      b.exchange.repeat(table.sent.whereType<BattleMapAnswered>().last);
      await tester.pump(silence);

      expect(d.map.map.tokens.single.id, 'n1');
      expectSame([a, b, d]);
    });

    // The checksums of the tokens decide, so several of them.
    for (var column = 9; column < 15; column++) {
      testWidgets('two with as many changes come together after one action, '
          '$column', (tester) async {
        final a = await join(tester, 'a', before: [_hero('x'), _hero('y')]);
        final b = await join(tester, 'b');
        // Both to the same hexagon, in another order on each device.
        a.exchange.hold();
        b.exchange.hold();
        a.map.perform(_move('x', column, 9), by: _gm);
        b.map.perform(_move('y', column, 9), by: _gm);
        await tester.pump();
        a.exchange.release();
        b.exchange.release(inOrder: (events) => events.reversed.toList());
        await tester.pump();
        expect(a.map.map, isNot(b.map.map));

        a.map.perform(_hero('late'), by: _gm);
        await tester.pump(silence);

        expectSame([a, b]);
      });
    }

    testWidgets('a cleared table is not filled by one that missed it', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      a.exchange.losesEvents = true;
      b.map.perform(const ClearBattleMap(), by: _gm);
      await tester.pump();

      a.exchange.hold();
      b.exchange.hold();
      a.exchange.comeBack();
      b.exchange.comeBack();
      await tester.pump();
      a.exchange.release();
      b.exchange.release();
      await tester.pump();

      expect(a.map.map.tokens, isEmpty);
      expectSame([a, b]);
    });

    testWidgets('all take the map that has seen the most after an outage', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      final c = await join(tester, 'c');
      a.exchange.losesEvents = true;
      c.map.perform(_move('n1', 9, 9), by: _gm);
      await tester.pump();
      b.exchange.losesEvents = true;
      c.map.perform(_npc('n2'), by: _gm);
      await tester.pump();

      for (final device in [a, b, c]) {
        device.exchange.comeBack();
      }
      await tester.pump();

      expect(cellOf(a, 'n1'), const HexCell(9, 9));
      expect(a.map.map.tokens, hasLength(2));
      expectSame([a, b, c]);
    });

    testWidgets('one that is sure but missed more does not win', (
      tester,
    ) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      a.exchange.losesEvents = true;
      b.map.perform(_move('n1', 9, 9), by: _gm);
      await tester.pump();
      a.exchange.losesEvents = false;

      b.exchange.comeBack();
      await tester.pump();
      expect(cellOf(b, 'n1'), const HexCell(9, 9));

      a.exchange.comeBack();
      await tester.pump();
      expectSame([a, b]);
    });
  });

  group('BattleMapController after it took the map', () {
    testWidgets('does not apply what is brought again', (tester) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      a.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
        by: _gm,
      );
      await tester.pump();
      final hit = table.sent.last;
      b.map.perform(_move('n1', 9, 9), by: _gm);
      final move = b.map;
      b.exchange.losesEvents = true;
      move.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -2),
        by: _gm,
      );
      await tester.pump();
      final own = table.sent.last;
      b.exchange.comeBack();
      await tester.pump();

      b.exchange
        ..repeat(hit)
        ..repeat(own);
      await tester.pump();

      expect(b.map.map.tokenById('n1')!.health, 13);
      expectSame([a, b]);
    });

    // The hit comes to the other device before the request for the map, and is
    // sent before it or after it.
    for (final isBefore in [true, false]) {
      testWidgets('knows that a hit sent ${isBefore ? 'before' : 'after'} the '
          'request stood, though its old map refused it', (tester) async {
        final a = await join(tester, 'a', before: [_npc('n1')]);
        final b = await join(tester, 'b');
        final settled = <bool>[];
        void hit() => b.map.perform(
          const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
          by: _gm,
          onSettled: (stands, _) => settled.add(stands),
        );

        b.exchange.hold();
        a.map
          ..perform(
            const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -20),
            by: _gm,
          )
          ..perform(
            const SetBattleMapTokenHealth(
              tokenId: 'n1',
              health: 20,
              maxHealth: 20,
            ),
            by: _gm,
          );
        await tester.pump();
        a.exchange.hold();
        if (isBefore) hit();
        b.exchange.comeBack();
        await tester.pump();
        if (!isBefore) hit();
        final step = b.map.lastStep;
        await tester.pump();

        // [b] never gets the healing.
        b.exchange.release(
          inOrder: (events) => [
            for (final event in events)
              if (event case BattleMapActionSent(
                action: SetBattleMapTokenHealth(),
              ))
                ...[]
              else
                event,
          ],
        );
        await tester.pump();
        a.exchange.release(
          inOrder: (events) => isBefore ? events : events.reversed.toList(),
        );
        await tester.pump();

        expect(settled, [true]);
        expect(b.map.isUndone(step), isFalse);
        expect(b.map.map.tokenById('n1')!.health, 15);
        expectSame([a, b]);
      });
    }

    testWidgets('knows that its move was refused meanwhile', (tester) async {
      final a = await join(
        tester,
        'a',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      final b = await join(tester, 'b');
      final start = cellOf(b, 'morrigan');
      final settled = <bool>[];

      b.exchange.losesEvents = true;
      a.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();
      b.map.perform(
        _move('morrigan', 9, 9),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      final step = b.map.lastStep;
      await tester.pump();
      b.exchange.comeBack();
      await tester.pump();

      expect(settled, [false]);
      expect(b.map.isUndone(step), isTrue);
      expect(cellOf(b, 'morrigan'), start);
    });

    testWidgets('asks the table about a move that came back to a map with a '
        'gap', (tester) async {
      final a = await join(
        tester,
        'a',
        before: [_hero('alistair'), _hero('morrigan')],
      );
      final b = await join(tester, 'b');
      final settled = <bool>[];

      b.exchange.losesEvents = true;
      a.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();
      b.exchange
        ..losesEvents = false
        ..hold();
      b.map.perform(
        _move('morrigan', 9, 9),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();
      b.exchange.comeBack();
      await tester.pump();
      b.exchange.release();
      await tester.pump();

      expect(settled, [false]);
      expectSame([a, b]);
    });
  });

  testWidgets('an action stands though the device that answers only has it on '
      'the map it took', (tester) async {
    final c = await join(tester, 'c', before: [_npc('n1')]);
    final b = await join(tester, 'b');
    final settled = <bool>[];
    b.exchange.losesEvents = true;
    b.map.perform(
      const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
      by: _gm,
      onSettled: (stands, _) => settled.add(stands),
    );
    final step = b.map.lastStep;
    await tester.pump();
    final a = await join(tester, 'a');
    // [b] is before [c], and does not hear the request.
    await tester.pump(BattleMapController.answerDelay);
    await tester.pump();
    expectSame([a, c]);

    b.exchange.comeBack();
    await tester.pump();

    expect(settled, [true]);
    expect(b.map.isUndone(step), isFalse);
    expect(b.map.map.tokenById('n1')!.health, 15);
    expectSame([a, b, c]);
  });

  // The hit of another device, or of the one that asks.
  for (final hitter in ['a', 'b']) {
    testWidgets('a hit of $hitter that came after the request here and before '
        'it there counts once', (tester) async {
      final a = await join(tester, 'a', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      final settled = <bool>[];
      a.exchange.hold();
      b.exchange.hold();

      b.exchange.comeBack();
      await tester.pump();
      (hitter == 'a' ? a : b).map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();
      a.exchange.release(inOrder: (events) => events.reversed.toList());
      b.exchange.release();
      await tester.pump();

      expect(settled, [true]);
      expect(a.map.map.tokenById('n1')!.health, 15);
      expectSame([a, b]);

      for (final device in [a, b, a, b]) {
        device.map.perform(_move('n1', 9, device.map.lastStep % 20), by: _gm);
        await tester.pump();
      }
      expect(b.map.map.tokenById('n1')!.health, 15);
      expectSame([a, b]);
    });
  }

  testWidgets('an offered map keeps what the table did meanwhile', (
    tester,
  ) async {
    final a = await join(tester, 'a');
    final map = BattleMapController()..perform(_npc('n1'), by: _gm);
    addTearDown(map.dispose);
    final gm = (map: map, exchange: table.join('gm'));
    gm.exchange.hold();
    map.connect(gm.exchange);
    await tester.pump();
    // The answer waits at the game master.
    a.map.perform(_hero('alistair'), by: _gm);
    await tester.pump();
    gm.exchange.release(
      inOrder: (events) => events.whereType<BattleMapEvent>().take(2).toList(),
    );
    await tester.pump();
    gm.exchange.repeat(table.sent.whereType<BattleMapActionSent>().last);
    await tester.pump();

    expect(a.map.map.tokens.map((t) => t.id).toSet(), {'n1', 'alistair'});
    expectSame([a, gm]);
  });

  // Holds, losses, gaps and repeats at random. Whatever happened, the maps are
  // the same soon after the network is well.
  for (var seed = 0; seed < 60; seed++) {
    testWidgets('comes together after a bad network, $seed', (tester) async {
      final random = Random(seed);
      final settled = <int, List<bool>>{};
      final devices = [
        await join(
          tester,
          'a',
          before: [_hero('h0'), _hero('h1'), _npc('n0'), _npc('n1')],
        ),
        await join(tester, 'b'),
        await join(tester, 'c'),
      ];
      final offline = <_Device>{};
      final held = <_Device>{};
      var actions = 0;

      for (var i = 0; i < 80; i++) {
        final device = devices[random.nextInt(3)];
        final id = ['h0', 'h1', 'n0', 'n1'][random.nextInt(4)];
        switch (random.nextInt(12)) {
          case 0:
            if (offline.add(device)) device.exchange.losesEvents = true;
          case 1:
            if (offline.remove(device)) device.exchange.comeBack();
          case 2:
            if (held.add(device)) device.exchange.hold();
          case 3:
            if (held.remove(device)) device.exchange.release();
          case 4:
            await tester.pump(const Duration(seconds: 1));
          case 5 when table.sent.isNotEmpty:
            device.exchange.repeat(table.sent.last);
          case 6 when random.nextInt(3) == 0:
            device.map.undo(by: _gm);
          case 7:
            device.map.perform(
              ChangeBattleMapTokenHealth(tokenId: id, change: -1),
              by: _gm,
            );
          default:
            final action = actions++;
            final isSent = device.map.perform(
              _move(id, 8 + random.nextInt(4), random.nextInt(4)),
              by: _gm,
              onSettled: (stands, _) =>
                  settled.putIfAbsent(action, () => []).add(stands),
            );
            if (!isSent) settled[action] = [false];
        }
        if (random.nextBool()) await tester.pump();
      }

      for (final device in devices) {
        device.exchange.release();
        if (offline.contains(device)) device.exchange.comeBack();
      }
      await tester.pump(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      // The next actions tell what each device has.
      for (var round = 0; round < 3; round++) {
        for (final device in devices) {
          device.map.perform(
            _hero('late$round${devices.indexOf(device)}'),
            by: _gm,
          );
          await tester.pump(const Duration(seconds: 20));
        }
      }

      expectSame(devices);
      expect(settled.length, actions);
      // Twice only when it stands after all.
      for (final outcomes in settled.values) {
        expect(
          outcomes,
          anyOf([
            [true],
            [false],
            [false, true],
          ]),
        );
      }
    });
  }

  group('A fight at a table', () {
    // The game master and a hero, whose turn it is.
    Future<(_Device, _Device)> fight(WidgetTester tester) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _npc('n1')],
      );
      final b = await join(tester, 'b');
      b.map.perform(
        _initiative('alistair', 5),
        by: const BattleMapActor.hero('alistair'),
      );
      gm.map.perform(_initiative('n1', 2), by: _gm);
      await tester.pump();
      gm.map.perform(const BeginEncounter(), by: _gm);
      await tester.pump();
      return (gm, b);
    }

    testWidgets('has the same order and turn on every device', (tester) async {
      final (gm, b) = await fight(tester);
      expect(b.map.map.currentToken?.id, 'alistair');
      expectSame([gm, b]);

      // One who comes in the middle gets it too.
      expectSame([gm, await join(tester, 'c')]);
    });

    testWidgets('passes a turn once when two end it at the same time', (
      tester,
    ) async {
      final (gm, b) = await fight(tester);
      gm.exchange.hold();
      b.exchange.hold();
      final settled = <bool>[];
      final end = EndTurn(gm.map.map.encounter!.turn);

      b.map.perform(
        end,
        by: const BattleMapActor.hero('alistair'),
        onSettled: (stands, _) => settled.add(stands),
      );
      gm.map.perform(
        end,
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await tester.pump();
      gm.exchange.release();
      b.exchange.release();
      await tester.pump();

      expect(settled, unorderedEquals([true, false]));
      expect(gm.map.map.currentToken?.id, 'n1');
      expect(gm.map.map.encounter!.round, 1);
      expectSame([gm, b]);
    });

    testWidgets('goes on as it was when a move is undone', (tester) async {
      final (gm, b) = await fight(tester);
      final start = cellOf(gm, 'alistair');
      gm.map.perform(_move('alistair', 9, 9), by: _gm);
      gm.map.perform(EndTurn(gm.map.map.encounter!.turn), by: _gm);
      await tester.pump();

      expect(gm.map.undo(by: _gm), isTrue);
      await tester.pump();

      expect(cellOf(b, 'alistair'), start);
      expect(b.map.map.currentToken?.id, 'n1');
      expectSame([gm, b]);
    });

    testWidgets('gives a token back its place when its removal is undone', (
      tester,
    ) async {
      final (gm, b) = await fight(tester);
      gm.map.perform(const RemoveBattleMapToken('n1'), by: _gm);
      await tester.pump();
      expect(b.map.map.turnOrder, hasLength(1));

      gm.map.undo(by: _gm);
      await tester.pump();

      expect(b.map.map.turnOrder.map((one) => one.token.id), [
        'alistair',
        'n1',
      ]);
      expectSame([gm, b]);
    });
  });

  group('BattleMapController undo at a table', () {
    testWidgets('takes back an action of another device for all', (
      tester,
    ) async {
      final gm = await join(tester, 'gm', before: [_npc('n1')]);
      final b = await join(tester, 'b');
      b.map.perform(
        const ChangeBattleMapTokenHealth(tokenId: 'n1', change: -5),
        by: const BattleMapActor.hero('alistair'),
      );
      final step = b.map.lastStep;
      await tester.pump();

      expect(gm.map.undo(by: _gm), isTrue);
      await tester.pump();

      expect(b.map.map.tokenById('n1')!.health, 20);
      expect(b.map.isUndone(step), isTrue);
      expectSame([gm, b]);

      // The steps before it can still be taken back.
      expect(gm.map.undo(by: _gm), isTrue);
      await tester.pump();
      expect(b.map.map.tokens, isEmpty);
    });

    testWidgets('takes a deleted NPC and a cleared map to all', (tester) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _npc('n1')],
      );
      final b = await join(tester, 'b');

      gm.map.perform(const RemoveNpcFromBattleMap('genlock'), by: _gm);
      await tester.pump();
      expect(b.map.map.tokens.single.id, 'alistair');

      gm.map.perform(const ClearBattleMap(), by: _gm);
      await tester.pump();
      expect(b.map.map, const BattleMap());
    });

    testWidgets('keeps a move that the game master had not had yet', (
      tester,
    ) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _npc('n1')],
      );
      final b = await join(tester, 'b');
      final start = cellOf(gm, 'n1');

      gm.exchange.hold();
      b.map.perform(_move('alistair', 9, 9), by: _gm);
      final step = b.map.lastStep;
      await tester.pump();
      gm.map
        ..perform(_move('n1', 15, 15), by: _gm)
        ..undo(by: _gm);
      await tester.pump();
      gm.exchange.release();
      await tester.pump();

      expect(cellOf(gm, 'alistair'), const HexCell(9, 9));
      expect(cellOf(gm, 'n1'), start);
      expect(b.map.isUndone(step), isFalse);
      expectSame([gm, b]);
    });

    testWidgets('of a refused move changes nothing', (tester) async {
      final gm = await join(
        tester,
        'gm',
        before: [_hero('alistair'), _npc('n1')],
      );
      final b = await join(tester, 'b');
      final start = cellOf(gm, 'n1');

      gm.exchange.hold();
      b.map.perform(_move('alistair', 9, 9), by: _gm);
      await tester.pump();
      gm.map
        ..perform(_move('n1', 9, 9), by: _gm)
        ..undo(by: _gm);
      await tester.pump();
      gm.exchange.release();
      await tester.pump();

      expect(cellOf(gm, 'alistair'), const HexCell(9, 9));
      expect(cellOf(gm, 'n1'), start);
      expectSame([gm, b]);
    });

    testWidgets('leaves the map of one who is just coming', (tester) async {
      final a = await join(tester, 'a');
      final gm = (map: BattleMapController(), exchange: table.join('gm'));
      addTearDown(gm.map.dispose);
      gm.map.perform(_npc('n1'), by: _gm);
      gm.exchange.hold();
      gm.map.connect(gm.exchange);
      await tester.pump();
      a.map.perform(_hero('alistair'), by: _gm);
      await tester.pump();
      a.map.undo(by: _gm);
      await tester.pump();
      gm.exchange.release();
      await tester.pump(const Duration(seconds: 5));

      expect(gm.map.map.tokens.single.id, 'n1');
      expectSame([a, gm]);
    });

    testWidgets('an undo before the action came back holds', (tester) async {
      final gm = await join(tester, 'gm', before: [_hero('alistair')]);
      final b = await join(tester, 'b');
      final start = cellOf(gm, 'alistair');

      gm.exchange.hold();
      gm.map
        ..perform(_move('alistair', 9, 9), by: _gm)
        ..undo(by: _gm);
      await tester.pump();
      gm.exchange.release();
      await tester.pump();

      expect(cellOf(gm, 'alistair'), start);
      expectSame([gm, b]);
    });
  });

  testWidgets('A rewind of a turn comes out the same on every device, on one '
      'that came in the middle of it too', (tester) async {
    final gm = await join(
      tester,
      'gm',
      before: [
        _hero('alistair'),
        _npc('n1'),
        _initiative('alistair', 5),
        _initiative('n1', 0),
        const BeginEncounter(),
      ],
    );
    final b = await join(tester, 'b');
    gm.map.perform(EndTurn(gm.map.map.encounter!.turn), by: _gm);
    await tester.pump();
    final start = gm.map.map;
    b.map.perform(_move('alistair', 9, 9), by: _gm);
    await tester.pump();
    final late = await join(tester, 'late');
    expect(late.map.canRewindTurn, isFalse);
    late.map.perform(_move('n1', 15, 15), by: _gm);
    await tester.pump();

    expect(gm.map.rewindTurn(by: _gm), isTrue);
    await tester.pump();
    expectSame([gm, b, late]);
    expect(late.map.map.tokens, unorderedEquals(start.tokens));
    expect(late.map.canUndo, isFalse);
    // They were all there when it started again.
    expect(late.map.canRewindTurn, isTrue);
  });
}
