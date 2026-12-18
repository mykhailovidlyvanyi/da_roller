//lib/services/action_roll_service.dart

import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/damage_roll_service.dart';
import 'package:da_roller/services/magic_mishap_service.dart';

// The rolls of an action: those of its weapon with what the action adds, or
// its focus test.
//
// A roll shows three modifiers, all taken by the weapon rolls, so the bonus of
// the action shares the last one and its label names both.
class ActionRollService {
  ActionRollService._();

  static DiceRoll attackRoll({
    required ActionAttack attack,
    required List<CharacterAttribute> attributes,
    required String actionName,
    required String attributeLabel,
    required String focusLabel,
    required String weaponBonusLabel,
  }) {
    final roll = AttackRollService.createAttackRoll(
      weapon: attack.weapon,
      attributes: attributes,
      attributeLabel: attributeLabel,
      focusLabel: focusLabel,
      weaponBonusLabel: weaponBonusLabel,
      givesStuntPoints: attack.givesStuntPoints,
    );

    return roll.withBonus(attack.attackBonus, actionName);
  }

  // Null when the action rolls no damage.
  static DiceRoll? damageRoll({
    required ActionAttack attack,
    required List<CharacterAttribute> attributes,
    required String actionName,
    required String attributeLabel,
    required String weaponBonusLabel,
  }) {
    if (!attack.rollsDamage) return null;

    final roll = DamageRollService.createDamageRoll(
      weapon: attack.weapon,
      attributes: attributes,
      attributeLabel: attributeLabel,
      weaponBonusLabel: weaponBonusLabel,
    );

    return DiceRoll(
      type: roll.type,
      diceCount: roll.diceCount + attack.extraDamageDice,
      diceSides: roll.diceSides,
      modifier: attack.halvesDamageAttribute
          ? (roll.modifier / 2).floor()
          : roll.modifier,
      modifierLabel: roll.modifierLabel,
      extraModifier: roll.extraModifier,
      extraModifierLabel: roll.extraModifierLabel,
      bonusModifier: roll.bonusModifier,
      bonusModifierLabel: roll.bonusModifierLabel,
      subject: roll.subject,
    ).withBonus(attack.damageBonus, actionName);
  }

  static const String initiativeFocusId = 'dexterity_initiative';

  // Dexterity, with the Initiative focus when the character has it.
  static DiceRoll initiativeRoll({
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
  }) => testRoll(
    test: const ActionTest(initiativeFocusId),
    attributes: attributes,
    attributeLabel: attributeLabel,
    focusLabel: focusLabel,
    subject: const InitiativeRollSubject(),
  );

  static DiceRoll testRoll({
    required ActionTest test,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
    DiceRollSubject? subject,
  }) {
    final attributeName = testAttributeName(test);
    final attribute = attributes.firstWhereOrNull(
      (attribute) => attribute.name == attributeName,
    );
    final focus = attribute?.focuses
        .where((focus) => focus.focusId == test.focusId)
        .map((focus) => focus.bonus)
        .maxOrNull;

    return DiceRoll(
      type: DiceRollType.attribute,
      diceCount: 3,
      modifier: attribute?.value ?? 0,
      modifierLabel: attributeLabel,
      extraModifier: focus,
      extraModifierLabel: focusLabel,
      targetNumber: test.targetNumber,
      subject:
          subject ??
          FocusRollSubject(attributeName: attributeName, focusId: test.focusId),
    );
  }

  // Health an ally regains from a Heal action: the dragon die, counted more
  // than once with Surgery, plus Cunning. Null when the test failed or heals
  // nobody.
  static ({int dragonDie, int multiplier, int cunning, int total})? healing({
    required ActionTest test,
    required DiceRollResult result,
  }) {
    final multiplier = test.healingMultiplier;
    if (multiplier == null || result.isSuccess != true) return null;

    final dragonDie = result.diceResults[MagicMishapService.dragonDieIndex];
    final cunning = result.roll.modifier;

    return (
      dragonDie: dragonDie,
      multiplier: multiplier,
      cunning: cunning,
      total: max(0, dragonDie * multiplier + cunning),
    );
  }

  // The attribute of the test, such as CUNNING.
  static String testAttributeName(ActionTest test) => focuses
      .firstWhere((focus) => focus.id == test.focusId)
      .attribute
      .toUpperCase();
}
