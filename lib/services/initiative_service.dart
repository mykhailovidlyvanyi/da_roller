//lib/services/initiative_service.dart

import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/services/action_roll_service.dart';

class InitiativeService {
  InitiativeService._();

  // The roll of the initiative button or of the Initiative focus. Null for any
  // other one.
  static InitiativeRoll? rollOf(
    DiceRollResult result, {
    bool hidesDetails = false,
  }) {
    final roll = result.roll;
    final isInitiative = switch (roll.subject) {
      InitiativeRollSubject() ||
      FocusRollSubject(focusId: ActionRollService.initiativeFocusId) => true,
      _ => false,
    };
    if (!isInitiative) return null;

    return InitiativeRoll(
      dice: result.diceResults,
      modifier: roll.totalModifier,
      focusBonus: roll.extraModifier ?? 0,
      dexterity: roll.modifier,
      hidesDetails: hidesDetails,
    );
  }
}
