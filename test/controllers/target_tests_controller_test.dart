//test/controllers/target_tests_controller_test.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';
import 'package:da_roller/services/target_test_json_codec.dart';
import 'package:da_roller/services/target_test_service.dart';

const _aria = TestParty(characterId: 'aria', name: 'Aria', tokenId: 't-aria');
const _bran = TestParty(characterId: 'bran', name: 'Bran', tokenId: 't-bran');

TestRoll _roll(List<int> dice, {int modifier = 0, int focusBonus = 0}) =>
    TestRoll(
      record: RollRecord(
        characterId: 'x',
        characterName: 'X',
        origin: RollOrigin.local,
        diceResults: dice,
        totalModifier: modifier,
      ),
      attributeValue: 2,
      focusBonus: focusBonus,
    );

// A table that brings every event back, as PubNub does.
class _FakeTable implements TargetTestExchange {
  final sent = <TargetTestEvent>[];
  bool isDown = false;
  bool hangs = false;

  final _events = StreamController<TargetTestEvent>.broadcast();

  void receive(TargetTestEvent event) => _events.add(event);

  @override
  Stream<TargetTestEvent> get events => _events.stream;

  @override
  Future<void> send(TargetTestEvent event) async {
    if (hangs) return Completer<void>().future;
    if (isDown) throw const GameTableException('offline');

    sent.add(event);
    receive(event);
  }

  @override
  Future<void> close() => _events.close();
}

