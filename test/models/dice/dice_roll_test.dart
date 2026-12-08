// test/models/dice/dice_roll_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

void main() {
  group('DiceRoll', () {
    test('total modifier is the modifier without an extra one', () {
      const roll = DiceRoll(
        type: DiceRollType.attribute,
        diceCount: 3,
        modifier: 2,
      );

      expect(roll.totalModifier, 2);
    });

    test('total modifier adds the extra modifier', () {
      const roll = DiceRoll(
        type: DiceRollType.attribute,
        diceCount: 3,
        modifier: 1,
        extraModifier: 2,
      );

      expect(roll.totalModifier, 3);
    });

    test('result total adds both modifiers to the dice', () {
      final result = DiceRollResult(
        roll: const DiceRoll(
          type: DiceRollType.attribute,
          diceCount: 3,
          modifier: 1,
          extraModifier: 3,
        ),
        diceResults: [2, 3, 4],
      );

      expect(result.total, 13);
    });

    test('total modifier includes the bonus modifier', () {
      const roll = DiceRoll(
        type: DiceRollType.attack,
        diceCount: 3,
        modifier: 2,
        extraModifier: 2,
        bonusModifier: 1,
      );

      expect(roll.totalModifier, 5);
    });
  });
}
