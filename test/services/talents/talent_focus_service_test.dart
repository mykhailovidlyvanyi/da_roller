//test/services/talents/talent_focus_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/reroll_service.dart';
import 'package:da_roller/services/talents/talent_focus_service.dart';

import '../../helpers/talents.dart';

void main() {
  Character hero(
    String talentId,
    TalentLevel level, {
    List<String> cunningFocuses = const [],
    Map<String, List<String>> chosen = const {},
  }) => Character(
    talents: talentUpTo(talentId, level),
    talentFocusIds: chosen,
    attributes: [
      CharacterAttribute(
        name: 'CUNNING',
        focuses: [
          for (final id in cunningFocuses) CharacterFocusAssignment.manual(id),
        ],
      ),
    ],
  );

  RerollOffer? offer(Character character, DiceRollSubject subject) =>
      RerollService.offerFor(
        character,
        DiceRollResult(
          roll: DiceRoll(
            type: DiceRollType.attribute,
            diceCount: 3,
            subject: subject,
          ),
          diceResults: const [3, 3, 4],
        ),
      );

  int missing(String talentId, TalentLevel level) =>
      TalentFocusService.missingCount(hero(talentId, level), talentId);

  test('a talent gives the choice from its own rank on', () {
    expect(missing('observation', TalentLevel.novice), 1);
    expect(missing('intrigue', TalentLevel.novice), 1);
    expect(missing('carousing', TalentLevel.novice), 0);
    expect(missing('carousing', TalentLevel.expert), 1);
    expect(missing('scouting', TalentLevel.master), 0);
  });

  test('Lore chooses among the lore focuses of the character', () {
    Character lore(List<String> focuses, {List<String> chosen = const []}) =>
        hero(
          'knowledge',
          TalentLevel.master,
          cunningFocuses: focuses,
          chosen: {'knowledge': chosen},
        );
    int count(Character character) =>
        TalentFocusService.missingCount(character, 'knowledge');

    const both = ['cunning_cultural_lore', 'cunning_historical_lore'];

    expect(count(lore(const ['cunning_research'])), 0);
    expect(count(lore(const ['cunning_cultural_lore'])), 1);
    expect(count(lore(both)), 2);

    // The second one comes after a later level.
    final later = lore(both, chosen: const ['cunning_cultural_lore']);
    expect(count(later), 1);
    expect(
      TalentFocusService.isChoiceValid(later, 'knowledge', const [
        'cunning_cultural_lore',
      ]),
      isFalse,
    );
    expect(
      TalentFocusService.addFocuses(later, 'knowledge', const [
        'cunning_historical_lore',
      ]).talentFocusIds,
      {'knowledge': both},
    );
  });

  test('only the chosen focus rerolls a failed test', () {
    final character = hero(
      'observation',
      TalentLevel.novice,
      chosen: const {
        'observation': ['perception_empathy'],
      },
    );
    FocusRollSubject perception(String id) =>
        FocusRollSubject(attributeName: 'PERCEPTION', focusId: id);

    final found = offer(character, perception('perception_empathy'));
    expect(found?.talentId, 'observation');
    expect(found?.onlyIfFailed, isTrue);
    expect(offer(character, perception('perception_seeing')), isNull);

    // Without the focus the hero rolls the attribute alone.
    expect(
      offer(
        character,
        const AttributeRollSubject('PERCEPTION'),
      )?.sources.single.focusId,
      'perception_empathy',
    );
  });
}
