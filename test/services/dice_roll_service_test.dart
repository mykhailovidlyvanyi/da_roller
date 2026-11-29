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

      test('does not detect stunts for non-attack rolls', () {
        final result = service.createResult(
          roll: const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
          diceResults: [4, 4, 6],
        );

        expect(result.hasStunts, isFalse);
        expect(result.stuntCount, isNull);
      });
    });
  });
}
