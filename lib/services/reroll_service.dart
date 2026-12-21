//lib/services/reroll_service.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/services/action_roll_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';
import 'package:da_roller/services/talents/talent_focus_service.dart';

typedef _TestRule = ({String focusId, String talentId, TalentLevel level});

// The rolls a talent lets the hero make again. The second result stands, so a
// reroll is never rerolled.
class RerollService {
  RerollService._();

  static const String oratoryId = 'oratory';

  static const List<_TestRule> _failedTests = [
    (
      focusId: 'dexterity_stealth',
      talentId: 'scouting',
      level: TalentLevel.novice,
    ),
    (
      focusId: 'perception_seeing',
      talentId: 'scouting',
      level: TalentLevel.master,
    ),
    (
      focusId: 'dexterity_lock_picking',
      talentId: 'thievery',
      level: TalentLevel.novice,
    ),
    (
      focusId: 'dexterity_traps',
      talentId: 'thievery',
      level: TalentLevel.expert,
    ),
    (
      focusId: 'perception_searching',
      talentId: 'thievery',
      level: TalentLevel.master,
    ),
    (
      focusId: 'dexterity_riding',
      talentId: 'riding',
      level: TalentLevel.master,
    ),
    (
      focusId: 'communication_persuasion',
      talentId: oratoryId,
      level: TalentLevel.novice,
    ),
  ];

  // The rules of every hero and those of the focuses the player chose.
  static Iterable<_TestRule> _failedTestsOf(Character character) => [
    ..._failedTests,
    for (final talentId in TalentFocusService.talentIds(character))
      for (final focusId in TalentFocusService.chosen(character, talentId))
        (
          focusId: focusId,
          talentId: talentId,
          level: TalentFocusService.levelOf(talentId),
        ),
  ];

  // Null when nothing lets [character] reroll [result].
  static RerollOffer? offerFor(Character character, DiceRollResult result) {
    if (result.roll.reroll != null) return null;

    bool has(String talentId, TalentLevel level) =>
        CharacterTalentService.hasLevel(character.talents, talentId, level);

    // A roll that can be made again whatever its result.
    RerollOffer? anyResult(String talentId) => has(talentId, TalentLevel.master)
        ? RerollOffer(
            result: result,
            sources: [
              (talentId: talentId, level: TalentLevel.master, focusId: null),
            ],
            onlyIfFailed: false,
          )
        : null;

    RerollOffer? failedTest(Iterable<_TestRule> rules, {bool asks = false}) {
      final sources = [
        for (final rule in rules)
          if (has(rule.talentId, rule.level))
            (
              talentId: rule.talentId,
              level: rule.level,
              focusId: asks ? rule.focusId : null,
            ),
      ];

      return sources.isEmpty || result.isSuccess == true
          ? null
          : RerollOffer(result: result, sources: sources, onlyIfFailed: true);
    }

    switch (result.roll.subject) {
      case InitiativeRollSubject() ||
          FocusRollSubject(focusId: ActionRollService.initiativeFocusId):
        return anyResult('quick_reflexes');
      case RestManaRollSubject():
        return anyResult('spirit_magic');
      case DamageRollSubject(:final MeleeWeapon weapon) when weapon.isTwoHanded:
        return anyResult('two_handed_style');
      case FocusRollSubject(:final focusId):
        return failedTest(
          _failedTestsOf(character).where((rule) => rule.focusId == focusId),
        );
      case AttributeRollSubject(:final attributeName):
        // With the focus the hero would have rolled it instead.
        final owned = {
          for (final attribute in character.attributes)
            for (final focus in attribute.focuses) focus.focusId,
        };

        return failedTest(
          _failedTestsOf(character).where(
            (rule) =>
                !owned.contains(rule.focusId) &&
                ClassLevelPowerService.focusAttribute(rule.focusId) ==
                    attributeName,
          ),
          asks: true,
        );
      default:
        return null;
    }
  }
}
