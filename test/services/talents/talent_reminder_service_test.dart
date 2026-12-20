//test/services/talents/talent_reminder_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/talents/talent_reminder_service.dart';

import '../../helpers/talents.dart';

void main() {
  const lore = TalentReminderService.loreId;
  const contacts = TalentReminderService.contactsId;

  const persuasion = FocusRollSubject(
    attributeName: 'COMMUNICATION',
    focusId: 'communication_persuasion',
  );

  FocusRollSubject cunning(String focusId) =>
      FocusRollSubject(attributeName: 'CUNNING', focusId: focusId);

  // The dice give 10.
  TalentReminder? reminder(
    DiceRollSubject? subject, {
    String? talentId,
    TalentLevel level = TalentLevel.novice,
    List<String> focusIds = const [],
    int? targetNumber,
  }) {
    return TalentReminderService.reminderFor(
      Character(
        talents: talentId == null ? const [] : talentUpTo(talentId, level),
        attributes: [
          CharacterAttribute(
            name: 'COMMUNICATION',
            baseValue: 2,
            focuses: [
              for (final id in focusIds) CharacterFocusAssignment.manual(id),
            ],
          ),
        ],
      ),
      DiceRollResult(
        roll: DiceRoll(
          type: DiceRollType.attribute,
          diceCount: 3,
          targetNumber: targetNumber,
          subject: subject,
        ),
        diceResults: const [3, 3, 4],
      ),
    );
  }

  test('the lore focuses are those with Lore in the name', () {
    expect(
      focuses.map((focus) => focus.id).where(TalentReminderService.isLoreFocus),
      unorderedEquals([
        'cunning_arcane_lore',
        'cunning_cultural_lore',
        'cunning_historical_lore',
        'cunning_military_lore',
        'cunning_musical_lore',
        'cunning_natural_lore',
        'cunning_poison_lore',
        'cunning_religious_lore',
      ]),
    );
  });

  test('Lore reminds after a test with a lore focus only', () {
    final subject = cunning('cunning_historical_lore');

    expect(reminder(subject, talentId: lore)?.talentId, lore);
    expect(
      reminder(subject, talentId: lore, level: TalentLevel.master)?.talentId,
      lore,
    );
    expect(reminder(subject), isNull);
    expect(reminder(subject, talentId: contacts), isNull);
    expect(reminder(cunning('cunning_healing'), talentId: lore), isNull);
    expect(
      reminder(const AttributeRollSubject('CUNNING'), talentId: lore),
      isNull,
    );
    expect(reminder(null, talentId: lore), isNull);
  });

  test('Contacts reminds after Persuasion', () {
    final result = reminder(persuasion, talentId: contacts);

    expect(result?.talentId, contacts);
    expect(result?.focusId, isNull);
    expect(reminder(persuasion), isNull);
    expect(reminder(persuasion, talentId: lore), isNull);
  });

  test('Contacts names Persuasion for Communication without the focus', () {
    const communication = AttributeRollSubject('COMMUNICATION');

    expect(
      reminder(communication, talentId: contacts)?.focusId,
      'communication_persuasion',
    );
    expect(
      reminder(
        communication,
        talentId: contacts,
        focusIds: ['communication_persuasion'],
      ),
      isNull,
    );
    expect(
      reminder(const AttributeRollSubject('DEXTERITY'), talentId: contacts),
      isNull,
    );
  });

  test('a test known to have failed reminds of nothing', () {
    expect(
      reminder(persuasion, talentId: contacts, targetNumber: 10),
      isNotNull,
    );
    expect(reminder(persuasion, talentId: contacts, targetNumber: 11), isNull);
  });
}
