//test/controllers/game_table_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/repositories/game_table_repository.dart';

import '../repositories/fake_game_table_repository.dart';

const _keys = PubNubKeys(publishKey: 'pub-c-1', subscribeKey: 'sub-c-1');

RollRecord _record(String characterId, RollOrigin origin) {
  return RollRecord(
    characterId: characterId,
    characterName: characterId,
    origin: origin,
    diceResults: const [1, 2, 3],
    totalModifier: 0,
  );
}

void main() {
  group('GameTableController', () {
    late RollHistoryController history;
    late FakeGameTableRepository repository;
    late GameTableController table;

    setUp(() {
      history = RollHistoryController();
      repository = FakeGameTableRepository(
        otherPlayers: const [TablePlayer(playerId: 'p2', name: 'Bram')],
      );
      table = GameTableController(
        rollHistory: history,
        repository: repository,
        playerId: 'p1',
      );
    });

    tearDown(() {
      table.dispose();
      history.dispose();
    });

    test('sits at the table with everyone there, this player first', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');

      expect(table.isSeated, isTrue);
      expect(table.pin, '1234');
      expect(table.keys, _keys);
      expect(repository.joinedPin, '1234');
      expect(table.players, const [
        TablePlayer(playerId: 'p1', name: 'Aria'),
        TablePlayer(playerId: 'p2', name: 'Bram'),
      ]);
    });

    test('follows players who join later', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');

      repository.session!.addPlayer(
        const TablePlayer(playerId: 'p3', name: 'Cora'),
      );
      await pumpEventQueue();

      expect(table.players.map((player) => player.name), [
        'Aria',
        'Bram',
        'Cora',
      ]);
    });

    test('adds rolls of other players to the history', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');

      repository.session!.receiveRoll(_record('bram-id', RollOrigin.remote));
      await pumpEventQueue();

      final record = history.recordsFor('aria-id').single;
      expect(record.characterName, 'bram-id');
      expect(record.isRemote, isTrue);
    });

    test('sends rolls made on this device to the table', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');

      await table.shareRoll(_record('aria-id', RollOrigin.local));
      await table.shareRoll(_record('bram-id', RollOrigin.remote));

      expect(repository.session!.published.single.characterId, 'aria-id');
    });

    test('sends nothing while away', () async {
      await table.shareRoll(_record('aria-id', RollOrigin.local));

      expect(repository.session, isNull);
    });

    test('stays away when the table cannot be reached', () async {
      repository.failure = 'Invalid subscribe key';

      await expectLater(
        table.join(keys: _keys, pin: '1234', name: 'Aria'),
        throwsA(isA<GameTableException>()),
      );
      expect(table.status, GameTableStatus.away);
      expect(table.keys, isNull);
    });

    test('leaves the table and keeps the keys for the next one', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');
      final session = repository.session!;

      await table.leave();

      expect(session.hasLeft, isTrue);
      expect(table.isSeated, isFalse);
      expect(table.pin, isNull);
      expect(table.players, isEmpty);
      expect(table.keys, _keys);
    });

    test('renames this player at the table', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');

      await table.rename('Aria the Bold');
      await pumpEventQueue();

      expect(table.players.first.name, 'Aria the Bold');
    });

    // Screens rename while they are built.
    test('tells of a new game master, but not at once', () async {
      await table.join(keys: _keys, pin: '1234', name: 'Aria');
      await pumpEventQueue();
      final seen = <bool>[];
      table.addListener(() => seen.add(table.isGameMaster));

      final renaming = table.rename('GM', isGameMaster: true);
      expect(seen, isEmpty);
      await renaming;
      await pumpEventQueue();
      expect(seen, [true]);
    });

    test(
      'stays the game master under the name of a hero, until it leaves',
      () async {
        await table.join(
          keys: _keys,
          pin: '1234',
          name: 'GM',
          isGameMaster: true,
        );
        await table.rename('Aria');
        await pumpEventQueue();
        expect(table.players.first.name, 'Aria');
        expect(table.players.first.isGameMaster, isTrue);

        await table.leave();
        await table.join(keys: _keys, pin: '1234', name: 'Aria');
        await table.rename('Bram');
        await pumpEventQueue();
        expect(table.players.first.isGameMaster, isFalse);
      },
    );

    test('takes the name of who the player became while joining', () async {
      final joining = table.join(keys: _keys, pin: '1234', name: 'Aria');
      await table.rename('GM', isGameMaster: true);
      await table.rename('Bram');
      await joining;
      await pumpEventQueue();

      expect(table.players.first.name, 'Bram');
      expect(table.players.first.isGameMaster, isTrue);
    });

    test('looks for what was missed only while seated', () async {
      await table.refresh();
      await table.join(keys: _keys, pin: '1234', name: 'Aria');
      await table.refresh();

      expect(repository.session!.refreshes, 1);
    });

    test('reads a PIN of 4 to 12 letters or digits, case ignored', () {
      expect(GameTableController.normalizePin(' ab12 '), 'AB12');
      expect(GameTableController.normalizePin('123'), isNull);
      expect(GameTableController.normalizePin('12 34'), isNull);
      expect(GameTableController.normalizePin('1234567890123'), isNull);
    });
  });
}
