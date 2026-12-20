//lib/models/dice/talent_reminder.dart

import 'package:da_roller/models/dice/dice_roll_result.dart';

// What a talent may give after [result]. The player and the Game Master apply
// it: the app only reminds of it.
class TalentReminder {
  final DiceRollResult result;
  final String talentId;

  // Set when the app cannot tell the roll was a test of that focus: the hero
  // does not have it and rolled the attribute alone.
  final String? focusId;

  const TalentReminder({
    required this.result,
    required this.talentId,
    this.focusId,
  });
}
