//test/services/target_test_service_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/l10n/app_localizations_en.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/target_test_json_codec.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/character/attributes/attribute_rolls.dart';

final _l10n = AppLocalizationsEn();

const _aria = TestParty(characterId: 'aria', name: 'Aria', tokenId: 't-aria');
const _bran = TestParty(characterId: 'bran', name: 'Bran', tokenId: 't-bran');

TestRequest _request(TestDifficulty difficulty, {List<String>? focusIds}) =>
    TestRequest(
      id: 'r1',
      initiator: _aria,
      target: _bran,
      focusIds: focusIds ?? const ['constitution_stamina'],
      difficulty: difficulty,
      source: const SpellTestSource('lightning'),
    );

TestRoll _roll(
  List<int> dice, {
  int modifier = 0,
  int attributeValue = 2,
  int focusBonus = 0,
  bool hidesDetails = false,
}) => TestRoll(
  record: RollRecord(
    characterId: 'x',
    characterName: 'X',
    origin: RollOrigin.local,
    diceResults: dice,
    totalModifier: modifier,
    hidesDetails: hidesDetails,
  ),
  attributeValue: attributeValue,
  focusBonus: focusBonus,
);

void main() {
  final constitution = CharacterAttribute(
    name: 'CONSTITUTION',
    baseValue: 2,
    focuses: [CharacterFocusAssignment.manual('constitution_stamina')],
  );
  const dexterity = CharacterAttribute(name: 'DEXTERITY', baseValue: 3);

  group('the highlight of a test', () {
    test(
      'lights the focus the hero has and the attribute of one they lack',
      () {
        final highlight = TargetTestService.highlightOf(
          const ['constitution_stamina', 'dexterity_acrobatics'],
          [constitution, dexterity],
        );

        expect(highlight.focusIds, {'constitution_stamina'});
        expect(highlight.attributes, {'DEXTERITY'});
        expect(highlight.lightsFocusLetterOf(constitution), isTrue);
        expect(highlight.lightsValueOf(constitution), isFalse);
        expect(highlight.lightsValueOf(dexterity), isTrue);
      },
    );
  });

  group('a roll made for a test', () {
    const focusIds = ['constitution_stamina', 'dexterity_acrobatics'];

    test('is the focus, or the attribute of a focus the hero lacks', () {
      final attributes = [constitution, dexterity];

      expect(
        TargetTestService.matches(
          focusRoll(constitution, constitution.focuses.single, _l10n),
          focusIds,
          attributes,
        ),
        isTrue,
      );
      expect(
        TargetTestService.matches(
          attributeRoll(dexterity, _l10n),
          focusIds,
          attributes,
        ),
        isTrue,
      );
    });

    test('is not the attribute alone of a focus the hero has, nor another '
        'roll', () {
      final attributes = [constitution, dexterity];

      expect(
        TargetTestService.matches(
          attributeRoll(constitution, _l10n),
          focusIds,
          attributes,
        ),
        isFalse,
      );
      expect(
        TargetTestService.matches(
          const DiceRoll(
            type: DiceRollType.attack,
            diceCount: 3,
            subject: AttackRollSubject(weaponName: 'Sword'),
          ),
          focusIds,
          attributes,
        ),
        isFalse,
      );
    });

    test('is made against the other side and the number of the test', () {
      final made = TargetTestService.asTestRoll(
        attributeRoll(dexterity, _l10n),
        _request(const TestAgainst(14)),
        TestSide.target,
      );

      expect(made.targetNumber, 14);
      expect(made.target, _aria.rollTarget);
    });

    test('keeps the attribute value and the focus bonus apart', () {
      final roll = focusRoll(constitution, constitution.focuses.single, _l10n);
      final result = DiceRollResult(roll: roll, diceResults: const [1, 2, 3]);
      final testRoll = TargetTestService.testRollOf(
        result,
        RollRecord.local(
          characterId: 'bran',
          characterName: 'Bran',
          result: result,
        ),
        [constitution],
        canReroll: false,
      );

      expect(testRoll.attributeValue, 2);
      expect(testRoll.focusBonus, CharacterFocusAssignment.baseBonus);
      expect(testRoll.dragonDie, 3);
      expect(testRoll.total, 10);
    });
  });

  group('the outcome of a test', () {
    test('against a number waits for the target, who wins on equalling it', () {
      final request = _request(const TestAgainst(12));

      expect(TargetTestService.outcomeOf(request, {}), isA<TestPending>());
      expect(
        TargetTestService.outcomeOf(request, {
          TestSide.target: _roll([4, 4, 4]),
        }),
        const TestWon(TestSide.target),
      );
      expect(
        TargetTestService.outcomeOf(request, {
          TestSide.target: _roll([4, 4, 3]),
        }),
        const TestWon(TestSide.initiator),
      );
    });

    group('opposed', () {
      final request = _request(const TestOpposed(['magic_spirit']));

      TestOutcome outcome(TestRoll target, TestRoll initiator) =>
          TargetTestService.outcomeOf(request, {
            TestSide.target: target,
            TestSide.initiator: initiator,
          });

      test('waits for both sides', () {
        expect(
          TargetTestService.outcomeOf(request, {
            TestSide.target: _roll([6, 6, 6]),
          }),
          isA<TestPending>(),
        );
      });

      test('goes to the higher total', () {
        expect(
          outcome(_roll([5, 5, 1]), _roll([1, 1, 1], modifier: 2)),
          const TestWon(TestSide.target),
        );
      });

      test('settles a tie by the dragon die first', () {
        expect(
          outcome(_roll([5, 1, 2]), _roll([2, 1, 5])),
          const TestWon(TestSide.initiator),
        );
      });

      test('a fall and mixed damage pass between the devices', () {
        const codec = TargetTestJsonCodec();
        const target = RollTarget(
          name: 'Bran',
          tokenId: 't',
          characterId: 'bran',
        );
        TargetTestEvent? passed(
          TargetTestEvent event, [
          Map<String, Object?> change = const {},
        ]) {
          final json = jsonDecode(jsonEncode(codec.encode(event))) as Map;
          return codec.decode({...json, ...change});
        }

        const knock = KnockedDown(
          castId: 'c',
          target: target,
          losesPrepared: true,
          turnId: 'f:1',
        );
        final fallen = passed(knock)! as KnockedDown;
        expect((fallen.id, fallen.turnId), (knock.id, 'f:1'));
        expect(fallen.losesPrepared, isTrue);
        expect(fallen.target.characterId, 'bran');
        expect((passed(const KnockTaken('k'))! as KnockTaken).knockId, 'k');
        const damage = DamageDealt(
          id: 'd',
          target: target,
          damage: 9,
          penetrating: 2,
        );
        expect((passed(damage)! as DamageDealt).penetrating, 2);

        for (final change in <Map<String, Object?>>[
          {'castId': 7},
          {'castId': null},
          {'target': 'bran'},
        ]) {
          expect(passed(knock, change), isNull, reason: '$change');
        }
        expect(passed(const KnockTaken('k'), {'knockId': 1}), isNull);
        expect(passed(damage, {'penetrating': -1}), isNull);
        expect(passed(damage, {'penetrating': 'two'}), isNull);
      });

      test('a lost roll that can be made again and what became of it', () {
        const codec = TargetTestJsonCodec();
        final lost = TestRoll(
          record: _roll([1, 1, 1]).record,
          attributeValue: 2,
          canReroll: true,
        );
        TestRolled passed(TestRoll roll, {String? replacesId}) =>
            codec.decode(
                  jsonDecode(
                    jsonEncode(
                      codec.encode(
                        TestRolled(
                          id: 'roll',
                          requestId: 'r1',
                          side: TestSide.target,
                          roll: roll,
                          replacesId: replacesId,
                        ),
                      ),
                    ),
                  ),
                )!
                as TestRolled;
        TestOutcome outcomeOf(TestRolled rolled) => TargetTestService.outcomeOf(
          _request(const TestAgainst(14)),
          {TestSide.target: rolled.roll},
        );

        expect(outcomeOf(passed(lost)), const TestRerollable(TestSide.target));
        final settled = passed(lost.settled(), replacesId: 'first');
        expect(settled.replacesId, 'first');
        expect(outcomeOf(settled), const TestWon(TestSide.initiator));
      });

      test('settles a tie on another device when a side hides its details', () {
        const codec = TargetTestJsonCodec();
        final sent = codec.encode(
          TestRolled(
            id: 'roll',
            requestId: 'r1',
            side: TestSide.initiator,
            roll: _roll([2, 2, 6], hidesDetails: true),
          ),
        );
        final read = codec.decode(jsonDecode(jsonEncode(sent)))! as TestRolled;

        expect(
          TargetTestService.outcomeOf(
            _request(const TestOpposed(['strength_might'])),
            {
              TestSide.initiator: read.roll,
              TestSide.target: _roll([4, 4, 2]),
            },
          ),
          const TestWon(TestSide.initiator),
        );
      });

      test('then by having the focus, then by the higher focus', () {
        expect(
          outcome(
            _roll([3, 3, 3], modifier: 2, attributeValue: 0, focusBonus: 2),
            _roll([3, 3, 3], modifier: 2, attributeValue: 2),
          ),
          const TestWon(TestSide.target),
        );
        expect(
          outcome(
            _roll([3, 3, 3], modifier: 4, attributeValue: 2, focusBonus: 2),
            _roll([3, 3, 3], modifier: 4, attributeValue: 1, focusBonus: 3),
          ),
          const TestWon(TestSide.initiator),
        );
      });

      test('then by the higher attribute, and else it is a tie', () {
        expect(
          outcome(
            _roll([3, 3, 3], modifier: 5, attributeValue: 3, focusBonus: 2),
            _roll([3, 3, 3], modifier: 5, attributeValue: 2, focusBonus: 2),
          ),
          const TestWon(TestSide.target),
        );
        expect(
          outcome(
            _roll([3, 3, 3], modifier: 4, attributeValue: 2, focusBonus: 2),
            _roll([3, 3, 3], modifier: 4, attributeValue: 2, focusBonus: 2),
          ),
          isA<TestTie>(),
        );
      });
    });
  });
}
