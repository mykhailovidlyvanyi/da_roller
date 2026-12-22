//lib/services/magic_mishap_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/magic_mishap.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/character_spell_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';

// Magic mishaps: a spell with a prerequisite whose casting roll fails with 1
// on the dragon die. The mage then tests Willpower (Self-Discipline) against
// the target number of the spell. On a success the mage only falls prone,
// unless they pay the cost of the spell again. On a failure the dragon die
// of that test picks a row of the Magic Mishaps table.
class MagicMishapService {
  const MagicMishapService._();

  static const int dragonDieIndex = 2;

  // The Dragon Die of a roll of three dice, or null for another roll.
  static int? dragonDieOf(DiceRollResult result) =>
      result.diceResults.length > dragonDieIndex
      ? result.diceResults[dragonDieIndex]
      : null;

  static const String willpowerAttribute = 'WILLPOWER';
  static const String selfDisciplineFocus = 'willpower_self_discipline';
  static const String faithFocus = 'willpower_faith';

  // Torment: the Willpower test against possession.
  static const int tormentTargetNumber = 13;

  // Torment: a Willpower test every two minutes of the trance, so 7
  // minutes give 3 tests. 2d6 minutes always give at least one.
  static int tormentTestCount(int tranceMinutes) => tranceMinutes ~/ 2;

  // The mishap of a spellcasting roll, or null when there is none.
  // [cheaperSchools] are those a talent of the mage makes cheaper.
  static MagicMishap? fromCastingRoll(
    DiceRollResult result, {
    Set<SpellSchool> cheaperSchools = const {},
  }) {
    final subject = result.roll.subject;

    if (subject is! SpellcastingRollSubject) return null;
    if (result.isSuccess != false) return null;
    if (result.diceResults.length <= dragonDieIndex) return null;
    if (result.diceResults[dragonDieIndex] != 1) return null;

    final spell = CharacterSpellService.findById(subject.spellId);

    // Spells without a prerequisite never cause a mishap.
    if (spell == null || spell.prerequisites.isEmpty) return null;

    return MagicMishap(
      spell: spell,
      step: subject.step,
      discount: OwnBonusService.manaDiscount(
        spell,
        subject.step,
        cheaperSchools,
      ),
    );
  }

  // The table row for the failed Willpower test.
  static MagicMishapEffect effectOf(DiceRollResult willpowerTest) {
    return MagicMishapEffect.fromDragonDie(
      willpowerTest.diceResults[dragonDieIndex],
    );
  }

  static int focusBonus(List<CharacterAttribute> attributes, String focusId) {
    return attributes
            .expand((attribute) => attribute.focuses)
            .where((focus) => focus.focusId == focusId)
            .map((focus) => focus.bonus)
            .maxOrNull ??
        0;
  }

  static DiceRoll _willpowerTest({
    required String focusId,
    required int targetNumber,
    required MagicMishapRollSubject subject,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
  }) {
    return DiceRoll(
      type: DiceRollType.attribute,
      diceCount: 3,
      targetNumber: targetNumber,
      modifier: SpellRollService.attributeValue(attributes, willpowerAttribute),
      modifierLabel: attributeLabel,
      extraModifier: focusBonus(attributes, focusId),
      extraModifierLabel: focusLabel,
      subject: subject,
    );
  }

  // Willpower (Self-Discipline) against the target number of the spell.
  static DiceRoll selfDisciplineTest({
    required MagicMishap mishap,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
  }) {
    return _willpowerTest(
      focusId: selfDisciplineFocus,
      targetNumber: mishap.spell.targetNumber,
      subject: MagicMishapRollSubject(
        spellId: mishap.spell.id,
        kind: MagicMishapRollKind.selfDiscipline,
      ),
      attributes: attributes,
      attributeLabel: attributeLabel,
      focusLabel: focusLabel,
    );
  }

  // Willpower (Faith or Self-Discipline) against TN 13, for Torment.
  static DiceRoll tormentTest({
    required MagicMishap mishap,
    required bool faith,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
  }) {
    return _willpowerTest(
      focusId: faith ? faithFocus : selfDisciplineFocus,
      targetNumber: tormentTargetNumber,
      subject: MagicMishapRollSubject(
        spellId: mishap.spell.id,
        kind: faith
            ? MagicMishapRollKind.tormentFaith
            : MagicMishapRollKind.tormentSelfDiscipline,
      ),
      attributes: attributes,
      attributeLabel: attributeLabel,
      focusLabel: focusLabel,
    );
  }

  // 1d6 rounds without spells, for Backlash.
  static DiceRoll backlashRoundsRoll(MagicMishap mishap) {
    return DiceRoll(
      type: DiceRollType.simple1d6roll,
      diceCount: 1,
      targetDieIndex: 0,
      subject: MagicMishapRollSubject(
        spellId: mishap.spell.id,
        kind: MagicMishapRollKind.backlashRounds,
      ),
    );
  }

  // 2d6 minutes in the Fade, for Lost in the Fade and Torment.
  static DiceRoll tranceMinutesRoll(MagicMishap mishap) {
    return DiceRoll(
      type: DiceRollType.simple2d6roll,
      diceCount: 2,
      subject: MagicMishapRollSubject(
        spellId: mishap.spell.id,
        kind: MagicMishapRollKind.tranceMinutes,
      ),
    );
  }

  // The damage or healing of the spell at its power step, against the
  // wrong target. Null for a spell without one.
  static DiceRoll? wrongTargetRoll({
    required MagicMishap mishap,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String bonusLabel,
  }) {
    final roll = mishap.spell.rollAt(mishap.step);

    if (roll == null) return null;

    return SpellRollService.createEffectRoll(
      spell: mishap.spell,
      step: mishap.step,
      attributes: attributes,
      attributeLabel: attributeLabel,
      bonusLabel: bonusLabel,
      subject: MagicMishapRollSubject(
        spellId: mishap.spell.id,
        kind: roll.kind == SpellRollKind.healing
            ? MagicMishapRollKind.wrongTargetHealing
            : MagicMishapRollKind.wrongTargetDamage,
      ),
    );
  }

  // Whether the mage has the Mana to pay the cost again and stay standing.
  static bool canAvoidFall(MagicMishap mishap, CharacterCombat combat) {
    return combat.availableMana >= mishap.manaCost;
  }

  // The Mana Mana Drain takes: twice the cost, never more than the mage has.
  static int manaDrain(MagicMishap mishap, CharacterCombat combat) {
    final available = combat.availableMana;

    return mishap.penalty < available ? mishap.penalty : available;
  }

  // The Health Mana Burn takes: twice the cost, never more than the mage
  // has, bonus Health included.
  static int manaBurn(MagicMishap mishap, CharacterCombat combat) {
    final available = combat.bonusHealth + combat.currentHealth;

    return mishap.penalty < available ? mishap.penalty : available;
  }
}
