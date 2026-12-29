//test/services/dice_roll_service_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/services/dice_roll_service.dart';

void main() {
  group('DiceRollService', () {
    late DiceRollService service;

    setUp(() {
      service = DiceRollService();
    });

    group('stunts', () {
      test('detects matching first and second dice', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
          diceResults: [4, 4, 6],
        );

        expect(result.hasStunts, isTrue);
        expect(result.stuntCount, 6);
      });

      test('detects matching first and Dragon Die', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
          diceResults: [4, 6, 4],
        );

        expect(result.hasStunts, isTrue);
        expect(result.stuntCount, 4);
      });

      test('detects matching second and Dragon Die', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
          diceResults: [6, 4, 4],
        );

        expect(result.hasStunts, isTrue);
        expect(result.stuntCount, 4);
      });

      test('does not detect stunts when dice do not match', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
          diceResults: [3, 4, 6],
        );

        expect(result.hasStunts, isFalse);
        expect(result.stuntCount, isNull);
      });

      group('sure stunt points', () {
        DiceRoll attack({int? defence, bool isAsked = false}) {
          final roll = const DiceRoll(type: DiceRollType.attack, diceCount: 3)
              .withStuntPoints([(name: 'Power', bonus: 1)])
              .withSureStuntPoints([(name: 'Death Hex', bonus: 2)])
              .withTargetNumber(defence);
          return isAsked ? roll.asAskedAttack('a1') : roll;
        }

        int? stunts(DiceRoll roll, List<int> dice) =>
            service.createResult(roll: roll, diceResults: dice).stuntCount;

        test('come without doubles, and then alone', () {
          expect(stunts(attack(defence: 10), [3, 4, 6]), 2);
          expect(stunts(attack(defence: 10), [4, 4, 6]), 9);
        });

        test('need a hit', () {
          expect(stunts(attack(defence: 18), [3, 4, 6]), isNull);
          expect(stunts(attack(isAsked: true), [3, 4, 6]), isNull);
          final hit = service.createResult(
            roll: attack(isAsked: true),
            diceResults: [3, 4, 6],
            answer: (isHit: true),
          );
          expect(hit.stuntCount, 2);
        });

        test('are none for a roll that gives none', () {
          final roll = attack(defence: 10).withoutStuntPoints();
          expect(stunts(roll, [4, 4, 6]), isNull);
        });
      });

      test('does not detect stunts for non-attack rolls', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
          diceResults: [4, 4, 6],
        );

        expect(result.hasStunts, isFalse);
        expect(result.stuntCount, isNull);
      });
    });

    group('target number', () {
      DiceRoll spellcasting({int modifier = 3}) {
        return DiceRoll(
          type: DiceRollType.spellcasting,
          diceCount: 3,
          modifier: modifier,
          targetNumber: 16,
        );
      }

      test('a total that reaches the target number succeeds', () {
        final result = service.createResult(
          roll: spellcasting(),
          diceResults: [5, 4, 4],
        );

        expect(result.total, 16);
        expect(result.isSuccess, isTrue);
        expect(result.hasStunts, isTrue);
        expect(result.stuntCount, 4);
      });

      test('a total below it fails and generates no stunt points', () {
        final result = service.createResult(
          roll: spellcasting(),
          diceResults: [2, 2, 1],
        );

        expect(result.isSuccess, isFalse);
        expect(result.hasStunts, isFalse);
        expect(result.stuntCount, isNull);
      });

      for (final type in [DiceRollType.attribute, DiceRollType.damage]) {
        test('a roll of type ${type.name} generates no stunt points', () {
          final result = service.createResult(
            roll: DiceRoll(type: type, diceCount: 3),
            diceResults: [5, 5, 5],
          );

          expect(result.hasStunts, isFalse);
          expect(result.stuntCount, isNull);
        });
      }

      test('a roll without a target number has no outcome', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.attack, diceCount: 3),
          diceResults: [1, 1, 1],
        );

        expect(result.isSuccess, isNull);
        expect(result.hasStunts, isTrue);
      });
    });

    test('rejects a die result above the sides of the die', () {
      const roll = DiceRoll(
        type: DiceRollType.damage,
        diceCount: 1,
        diceSides: 3,
      );

      expect(service.createResult(roll: roll, diceResults: [3]).total, 3);
      expect(
        () => service.createResult(roll: roll, diceResults: [4]),
        throwsArgumentError,
      );
    });
  });
}
