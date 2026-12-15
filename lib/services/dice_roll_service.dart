//lib/services/dice_roll_service.dart

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

class DiceRollService {
  DiceRollResult createResult({
    required DiceRoll roll,
    required List<int> diceResults,
  }) {
    // Validate the raw dice results before processing them.
    final validatedResult = DiceRollResult(
      roll: roll,
      diceResults: diceResults,
    );

    var hasStunts = false;
    int? stuntCount;
    int? attributeValue;

    switch (roll.type) {
      case DiceRollType.attack:
      case DiceRollType.spellcasting:
        // A roll that misses its target number generates no stunt points.
        hasStunts =
            roll.canGenerateStunts &&
            _hasStunts(validatedResult.diceResults) &&
            validatedResult.isSuccess != false;

        // TODO: Change the number of stunt points from:
        // - the level 20 powers (warrior_epic_warrior, rogue_epic_rogue,
        //   mage_epic_mage): +1 for the chosen stunt type.
        // - Spell Might: +2 for the mage under the spell.
        // - Death Hex: +2 for every attack that hits the target, even without
        //   doubles.
        // - Entropic Cloud: +1 for the allies in the cloud, -1 for the enemies.
        // - Invigorate: +1 for the allies near the mage.
        if (hasStunts) {
          stuntCount = validatedResult.diceResults[2];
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
      roll: roll,
      diceResults: validatedResult.diceResults,
      hasStunts: hasStunts,
      stuntCount: stuntCount,
      attributeValue: attributeValue,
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
