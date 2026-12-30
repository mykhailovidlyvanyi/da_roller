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

  final gapsController = StreamController<void>.broadcast();

  @override
  Stream<void> get gaps => gapsController.stream;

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
      // As the device with the sheet does.
      tests.damageDealt.listen((event) {
        dealt.add(event);
        tests.confirmDamage(event.id);
      });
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

    test('leaving keeps the tests of this device and forgets those of the '
        'others until they ask again', () async {
      final id = requestLightning();
      const theirs = TestRequested(
        TestRequest(
          id: 'theirs',
          initiator: _bran,
          target: _aria,
          focusIds: ['strength_might'],
          difficulty: TestAgainst(12),
          source: SpellTestSource('lightning'),
        ),
      );
      table.receive(theirs);
      await delivered();

      await tests.disconnect();
      expect(tests.awaitingRollOf('aria'), isEmpty);
      expect(tests.requestById(id), isNotNull);
      expect(table.sent.whereType<TestCancelled>(), isEmpty);

      table.sent.clear();
      tests.connect(table);
      table.receive(theirs);
      await delivered();
      expect(table.sent.whereType<TestRequested>().first.request.id, id);
      expect(tests.awaitingRollOf('aria').single.id, 'theirs');
    });

    test('tells at the next table what was taken back away from it', () async {
      final id = requestLightning();
      await delivered();
      await tests.disconnect();
      tests
        ..cancel(id)
        ..cancelRoll('roll', attackId: 'a1');
      await delivered();
      table.sent.clear();

      tests.connect(table);
      await delivered();
      expect(table.sent.whereType<TestCancelled>().single.requestId, id);
      expect(table.sent.whereType<RollCancelled>().single.attackId, 'a1');
      expect(table.sent.whereType<TestRequested>(), isEmpty);
    });

    test(
      'one who comes back tells again what the others have missed',
      () async {
        final bran = TargetTestsController(
          isHere: (party) => party.characterId == 'bran',
        );
        addTearDown(bran.dispose);
        final cancelled = <String>[];
        bran.rollsCancelled.listen((event) => cancelled.add(event.rollId));
        bran.connect(table);
        final id = requestLightning();
        await delivered();
        expect(bran.requestById(id), isNotNull);

        // Heard by the table, but not by Bran, who was offline.
        final deaf = _FakeTable();
        addTearDown(deaf.close);
        tests.connect(deaf);
        tests
          ..cancel(id)
          ..cancelRoll('roll', attackId: 'a1');
        await delivered();
        await tests.disconnect();
        expect(bran.requestById(id), isNotNull);

        tests.connect(table);
        await delivered();
        expect(bran.requestById(id), isNull);
        expect(cancelled, ['roll']);
      },
    );

    test('ignores an answer to an attack that came to nothing', () async {
      AttackRolled attack(String id) => AttackRolled(
        attackId: id,
        target: const RollTarget(name: 'Genlock', tokenId: 'g'),
        total: 15,
        isMelee: true,
      );
      tests
        ..askAttack(attack('a1'))
        ..askAttack(attack('a2'))
        ..cancelRoll('roll', attackId: 'a1');
      await delivered();
      for (final id in ['a1', 'a2']) {
        table.receive(AttackAnswered(id, isHit: true));
      }
      await delivered();

      expect(tests.answerTo('a1'), isNull);
      expect(tests.answerTo('a2'), (isHit: true));
    });

    test('after a gap asks again for all that has no answer, and tells its own '
        'rolls to one who asks again', () async {
      final id = requestLightning();
      const target = RollTarget(name: 'Genlock', tokenId: 'g');
      tests
        ..askAttack(
          const AttackRolled(
            attackId: 'a1',
            target: target,
            total: 15,
            isMelee: true,
          ),
        )
        ..dealDamage(target: target, damage: 5, damageId: 'd1')
        ..dealDamage(target: target, damage: 6, damageId: 'd2');
      await delivered();
      table.receive(const DamageTaken('d1'));
      const theirs = TestRequested(
        TestRequest(
          id: 'theirs',
          initiator: _bran,
          target: _aria,
          focusIds: ['strength_might'],
          difficulty: TestAgainst(12),
          source: SpellTestSource('lightning'),
        ),
      );
      table.receive(theirs);
      await delivered();
      tests.submitRoll('theirs', TestSide.target, _roll([3, 3, 3]));
      await delivered();
      table.sent.clear();

      table.gapsController.add(null);
      await delivered();
      expect(
        table.sent.whereType<OpenTestsWanted>().single.openIds,
        contains('theirs'),
      );
      expect(table.sent.whereType<TestRequested>().single.request.id, id);
      expect(table.sent.whereType<AttackRolled>().single.attackId, 'a1');
      expect(table.sent.whereType<DamageDealt>().single.id, 'd2');

      table.sent.clear();
      table.receive(theirs);
      await delivered();
      expect(table.sent.whereType<TestRolled>().single.requestId, 'theirs');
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

    test('gives a test up at the next table when this one was out of '
        'reach', () async {
      final gm = TargetTestsController()..connect(table);
      addTearDown(gm.dispose);
      final id = requestLightning();
      await delivered();

      table.isDown = true;
      gm.cancel(id);
      await delivered();
      await gm.disconnect();
      table.isDown = false;
      expect(tests.requestById(id), isNotNull);
      gm.connect(table);
      await delivered();

      expect(gm.requestById(id), isNull);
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

    test('keeps what the damage comes from', () {
      DamageDealt? read({Object? spellId, bool isOrdinaryWeapon = false}) {
        final json = codec.encode(
          DamageDealt(
            id: 'd',
            target: const RollTarget(name: 'Bran', tokenId: 'b'),
            damage: 7,
            isOrdinaryWeapon: isOrdinaryWeapon,
          ),
        );
        if (spellId != null) json['spellId'] = spellId;

        return codec.decode(jsonDecode(jsonEncode(json))) as DamageDealt?;
      }

      expect(read()!.spellId, isNull);
      expect(read()!.isOrdinaryWeapon, isFalse);
      expect(read(isOrdinaryWeapon: true)!.isOrdinaryWeapon, isTrue);
      expect(read(spellId: 'walking_bomb')!.spellId, 'walking_bomb');
      expect(read(spellId: 7), isNull);
    });

    TargetTestEvent? sendAndRead(TargetTestEvent event) =>
        codec.decode(jsonDecode(jsonEncode(codec.encode(event))));

    test('reads back the changes of Mana and the casts to stop', () {
      const target = RollTarget(name: 'Bran', tokenId: 't', characterId: 'b');
      const mage = RollTarget(name: 'Genlock', tokenId: 'g');
      final change =
          sendAndRead(
                const ManaChanged(
                  id: 'm',
                  target: target,
                  amount: -6,
                  replacesId: 'old',
                  turnId: 'turn',
                ),
              )!
              as ManaChanged;
      expect((change.id, change.target, change.amount), ('m', target, -6));
      expect((change.replacesId, change.turnId), ('old', 'turn'));
      expect((sendAndRead(const ManaTaken('m'))! as ManaTaken).changeId, 'm');

      for (final kind in CastStopKind.values) {
        final ask =
            sendAndRead(
                  CastAsked(
                    id: 'a',
                    castId: 'c',
                    kind: kind,
                    mage: mage,
                    caster: target,
                    cost: 8,
                    turnId: 'turn',
                  ),
                )!
                as CastAsked;
        expect((ask.id, ask.castId, ask.kind), ('a', 'c', kind));
        expect((ask.mage, ask.caster), (mage, target));
        expect((ask.cost, ask.turnId), (8, 'turn'));
      }
      for (final isStopped in [true, false]) {
        final answer =
            sendAndRead(CastAnswered('a', isStopped: isStopped))!
                as CastAnswered;
        expect((answer.askId, answer.isStopped), ('a', isStopped));
      }
    });

    test('reads nothing from broken changes of Mana and casts', () {
      const target = RollTarget(name: 'Bran', tokenId: 't');
      void expectRefused(TargetTestEvent event, String key, Object? value) {
        final json =
            jsonDecode(jsonEncode(codec.encode(event))) as Map<String, dynamic>;
        expect(json, contains(key));
        expect(codec.decode({...json, key: value}), isNull, reason: key);
      }

      const change = ManaChanged(id: 'm', target: target, amount: 3);
      const ask = CastAsked(
        id: 'a',
        castId: 'c',
        kind: CastStopKind.shield,
        mage: target,
        caster: target,
        cost: 1,
      );
      expectRefused(change, 'amount', 'much');
      expectRefused(change, 'target', 5);
      expectRefused(ask, 'kind', 'other');
      expectRefused(ask, 'mage', null);
      expectRefused(ask, 'cost', -1);
      expectRefused(const CastAnswered('a', isStopped: true), 'isStopped', 1);
    });

    test('reads back what came to nothing and what is taken', () {
      final cancelled =
          sendAndRead(const RollCancelled('r', attackId: 'a'))!
              as RollCancelled;
      expect((cancelled.rollId, cancelled.attackId), ('r', 'a'));
      expect(
        (sendAndRead(const RollCancelled('r'))! as RollCancelled).attackId,
        isNull,
      );
      expect(
        (sendAndRead(const DamageTaken('d'))! as DamageTaken).damageId,
        'd',
      );
      expect(
        (sendAndRead(const OpenTestsWanted('w', openIds: ['t']))!
                as OpenTestsWanted)
            .openIds,
        ['t'],
      );
      expect(
        (sendAndRead(const OpenTestsKnown('k', openIds: ['t']))!
                as OpenTestsKnown)
            .openIds,
        ['t'],
      );
    });

    test('reads back Health given and whether it was taken', () {
      final given =
          sendAndRead(
                const HealthGiven(
                  id: 'h1',
                  target: RollTarget(
                    name: 'Bran',
                    tokenId: 'b',
                    characterId: 'bran',
                  ),
                  amount: 12,
                  targetAttribute: 'CONSTITUTION',
                  isForDying: true,
                  replacesId: 'h0',
                  turnId: 't1',
                ),
              )!
              as HealthGiven;
      expect((given.id, given.amount, given.turnId), ('h1', 12, 't1'));
      expect(given.target.characterId, 'bran');
      expect(given.targetAttribute, 'CONSTITUTION');
      expect(given.isForDying, isTrue);
      expect(given.replacesId, 'h0');

      for (final refusal in [null, ...HealthRefusalReason.values]) {
        final taken =
            sendAndRead(HealthTaken('h1', refusal: refusal))! as HealthTaken;
        expect((taken.givenId, taken.refusal), ('h1', refusal));
      }
    });

    test('reads back who drained the damage', () {
      const mage = RollTarget(name: 'Aria', tokenId: 'a', characterId: 'aria');
      DamageDealt read(RollTarget? drainedBy) =>
          sendAndRead(
                DamageDealt(
                  id: 'd1',
                  target: const RollTarget(name: 'Genlock', tokenId: 'g'),
                  damage: 5,
                  drainedBy: drainedBy,
                ),
              )!
              as DamageDealt;

      expect(read(mage).drainedBy, mage);
      expect(read(null).drainedBy, isNull);
    });

    test('leaves out Health it cannot read', () {
      final json = codec.encode(
        const HealthGiven(
          id: 'h1',
          target: RollTarget(name: 'Genlock', tokenId: 'g'),
          amount: 5,
        ),
      );
      expect(codec.decode(json), isA<HealthGiven>());
      for (final garbage in <String, Object?>{
        'id': 7,
        'target': 'Genlock',
        'amount': '5',
        'targetAttribute': 3,
        'replacesId': ['h0'],
      }.entries) {
        expect(
          codec.decode({...json, garbage.key: garbage.value}),
          isNull,
          reason: garbage.key,
        );
      }
      expect(codec.decode({...json, 'amount': -5}), isNull);
      expect(
        codec.decode({'v': json['v'], 'type': 'test.healthTaken'}),
        isNull,
      );
    });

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
