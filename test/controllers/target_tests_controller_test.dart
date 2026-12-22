//test/controllers/target_tests_controller_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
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
                  requestId: 'r1',
                  side: TestSide.initiator,
                  roll: _roll([1, 2, 6], modifier: 5, focusBonus: 3),
                ),
              )!
              as TestRolled;

      expect(read.requestId, 'r1');
      expect(read.side, TestSide.initiator);
      expect(read.roll.total, 14);
      expect(read.roll.dragonDie, 6);
      expect(read.roll.focusBonus, 3);
      expect(read.roll.attributeValue, 2);
    });

    test('leaves out what it cannot read', () {
      expect(codec.decode({'v': 1, 'type': 'unknown'}), isNull);
      expect(codec.decode({'v': 99, 'type': 'cancelled'}), isNull);
      expect(codec.decode({'v': 1, 'type': 'damage', 'id': 'd'}), isNull);
      expect(codec.decode('text'), isNull);
    });
  });
}
