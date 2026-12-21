//lib/services/talents/talent_focus_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';
import 'package:da_roller/services/talents/talent_reminder_service.dart';

// What a talent lets the player choose: [count] focuses from the rank [level]
// on. [focusIds] are the ones on offer, null for the lore focuses the
// character has.
typedef _FocusChoice = ({TalentLevel level, int count, List<String>? focusIds});

// The focuses the player chooses for a talent. A failed test with a chosen
// focus can be rerolled, see RerollService.
class TalentFocusService {
  TalentFocusService._();

  static const Map<String, _FocusChoice> _choices = {
    'observation': (
      level: TalentLevel.novice,
      count: 1,
      focusIds: ['perception_empathy', 'perception_seeing'],
    ),
    'intrigue': (
      level: TalentLevel.novice,
      count: 1,
      focusIds: [
        'communication_etiquette',
        'communication_deception',
        'communication_seduction',
      ],
    ),
    'carousing': (
      level: TalentLevel.expert,
      count: 1,
      focusIds: ['communication_gambling', 'communication_seduction'],
    ),
    TalentReminderService.loreId: (
      level: TalentLevel.master,
      count: 2,
      focusIds: null,
    ),
  };

  // The talents of [character] that give a choice of focuses now.
  static List<String> talentIds(Character character) => [
    for (final MapEntry(key: talentId, value: choice) in _choices.entries)
      if (CharacterTalentService.hasLevel(
        character.talents,
        talentId,
        choice.level,
      ))
        talentId,
  ];

  // The rank that gives the choice.
  static TalentLevel levelOf(String talentId) => _choices[talentId]!.level;

  static List<String> options(Character character, String talentId) {
    final choice = _choices[talentId];
    if (choice == null) return const [];

    return choice.focusIds ??
        {
          for (final attribute in character.attributes)
            for (final focus in attribute.focuses)
              if (TalentReminderService.isLoreFocus(focus.focusId))
                focus.focusId,
        }.toList();
  }

  static List<String> chosen(Character character, String talentId) =>
      character.talentFocusIds[talentId] ?? const [];

  // How many focuses the player still has to choose. Fewer than the talent
  // gives when the character has too few lore focuses; the rest can be chosen
  // later.
  static int missingCount(Character character, String talentId) {
    if (!talentIds(character).contains(talentId)) return 0;

    final taken = chosen(character, talentId);

    return min(
      max(0, _choices[talentId]!.count - taken.length),
      options(character, talentId).where((id) => !taken.contains(id)).length,
    );
  }

  // True when [focusIds] are exactly the focuses still to choose.
  static bool isChoiceValid(
    Character character,
    String talentId,
    List<String> focusIds,
  ) {
    final available = options(character, talentId);
    final taken = chosen(character, talentId);

    return focusIds.length == missingCount(character, talentId) &&
        focusIds.toSet().length == focusIds.length &&
        focusIds.every((id) => available.contains(id) && !taken.contains(id));
  }

  static Character addFocuses(
    Character character,
    String talentId,
    List<String> focusIds,
  ) {
    if (focusIds.isEmpty) return character;

    return character.copyWith(
      talentFocusIds: {
        ...character.talentFocusIds,
        talentId: [...chosen(character, talentId), ...focusIds],
      },
    );
  }
}
