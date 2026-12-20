//lib/services/talents/talent_reminder_service.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// The tests whose success gives something the app cannot apply:
// - Lore (Novice): one more fact after a test with a lore focus.
// - Contacts (Novice): an acquaintance after a Persuasion test.
class TalentReminderService {
  TalentReminderService._();

  static const String loreId = 'knowledge';
  static const String contactsId = 'contacts';

  static const String _persuasionId = 'communication_persuasion';

  // Null when there is nothing to remind of, or the test is known to have
  // failed.
  static TalentReminder? reminderFor(
    Character character,
    DiceRollResult result,
  ) {
    if (result.isSuccess == false) return null;

    TalentReminder? reminder(String talentId, {String? focusId}) =>
        CharacterTalentService.hasLevel(
          character.talents,
          talentId,
          TalentLevel.novice,
        )
        ? TalentReminder(result: result, talentId: talentId, focusId: focusId)
        : null;

    switch (result.roll.subject) {
      case FocusRollSubject(:final focusId) when isLoreFocus(focusId):
        return reminder(loreId);
      case FocusRollSubject(focusId: _persuasionId):
        return reminder(contactsId);
      case AttributeRollSubject(attributeName: 'COMMUNICATION'):
        // With the focus the hero would have rolled it instead.
        final hasFocus = character.attributes.any(
          (attribute) =>
              attribute.focuses.any((focus) => focus.focusId == _persuasionId),
        );

        return hasFocus ? null : reminder(contactsId, focusId: _persuasionId);
      default:
        return null;
    }
  }

  // A Cunning focus with "Lore" in its name, such as Cultural Lore.
  static bool isLoreFocus(String focusId) =>
      focusId.startsWith('cunning_') && focusId.endsWith('_lore');
}
