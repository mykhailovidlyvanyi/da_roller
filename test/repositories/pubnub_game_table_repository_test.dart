//test/repositories/pubnub_game_table_repository_test.dart

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/repositories/pubnub_game_table_repository.dart';
import 'package:da_roller/services/target_test_service.dart';

import 'fake_pubnub.dart';

const _keys = PubNubKeys(publishKey: 'pub-c-1', subscribeKey: 'sub-c-1');
const _gm = BattleMapActor.gameMaster();

// The time goes [speed] times faster. The faked time of testWidgets does not
// reach all the futures of the library.
void _testFast(
  String description,
  Future<void> Function() body, {
  int speed = 20,
}) {
  test(
    description,
    () => runZoned(
      body,
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, duration, callback) =>
            parent.createTimer(zone, duration ~/ speed, callback),
        createPeriodicTimer: (self, parent, zone, period, callback) =>
            parent.createPeriodicTimer(zone, period ~/ speed, callback),
      ),
    ),
  );
}

typedef _Device = ({
  GameTableController table,
  BattleMapController map,
  RollHistoryController history,
  TargetTestsController tests,
});

AddBattleMapToken _hero(String id) => AddBattleMapToken(
  tokenId: id,
  kind: BattleMapTokenKind.hero,
  sourceId: id,
  name: id,
);

MoveBattleMapToken _move(String id, int column, int row) =>
    MoveBattleMapToken(tokenId: id, to: HexCell(column, row));

