//lib/services/expert_strike_service.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/services/class_level_power_service.dart';

// Expert Strike of a warrior: a melee attack can take up to -3 on the attack
// roll for the same bonus on damage, or the other way round.
//
// The value is what the damage gains and the attack loses: 2 is -2 to attack
// and +2 to damage, -2 the opposite.
class ExpertStrikeService {
  ExpertStrikeService._();

  static const String powerId = 'warrior_expert_strike';
  static const int maxValue = 3;

  static bool isAvailable(Character character) =>
      ClassLevelPowerService.sheetPowers(character)
          .any((power) => power.id == powerId);

  static DiceRoll attackRoll(DiceRoll roll, int value, String label) =>
      roll.withBonus(-value, label);

  static DiceRoll damageRoll(DiceRoll roll, int value, String label) =>
      roll.withBonus(value, label);
}
