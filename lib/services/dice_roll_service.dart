//lib/services/dice_roll_service.dart

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

class DiceRollService {
  DiceRollResult createResult({
    required DiceRoll roll,
    required List<int> diceResults,
    ({bool? isHit})? answer,
    String? id,
  }) {
    // Validate the raw dice results before processing them.
    final validatedResult = DiceRollResult(
      id: id,
      roll: roll,
      diceResults: diceResults,
      answer: answer,
    );

    var hasStunts = false;
    int? stuntCount;
    int? attributeValue;

    switch (roll.type) {
      case DiceRollType.attack:
      case DiceRollType.spellcasting:
        // A roll that misses its target number generates no stunt points, and
        // an attack that waits for its answer has none yet.
        final isHit =
            roll.canGenerateStunts &&
            !validatedResult.isAwaitingAnswer &&
            validatedResult.isSuccess != false;
        final hasDoubles = _hasStunts(validatedResult.diceResults);
        hasStunts = isHit && (hasDoubles || roll.sureStuntPoints.isNotEmpty);

        // TODO: Change the number of stunt points from the spells of others:
        // - Entropic Cloud of another mage: +1 for the allies in the cloud, -1
        //   for the enemies.
        // - Invigorate: +1 for the allies near the mage.
        if (hasStunts) {
          // Without doubles neither the dragon die nor what adds to it counts.
          stuntCount =
              [
                if (hasDoubles) ...roll.stuntPointBonuses,
                ...roll.sureStuntPoints,
              ].fold(
                hasDoubles ? validatedResult.diceResults[2] : 0,
                (sum, source) => sum! + source.bonus,
              );
        }
        break;

      case DiceRollType.attributeGeneration:
        if (roll.diceCount != 3) {
          throw ArgumentError('Attribute generation requires exactly 3 dice.');
        }

        attributeValue = _getAttributeValue(validatedResult.diceSum);
        break;

      case DiceRollType.attribute:
      case DiceRollType.damage:
      case DiceRollType.simple3d6roll:
      case DiceRollType.simple2d6roll:
      case DiceRollType.simple1d6roll:
        break;
    }

    return DiceRollResult(
      id: validatedResult.id,
      roll: roll,
      diceResults: validatedResult.diceResults,
      hasStunts: hasStunts,
      stuntCount: stuntCount,
      attributeValue: attributeValue,
      answer: answer,
    );
  }

  bool _hasStunts(List<int> results) {
    if (results.length < 3) return false;

    final first = results[0];
    final second = results[1];
    final dragon = results[2];

    return first == second || first == dragon || second == dragon;
  }

  int _getAttributeValue(int diceSum) {
    return switch (diceSum) {
      3 => -2,
      4 || 5 => -1,
      >= 6 && <= 8 => 0,
      >= 9 && <= 11 => 1,
      >= 12 && <= 14 => 2,
      >= 15 && <= 17 => 3,
      18 => 4,
      _ => throw ArgumentError('Invalid 3d6 sum: $diceSum'),
    };
  }
}