void main() {
  late TargetTestsController tests;

  setUp(() => tests = TargetTestsController());
  tearDown(() => tests.dispose());

  // Events come back from the exchange a moment later, as over the network.
  Future<void> delivered() => Future<void>.delayed(Duration.zero);

  String requestLightning() => tests.request(
    initiator: _aria,
    target: _bran,
    focusIds: const ['constitution_stamina'],
    difficulty: const TestAgainst(14),
    source: const SpellTestSource('lightning'),
  );

  test('a request waits for the roll of the target only', () async {
    final id = requestLightning();
    await delivered();

    expect(tests.awaitingRollOf('bran').single.id, id);
    expect(tests.awaitingRollOf('aria'), isEmpty);
    expect(tests.awaitedFrom('aria').single.id, id);
    expect(tests.outcomeOf(id), isA<TestPending>());
  });

  test('copies of an NPC ask for their own tests', () async {
    String ask(String tokenId) => tests.request(
      initiator: TestParty(name: 'Genlock', tokenId: tokenId),
      target: _bran,
      focusIds: const ['constitution_stamina'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('lightning'),
    );
    final first = ask('g1');
    final second = ask('g2');
    await delivered();
    expect(tests.awaitedFrom('g1').single.id, first);
    expect(tests.askedByNpcs, hasLength(2));

    tests.cancelAllBy('g1');
    await delivered();
    expect(tests.requestById(first), isNull);
    expect(tests.involving('g2').single.id, second);
  });

  test('the roll of the target settles a test against a number', () async {
    final id = requestLightning();
    await delivered();

    tests.submitRoll(id, TestSide.target, _roll([5, 5, 4]));
    await delivered();

    expect(tests.outcomeOf(id), const TestWon(TestSide.target));
    expect(tests.awaitingRollOf('bran'), isEmpty);
    expect(tests.awaitedFrom('aria'), isEmpty);
    expect(tests.rollOf(id, TestSide.target)!.total, 14);
  });

  test('an opposed test waits for both, and a tie asks both again', () async {
    final id = tests.request(
      initiator: _aria,
      target: _bran,
      focusIds: const ['strength_might'],
      difficulty: const TestOpposed(['magic_spirit']),
      source: const SpellTestSource('levitate'),
    );
    await delivered();
    expect(tests.awaitingRollOf('aria').single.id, id);
    expect(tests.awaitingRollOf('bran').single.id, id);

    tests.submitRoll(id, TestSide.target, _roll([3, 3, 3], modifier: 4));
    await delivered();
    expect(tests.awaitingRollOf('bran'), isEmpty);
    expect(tests.outcomeOf(id), isA<TestPending>());

    tests.submitRoll(id, TestSide.initiator, _roll([3, 3, 3], modifier: 4));
    await delivered();
    expect(tests.wasTied(id), isTrue);
    expect(tests.awaitingRollOf('aria').single.id, id);
    expect(tests.awaitingRollOf('bran').single.id, id);

    tests.submitRoll(id, TestSide.target, _roll([3, 3, 3], modifier: 4));
    tests.submitRoll(id, TestSide.initiator, _roll([6, 3, 3], modifier: 4));
    await delivered();
    expect(tests.wasTied(id), isFalse);
    expect(tests.outcomeOf(id), const TestWon(TestSide.initiator));
  });

  test('the initiator gives up their tests', () async {
    final id = requestLightning();
    await delivered();

    tests.cancelAllBy('aria');
    await delivered();

    expect(tests.requestById(id), isNull);
    expect(tests.awaitingRollOf('bran'), isEmpty);
  });

  test('copies of an NPC make their own tests', () async {
    String ask(String tokenId) => tests.request(
      initiator: _aria,
      target: TestParty(name: 'Genlock', tokenId: tokenId),
      focusIds: const ['constitution_stamina'],
      difficulty: const TestAgainst(14),
      source: const SpellTestSource('lightning'),
    );
    final first = ask('t-genlock-1');
    final second = ask('t-genlock-2');
    requestLightning();
    await delivered();

    expect(tests.involvingNpcs.map((test) => test.request.id), [first, second]);
    expect(tests.involvingNpcs.first.side, TestSide.target);

    tests.submitRoll(first, TestSide.target, _roll([1, 1, 1]));
    await delivered();

    expect(tests.outcomeOf(first), const TestWon(TestSide.initiator));
    expect(tests.isAwaiting(first, TestSide.target), isFalse);
    expect(tests.isAwaiting(second, TestSide.target), isTrue);
  });

  test('damage goes out to the device of the hero', () async {
    const target = RollTarget(
      name: 'Bran',
      tokenId: 't-bran',
      characterId: 'bran',
    );
    final dealt = <DamageDealt>[];
    tests.damageDealt.listen(dealt.add);

    final first = tests.dealDamage(target: target, damage: 7);
    tests.dealDamage(
      target: target,
      damage: 5,
      isPenetrating: true,
      replacesId: first,
    );
    await delivered();

    expect(dealt.map((event) => event.damage), [7, 5]);
    expect(dealt.last.replacesId, first);
    expect(dealt.last.isPenetrating, isTrue);
    expect(dealt.last.target, target);
  });

  group('at a table', () {
    late _FakeTable table;

    setUp(() async {
      tests.connect(table = _FakeTable());
      await delivered();
      expect(table.sent.single, isA<OpenTestsWanted>());
      table.sent.clear();
    });
    tearDown(() => table.close());

    test('counts an event that comes twice once', () async {
      final dealt = <DamageDealt>[];
      tests.damageDealt.listen(dealt.add);
      final id = tests.request(
        initiator: _aria,
        target: _bran,
        focusIds: const ['strength_might'],
        difficulty: const TestOpposed(['magic_spirit']),
        source: const SpellTestSource('levitate'),
      );
      const target = RollTarget(
        name: 'Aria',
        tokenId: 't',
        characterId: 'aria',
      );
      const damage = DamageDealt(id: 'd', target: target, damage: 7);
      final theirRoll = TestRolled(
        id: 'their-roll',
        requestId: id,
        side: TestSide.target,
        roll: _roll([3, 3, 3]),
      );
      await delivered();

      table
        ..receive(damage)
        ..receive(damage)
        ..receive(theirRoll);
      tests.submitRoll(id, TestSide.initiator, _roll([3, 3, 3]));
      await delivered();
      expect(tests.wasTied(id), isTrue);

      // The roll before the tie is not one more try.
      table.receive(theirRoll);
      await delivered();
      expect(tests.isAwaiting(id, TestSide.target), isTrue);
      expect(dealt, hasLength(1));
    });

    testWidgets('sends all again in order once the table can be reached', (
      tester,
    ) async {
      table.isDown = true;
      final id = requestLightning();
      await tester.pump();
      // Nobody rolls the damage before the test meanwhile.
      expect(tests.awaitedFrom('aria').single.id, id);
      tests.cancel(id);
      await tester.pump(const Duration(seconds: 10));
      expect(table.sent, isEmpty);

      table.isDown = false;
      await tester.pump(const Duration(seconds: 3));
      expect(table.sent, [isA<TestRequested>(), isA<TestCancelled>()]);
      expect(tests.requestById(id), isNull);
    });

    test('leaving gives up the tests, and the table hears of those of this '
        'device', () async {
      final id = requestLightning();
      table.receive(
        const TestRequested(
          TestRequest(
            id: 'theirs',
            initiator: _bran,
            target: _aria,
            focusIds: ['strength_might'],
            difficulty: TestAgainst(12),
            source: SpellTestSource('lightning'),
          ),
        ),
      );
      await delivered();
      expect(tests.awaitingRollOf('aria').single.id, 'theirs');

      await tests.disconnect();

      expect(tests.awaitingRollOf('aria'), isEmpty);
      expect(tests.requestById(id), isNull);
      expect(table.sent.whereType<TestCancelled>().single.requestId, id);

      requestLightning();
      await delivered();
      expect(table.sent, hasLength(2));
      expect(tests.awaitedFrom('aria'), hasLength(1));
    });

    test('keeps a settled test after leaving, as the damage still counts on '
        'it', () async {
      final id = requestLightning();
      await delivered();
      table.receive(
        TestRolled(
          id: 'their-roll',
          requestId: id,
          side: TestSide.target,
          roll: _roll([5, 5, 4]),
        ),
      );
      await delivered();

      await tests.disconnect();

      expect(tests.outcomeOf(id), const TestWon(TestSide.target));
      expect(table.sent.whereType<TestCancelled>().single.requestId, id);
    });

    test('damage to a hero of this device stays here', () async {
      final own = TargetTestsController(
        isHere: (party) => party.characterId == 'aria',
      );
      addTearDown(own.dispose);
      final here = _FakeTable();
      own.connect(here);
      final dealt = <String>[];
      own.damageDealt.listen((event) => dealt.add(event.target.name));
      for (final party in [_aria, _bran]) {
        own.dealDamage(target: party.rollTarget, damage: 5);
      }
      await delivered();

      expect(dealt, ['Aria', 'Bran']);
      expect(here.sent.whereType<DamageDealt>().map((e) => e.target.name), [
        'Bran',
      ]);
    });

    test('one who comes later hears of the open tests, with their rolls, and '
        'so does a table joined after the cast', () async {
      await tests.disconnect();
      final tests2 = TargetTestsController(
        isHere: (party) => party.characterId == 'aria',
      );
      addTearDown(tests2.dispose);
      final id = tests2.request(
        initiator: _aria,
        target: _bran,
        focusIds: const ['strength_might'],
        difficulty: const TestOpposed(['magic_spirit']),
        source: const SpellTestSource('levitate'),
      );
      await delivered();
      tests2.submitRoll(id, TestSide.initiator, _roll([6, 3, 3]));
      await delivered();
      tests2.connect(table);
      await delivered();
      expect(table.sent.whereType<TestRequested>().single.request.id, id);

      final bran = TargetTestsController(
        isHere: (party) => party.characterId == 'bran',
      )..connect(table);
      addTearDown(bran.dispose);
      await delivered();
      expect(bran.awaitingRollOf('bran').single.id, id);
      bran.submitRoll(id, TestSide.target, _roll([3, 3, 3]));
      await delivered();

      for (final device in [tests2, bran]) {
        expect(device.outcomeOf(id), const TestWon(TestSide.initiator));
      }
    });

    test(
      'is asked again after a goodbye that the table did not hear',
      () async {
        final bran = TargetTestsController(
          isHere: (party) => party.characterId == 'bran',
        )..connect(table);
        addTearDown(bran.dispose);
        final id = requestLightning();
        await delivered();
        expect(bran.awaitingRollOf('bran').single.id, id);

        table.isDown = true;
        await bran.disconnect();
        table.isDown = false;
        expect(bran.awaitingRollOf('bran'), isEmpty);
        bran.connect(table);
        await delivered();
        expect(bran.awaitingRollOf('bran').single.id, id);

        bran.submitRoll(id, TestSide.target, _roll([5, 5, 4]));
        await delivered();
        expect(tests.outcomeOf(id), const TestWon(TestSide.target));
      },
    );

    test('hears of a test it gave up out of reach again, to give it up once '
        'more', () async {
      final gm = TargetTestsController()..connect(table);
      addTearDown(gm.dispose);
      final id = requestLightning();
      await delivered();

      table.isDown = true;
      gm.cancel(id);
      await delivered();
      await gm.disconnect();
      table.isDown = false;
      gm.connect(table);
      await delivered();
      expect(gm.requestById(id), isNotNull);

      gm.cancel(id);
      await delivered();
      expect(tests.requestById(id), isNull);
    });

    test(
      'takes a roll that came before its test when it comes with it',
      () async {
        const request = TestRequest(
          id: 'theirs',
          initiator: _bran,
          target: _aria,
          focusIds: ['strength_might'],
          difficulty: TestOpposed(['magic_spirit']),
          source: SpellTestSource('levitate'),
        );
        final roll = TestRolled(
          id: 'their-roll',
          requestId: 'theirs',
          side: TestSide.initiator,
          roll: _roll([3, 3, 3]),
        );
        table
          ..receive(roll)
          ..receive(const TestRequested(request))
          ..receive(roll);
        await delivered();

        expect(tests.isAwaiting('theirs', TestSide.initiator), isFalse);
        tests.submitRoll('theirs', TestSide.target, _roll([3, 3, 3]));
        await delivered();
        expect(tests.wasTied('theirs'), isTrue);
      },
    );

    test('tells those who wait for a hero of this device that they leave, and '
        'nobody else', () async {
      final tests = TargetTestsController(
        isHere: (party) => party.characterId == 'aria',
      )..connect(table);
      addTearDown(tests.dispose);
      TestRequested asked(String id, TestParty target) => TestRequested(
        TestRequest(
          id: id,
          initiator: const TestParty(name: 'Emissary', tokenId: 'e'),
          target: target,
          focusIds: const ['strength_might'],
          difficulty: const TestAgainst(12),
          source: const SpellTestSource('lightning'),
        ),
      );
      table
        ..receive(asked('of-aria', _aria))
        ..receive(asked('of-bran', _bran))
        ..receive(asked('rolled', _aria));
      await delivered();
      tests.submitRoll('rolled', TestSide.target, _roll([6, 6, 6]));
      await delivered();

      await tests.disconnect();

      expect(
        table.sent.whereType<TestCancelled>().map((event) => event.requestId),
        ['of-aria'],
      );
    });

    testWidgets('does not hold the one who leaves a table out of reach', (
      tester,
    ) async {
      requestLightning();
      await tester.pump();
      table.hangs = true;
      var hasLeft = false;
      tests.disconnect().then((_) => hasLeft = true);

      await tester.pump(const Duration(seconds: 3));
      expect(hasLeft, isTrue);
    });
  });

  group('TargetTestJsonCodec', () {
    const codec = TargetTestJsonCodec();

    TargetTestEvent? sendAndRead(TargetTestEvent event) =>
        codec.decode(jsonDecode(jsonEncode(codec.encode(event))));

    test('reads back a request', () {
      const request = TestRequest(
        id: 'r1',
        initiator: _aria,
        target: _bran,
        focusIds: ['strength_might'],
        difficulty: TestOpposed(['magic_spirit']),
        source: SpellTestSource('custom', spellName: 'Grab', castDragonDie: 4),
      );

      final read = sendAndRead(const TestRequested(request));

      expect((read! as TestRequested).request, request);
    });

    test('reads back a roll with what it is made of', () {
      final read =
          sendAndRead(
                TestRolled(
                  id: 'roll-1',
                  requestId: 'r1',
                  side: TestSide.initiator,
                  roll: _roll([1, 2, 6], modifier: 5, focusBonus: 3),
                ),
              )!
              as TestRolled;

      expect(read.id, 'roll-1');
      expect(read.requestId, 'r1');
      expect(read.side, TestSide.initiator);
      expect(read.roll.total, 14);
      expect(read.roll.dragonDie, 6);
      expect(read.roll.focusBonus, 3);
      expect(read.roll.attributeValue, 2);
    });

    test('reads back the word of a device that has come', () {
      expect((sendAndRead(const OpenTestsWanted('w'))!).id, 'w');
    });

    test('leaves out what it cannot read', () {
      expect(codec.decode({'v': 1, 'type': 'test.unknown'}), isNull);
      expect(
        codec.decode({'v': 99, 'type': 'test.cancelled', 'requestId': 'r1'}),
        isNull,
      );
      expect(codec.decode({'v': 1, 'type': 'test.damage', 'id': 'd'}), isNull);
      expect(codec.decode('text'), isNull);
    });
  });
}
