//lib/models/dice/dice_roll_result.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/dice/dice_roll.dart';

// Rolls the dice on the dice panel and returns the result, or null when no
// roll was made (another roll is in progress or the roll failed).
typedef RollDice = Future<DiceRollResult?> Function(DiceRoll roll);

class DiceRollResult {
  // Stays the same when the answer to an attack comes. The roll history of the
  // others knows the roll by it too.
  final String id;

  final DiceRoll roll;
  final List<int> diceResults;

  final bool hasStunts;
  final int? stuntCount;
  final int? attributeValue;

  // What another device told of an attack, see DiceRoll.askedAttackId: its
  // [isHit] is null when nobody can tell. Null while there is no answer.
  final ({bool? isHit})? answer;

  DiceRollResult({
    String? id,
    required this.roll,
    required List<int> diceResults,
    this.hasStunts = false,
    this.stuntCount,
    this.attributeValue,
    this.answer,
  }) : id = id ?? const Uuid().v4(),
       diceResults = List.unmodifiable(diceResults) {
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

  // Whether the attack still waits for that answer.
  bool get isAwaitingAnswer => roll.askedAttackId != null && answer == null;

  int get total => diceSum + roll.totalModifier;

  // True when the total equals or beats the target number of the roll,
  // false when it falls short, null for a roll without a target number. For an
  // attack another device judges it is the answer.
  bool? get isSuccess {
    final targetNumber = roll.targetNumber;

    return targetNumber == null ? answer?.isHit : total >= targetNumber;
  }
}
