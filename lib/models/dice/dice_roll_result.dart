//lib/models/dice/dice_roll_result.dart

import 'package:da_roller/models/dice/dice_roll.dart';

// Rolls the dice on the dice panel and returns the result, or null when no
// roll was made (another roll is in progress or the roll failed).
typedef RollDice = Future<DiceRollResult?> Function(DiceRoll roll);

class DiceRollResult {
  final DiceRoll roll;
  final List<int> diceResults;

  final bool hasStunts;
  final int? stuntCount;
  final int? attributeValue;

  DiceRollResult({
    required this.roll,
    required List<int> diceResults,
    this.hasStunts = false,
    this.stuntCount,
    this.attributeValue,
  }) : diceResults = List.unmodifiable(diceResults) {
    if (diceResults.length != roll.diceCount) {
      throw ArgumentError(
        'Expected ${roll.diceCount} dice results, '
        'but received ${diceResults.length}.',
      );
    }

    if (diceResults.any((value) => value < 1 || value > roll.diceSides)) {
      throw ArgumentError(
        'Each die result must be between 1 and ${roll.diceSides}.',
      );
    }
  }

  int get diceSum => diceResults.fold(0, (sum, value) => sum + value);

  int get total => diceSum + roll.totalModifier;

  // True when the total equals or beats the target number of the roll,
  // false when it falls short, null for a roll without a target number.
  bool? get isSuccess {
    final targetNumber = roll.targetNumber;

    return targetNumber == null ? null : total >= targetNumber;
  }
}