// The whole way of the battle map between devices, but for the network itself:
// the controllers, the table and the real PubNub library.
void main() {
  late FakePubNub pubnub;

  setUp(
    () => pubnub = FakePubNub('${PubNubGameTableRepository.channelPrefix}1234'),
  );

  _Device device(String id) {
    final history = RollHistoryController();
    final map = BattleMapController();
    final tests = TargetTestsController();
    final table = GameTableController(
      rollHistory: history,
      battleMap: map,
      targetTests: tests,
      repository: PubNubGameTableRepository(networking: pubnub.call),
      playerId: id,
    );
    addTearDown(() {
      table.dispose();
      map.dispose();
      tests.dispose();
      history.dispose();
    });
    return (table: table, map: map, history: history, tests: tests);
  }

  // Lets the devices talk for [seconds].
  Future<void> talk({int seconds = 2}) =>
      Future<void>.delayed(Duration(seconds: seconds));

  Future<void> join(_Device device, {bool isGameMaster = false}) async {
    final joining = device.table.join(
      keys: _keys,
      pin: '1234',
      name: device.table.playerId,
      isGameMaster: isGameMaster,
    );
    await talk();
    await joining;
    await talk();
  }

  _testFast('brings the map and the moves to every device', () async {
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm, isGameMaster: true);
    await join(aria);

    expect(aria.map.map.tokens.single.id, 'alistair');

    final settled = <bool>[];
    aria.map.perform(
      _move('alistair', 9, 9),
      by: const BattleMapActor.hero('alistair'),
      onSettled: (stands, _) => settled.add(stands),
    );
    await talk();

    expect(settled, [true]);
    expect(gm.map.map.tokens.single.cell, const HexCell(9, 9));
  });

  for (final countsSubscriptions in [false, true]) {
    _testFast(
      'shows the players to each other, and brings the map to one who '
      'comes back, with ${countsSubscriptions ? 'old' : 'new'} keys',
      () async {
        pubnub.countsSubscriptions = countsSubscriptions;
        final gm = device('gm');
        final aria = device('aria');
        gm.map
          ..perform(_hero('alistair'), by: _gm)
          ..perform(_hero('morrigan'), by: _gm);
        await join(gm, isGameMaster: true);
        await join(aria);
        List<(String, bool)> playersOf(_Device device) => [
          for (final player in device.table.players)
            (player.name, player.isGameMaster),
        ];

        expect(playersOf(gm), [('gm', true), ('aria', false)]);
        expect(playersOf(aria), [('aria', false), ('gm', true)]);

        await aria.table.leave();
        aria.map.perform(_move('alistair', 3, 3), by: _gm);
        gm.map.perform(_move('morrigan', 12, 4), by: _gm);
        await talk();
        expect(playersOf(gm), [('gm', true)]);

        await join(aria);
        expect(playersOf(gm), [('gm', true), ('aria', false)]);
        expect(playersOf(aria), [('aria', false), ('gm', true)]);
        expect(gm.map.map.heroToken('morrigan')!.cell, const HexCell(12, 4));
        expect(
          gm.map.map.heroToken('alistair')!.cell,
          isNot(const HexCell(3, 3)),
        );
        expect(aria.map.map, gm.map.map);
      },
    );
  }

  _testFast(
    'stays on the list of the players while it sits silently',
    () async {
      final gm = device('gm');
      final aria = device('aria');
      await join(gm);
      await join(aria);
      var hasLeft = false;
      gm.table.addListener(() => hasLeft |= gm.table.players.length < 2);

      await talk(seconds: 360);

      expect(hasLeft, isFalse);
      expect(pubnub.present, {'gm', 'aria'});
    },
    speed: 40,
  );

  for (final milliseconds in [0, 500, 1000, 1500, 2000, 3000, 4000]) {
    _testFast('shows the names of two who come $milliseconds ms apart, though '
        'the list of the players is old', () async {
      pubnub
        ..presenceDelay = const Duration(milliseconds: 100)
        ..onRequest = ((_, _) =>
            Future.delayed(const Duration(milliseconds: 50)))
        ..onAnswer = ((_, _) =>
            Future.delayed(const Duration(milliseconds: 50)));
      final gm = device('gm');
      final aria = device('aria');
      final joining = [
        gm.table.join(keys: _keys, pin: '1234', name: 'gm', isGameMaster: true),
      ];
      await Future<void>.delayed(Duration(milliseconds: milliseconds));
      joining.add(aria.table.join(keys: _keys, pin: '1234', name: 'aria'));
      await Future.wait(joining);
      await talk(seconds: 20);

      final master = aria.table.players.last;
      expect((master.name, master.isGameMaster), ('gm', true));
      expect(gm.table.players.last.name, 'aria');
    }, speed: 10);
  }

  _testFast('does not bring back one who has left with an old list', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm);
    await join(aria);
    await talk(seconds: 5);

    // The list is made while the other one is still at the table.
    await gm.table.refresh();
    await aria.table.leave();
    await gm.table.refresh();
    await talk(seconds: 10);

    expect(gm.table.players, hasLength(1));
  });

  _testFast('shares the map at a table Presence does not watch', () async {
    pubnub.watchesChannel = false;
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm, isGameMaster: true);
    expect(gm.table.isListed, isFalse);
    await join(aria);
    aria.map.perform(_move('alistair', 9, 9), by: _gm);
    await talk(seconds: 5);

    expect(gm.map.map.tokens.single.cell, const HexCell(9, 9));
    expect(aria.map.map, gm.map.map);
  });

  _testFast('does not come back to the table with a late heartbeat', () async {
    final gm = device('gm');
    await join(gm);
    pubnub.onRequest = (path, _) async {
      if (FakePubNub.isHeartbeat(path)) await talk(seconds: 3);
    };

    unawaited(gm.table.refresh());
    await talk(seconds: 1);
    await gm.table.leave();
    await talk(seconds: 10);

    expect(pubnub.present, isEmpty);
  });

  _testFast('tells who the game master is, and rolls beside the map', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm, isGameMaster: true);
    await join(aria);

    // A hero of the device of the game master.
    await gm.table.rename('Bram');
    await gm.table.shareRoll(
      RollRecord(
        characterId: 'bram-id',
        characterName: 'Bram',
        origin: RollOrigin.local,
        diceResults: const [1, 2, 3],
        totalModifier: 0,
      ),
    );
    await talk();

    expect(
      [for (final p in aria.table.players) (p.name, p.isGameMaster)],
      [('aria', false), ('Bram', true)],
    );
    expect(aria.history.recordsFor('aria').single.characterName, 'Bram');
    expect(gm.history.recordsFor('bram-id'), isEmpty);
  });

  _testFast('brings the tests and the damage to the device of the hero, once '
      'though an answer was lost', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm, isGameMaster: true);
    await join(aria);
    final dealt = <DamageDealt>[];
    aria.tests.damageDealt.listen(dealt.add);

    var lost = 0;
    pubnub.onAnswer = (path, id) async {
      if (FakePubNub.isPublish(path) && lost++ == 0) throw StateError('lost');
    };
    final id = gm.tests.request(
      initiator: const TestParty(name: 'Emissary', tokenId: 'e'),
      target: const TestParty(characterId: 'aria', name: 'Aria', tokenId: 'a'),
      focusIds: const ['constitution_stamina'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('lightning'),
    );
    gm.tests.dealDamage(
      target: const RollTarget(name: 'Aria', tokenId: 'a', characterId: 'aria'),
      damage: 7,
    );
    await talk(seconds: 3);

    expect(lost, greaterThan(1));
    expect(aria.tests.awaitingRollOf('aria').single.id, id);
    expect(dealt.single.damage, 7);
    aria.tests.submitRoll(
      id,
      TestSide.target,
      TestRoll(
        record: RollRecord(
          characterId: 'aria',
          characterName: 'Aria',
          origin: RollOrigin.local,
          diceResults: const [5, 5, 4],
          totalModifier: 0,
        ),
        attributeValue: 0,
        focusBonus: 0,
      ),
    );
    await talk();
    expect(gm.tests.outcomeOf(id), const TestWon(TestSide.target));

    // It waits on while the one who asked is away, see TargetTestsController.
    final leaving = gm.table.leave();
    await talk();
    await leaving;
    expect(aria.tests.requestById(id), isNotNull);
  });

  _testFast('two who come at the same time get one map, though Presence is '
      'late', () async {
    pubnub.presenceDelay = const Duration(seconds: 1);
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);

    final joining = [
      for (final device in [gm, aria])
        device.table.join(
          keys: _keys,
          pin: '1234',
          name: device.table.playerId,
        ),
    ];
    await talk(seconds: 5);
    await Future.wait(joining);
    await talk(seconds: 10);

    for (final device in [gm, aria]) {
      expect(device.table.players.map((p) => p.name).toSet(), {'gm', 'aria'});
    }
    expect(aria.map.map.tokens.single.id, 'alistair');
    expect(gm.map.map, aria.map.map);
  });

  _testFast('comes back after a time offline with what was missed', () async {
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm, isGameMaster: true);
    await join(aria);

    pubnub
      ..goOffline('aria')
      ..timeOut('aria');
    await talk();
    expect(gm.table.players, hasLength(1));
    gm.map.perform(_move('alistair', 9, 9), by: _gm);
    await talk(seconds: 8);
    // It cannot go on from the messages, and has to ask for the map.
    pubnub
      ..forgetMessages()
      ..comeBack('aria');
    await talk(seconds: 10);

    expect(aria.map.map.tokens.single.cell, const HexCell(9, 9));
    expect(gm.table.players.map((p) => p.name), ['gm', 'aria']);

    gm.map.perform(_move('alistair', 9, 10), by: _gm);
    await talk();
    expect(aria.map.map.tokens.single.cell, const HexCell(9, 10));
  });

  _testFast('brings a big battle with long names in one message', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm);
    for (var i = 0; i < 40; i++) {
      gm.map.perform(
        AddBattleMapToken(
          kind: BattleMapTokenKind.npc,
          sourceId: '6f1c2f0e-6c56-4c9e-9d0a-0b8c6f1c2f0e',
          name: 'Темнопородний вартовий',
          health: 30,
          maxHealth: 30,
        ),
        by: _gm,
      );
    }
    await talk();
    await join(aria);

    expect(aria.map.map.tokens, hasLength(40));
  });

  _testFast('tells everyone who comes later who the game master is, though '
      'Presence was late', () async {
    pubnub.presenceDelay = const Duration(seconds: 1);
    final gm = device('gm');
    final aria = device('aria');
    await join(gm, isGameMaster: true);
    await join(aria);

    final player = aria.table.players.last;
    expect((player.name, player.isGameMaster), ('gm', true));
  });

  _testFast('keeps what Presence told while an older list of players was on '
      'its way', () async {
    pubnub.onAnswer = (path, _) async {
      if (FakePubNub.isList(path)) await talk(seconds: 1);
    };
    final gm = device('gm');
    final aria = device('aria');

    final joining = <Future<void>>[];
    for (final (device, isGameMaster) in [(gm, true), (aria, false)]) {
      joining.add(
        device.table.join(
          keys: _keys,
          pin: '1234',
          name: device.table.playerId,
          isGameMaster: isGameMaster,
        ),
      );
      await talk(seconds: 1);
    }
    await Future.wait(joining);
    await talk(seconds: 3);

    final player = aria.table.players.last;
    expect((player.name, player.isGameMaster), ('gm', true));
  });

  _testFast('is known to those who come later though Presence noticed it only '
      'after the table was joined', () async {
    pubnub.presenceDelay = const Duration(seconds: 8);
    final gm = device('gm');
    final joining = gm.table.join(
      keys: _keys,
      pin: '1234',
      name: 'gm',
      isGameMaster: true,
    );
    await talk(seconds: 15);
    await joining;

    pubnub.presenceDelay = Duration.zero;
    final aria = device('aria');
    await join(aria);

    final player = aria.table.players.last;
    expect((player.name, player.isGameMaster), ('gm', true));
  });

  _testFast('sits down beside a player with no state yet', () async {
    pubnub.notice('ghost');
    await talk(seconds: 1);
    final gm = device('gm');
    await join(gm);

    expect(gm.table.players.map((p) => p.name), ['gm', '']);
  });

  _testFast('hears the table again after a sleep that broke the connection '
      'silently', () async {
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm);
    await join(aria);

    pubnub.breakSilently('aria');
    gm.map.perform(_move('alistair', 9, 9), by: _gm);
    await talk();
    expect(aria.map.map.tokens.single.cell, isNot(const HexCell(9, 9)));

    await aria.table.refresh();
    await talk();
    expect(aria.map.map.tokens.single.cell, const HexCell(9, 9));
  });

  _testFast(
    'stays away after leaving a busy table on a slow network',
    () async {
      pubnub.onAnswer = (path, _) async {
        if (FakePubNub.isLeave(path)) await talk();
      };
      final gm = device('gm');
      final aria = device('aria');
      gm.map.perform(_hero('alistair'), by: _gm);
      await join(gm);
      await join(aria);

      final leaving = aria.table.leave();
      gm.map.perform(_move('alistair', 9, 9), by: _gm);
      await talk(seconds: 3);
      await leaving;

      expect(pubnub.present, {'gm'});
      expect(gm.table.players, hasLength(1));
    },
  );

  _testFast(
    'hears the table when the connection breaks while it comes back',
    () async {
      final gm = device('gm');
      final aria = device('aria');
      gm.map.perform(_hero('alistair'), by: _gm);
      await join(gm);
      await join(aria);

      pubnub.onAnswer = (path, id) async {
        if (id == 'aria' && FakePubNub.isList(path)) await talk();
      };
      unawaited(aria.table.refresh());
      await talk(seconds: 1);
      pubnub.breakSilently('aria');
      await aria.table.refresh();
      await talk(seconds: 15);
      gm.map.perform(_move('alistair', 9, 9), by: _gm);
      await talk();

      expect(aria.map.map.tokens.single.cell, const HexCell(9, 9));
    },
  );

  _testFast(
    'finds by its own move that the connection broke silently',
    () async {
      final gm = device('gm');
      final aria = device('aria');
      gm.map
        ..perform(_hero('alistair'), by: _gm)
        ..perform(_hero('morrigan'), by: _gm);
      await join(gm);
      await join(aria);
      final settled = <bool>[];

      pubnub.breakSilently('aria');
      gm.map.perform(_move('alistair', 9, 9), by: _gm);
      aria.map.perform(
        _move('morrigan', 5, 5),
        by: _gm,
        onSettled: (stands, _) => settled.add(stands),
      );
      await talk(seconds: 20);

      expect(settled, [true]);
      expect(aria.map.map.heroToken('alistair')!.cell, const HexCell(9, 9));
      expect(aria.map.map, gm.map.map);
    },
  );

  _testFast('sends a move again when the answer was lost', () async {
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm);
    await join(aria);
    final settled = <bool>[];

    var lost = 0;
    pubnub.onRequest = (path, id) async {
      if (FakePubNub.isPublish(path) && lost++ == 0) throw StateError('lost');
    };
    aria.map.perform(
      _move('alistair', 9, 9),
      by: _gm,
      onSettled: (stands, _) => settled.add(stands),
    );
    await talk(seconds: 3);

    expect(settled, [true]);
    expect(gm.map.map.tokens.single.cell, const HexCell(9, 9));
  });

  _testFast('tells the table the new name again when it did not come, the '
      'last one of several', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm);
    await join(aria);

    var requests = 0;
    pubnub.onRequest = (path, _) async {
      if (!FakePubNub.isState(path)) return;
      // The first is slow, the second is lost.
      if (++requests == 1) await talk();
      if (requests == 2) throw StateError('lost');
    };
    unawaited(gm.table.rename('Bram', isGameMaster: true));
    unawaited(gm.table.rename('Cleo'));
    await talk(seconds: 10);

    final player = aria.table.players.last;
    expect((player.name, player.isGameMaster), ('Cleo', true));
  });

  _testFast('is known at a table it comes back to at once', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm, isGameMaster: true);
    await join(aria);

    pubnub.onRequest = (path, _) async {
      if (FakePubNub.isLeave(path)) await talk(seconds: 4);
    };
    unawaited(gm.table.leave());
    await join(gm, isGameMaster: true);
    await talk(seconds: 5);

    final player = aria.table.players.last;
    expect((player.name, player.isGameMaster), ('gm', true));
  });

  _testFast(
    'is known again after Presence took it for one that left',
    () async {
      final gm = device('gm');
      final aria = device('aria');
      await join(gm, isGameMaster: true);
      await join(aria);

      pubnub.timeOut('gm');
      await talk(seconds: 5);

      final player = aria.table.players.last;
      expect((player.name, player.isGameMaster), ('gm', true));
    },
  );

  _testFast('leaves nobody behind when it could not join', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm);

    pubnub.onRequest = (path, id) async {
      if (id == 'aria' && FakePubNub.isState(path)) throw StateError('lost');
    };
    await expectLater(
      aria.table.join(keys: _keys, pin: '1234', name: 'aria'),
      throwsA(isA<GameTableException>()),
    );
    await talk();

    expect(gm.table.players, hasLength(1));
    expect(pubnub.present, {'gm'});
  });

  _testFast('stops asking for a map that is too big to send', () async {
    final gm = device('gm');
    final aria = device('aria');
    await join(gm);
    await join(aria);
    for (var i = 0; i < 130; i++) {
      gm.map.perform(
        AddBattleMapToken(
          kind: BattleMapTokenKind.npc,
          sourceId: '6f1c2f0e-6c56-4c9e-9d0a-0b8c6f1c2f0e',
          name: 'Темнопородний вартовий',
          health: 30,
          maxHealth: 30,
        ),
        by: _gm,
      );
    }
    await talk(seconds: 5);
    expect(aria.map.map.tokens, hasLength(130));

    unawaited(aria.table.refresh());
    await talk(seconds: 40);
    var requests = 0;
    pubnub.onRequest = (path, _) async {
      if (FakePubNub.isPublish(path)) requests++;
    };
    await talk(seconds: 40);

    expect(requests, 0);
  });

  _testFast('takes a move back that could not be sent', () async {
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm);
    await join(aria);
    final start = aria.map.map.tokens.single.cell;
    final settled = <bool>[];

    pubnub.goOffline('aria');
    aria.map.perform(
      _move('alistair', 9, 9),
      by: _gm,
      onSettled: (stands, _) => settled.add(stands),
    );
    await talk();

    expect(settled, [false]);
    expect(aria.map.map.tokens.single.cell, start);

    pubnub.comeBack('aria');
    await talk(seconds: 10);
  });

  _testFast('keeps the map after leaving, for this device alone', () async {
    final gm = device('gm');
    final aria = device('aria');
    gm.map.perform(_hero('alistair'), by: _gm);
    await join(gm);
    await join(aria);

    final leaving = aria.table.leave();
    await talk();
    await leaving;
    aria.map.perform(_move('alistair', 9, 9), by: _gm);
    await talk();

    expect(aria.map.map.tokens.single.cell, const HexCell(9, 9));
    expect(gm.map.map.tokens.single.cell, isNot(const HexCell(9, 9)));
    expect(pubnub.present, {'gm'});
  });
}
