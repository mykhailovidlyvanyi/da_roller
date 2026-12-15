//lib/services/spell_roll_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/spell.dart';

// The rolls of a spell:
// - the spellcasting roll: 3d6 + Magic + the focus of the spell's school,
//   which must equal or beat the target number of the spell;
// - the damage or healing roll of the spell, at its power step.
// Spellpower, which targets test against, is 10 + Magic + that focus.
class SpellRollService {
  const SpellRollService._();

  static const String magicAttribute = 'MAGIC';

  // The Magic focus of the school of the spell, such as magic_primal.
  static String focusId(Spell spell) => 'magic_${spell.school.name}';

  static int attributeValue(
    List<CharacterAttribute> attributes,
    String attributeName,
  ) {
    return attributes
            .firstWhereOrNull((attribute) => attribute.name == attributeName)
            ?.value ??
        0;
  }

  // Bonus of the character's focus in the school of the spell, or 0.
  static int focusBonus(Spell spell, List<CharacterAttribute> attributes) {
    final id = focusId(spell);

    return attributes
            .expand((attribute) => attribute.focuses)
            .where((focus) => focus.focusId == id)
            .map((focus) => focus.bonus)
            .maxOrNull ??
        0;
  }

  // What the spellcasting roll adds to 3d6: Magic and the school focus.
  static int castingModifier(Spell spell, List<CharacterAttribute> attributes) {
    return attributeValue(attributes, magicAttribute) +
        focusBonus(spell, attributes);
  }

  static int spellpower(Spell spell, List<CharacterAttribute> attributes) {
    return 10 + castingModifier(spell, attributes);
  }

  static DiceRoll createCastingRoll({
    required Spell spell,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
    int step = 0,
  }) {
    return DiceRoll(
      type: DiceRollType.spellcasting,
      diceCount: 3,
      targetNumber: spell.targetNumber,
      modifier: attributeValue(attributes, magicAttribute),
      modifierLabel: attributeLabel,
      extraModifier: focusBonus(spell, attributes),
      extraModifierLabel: focusLabel,
      subject: SpellcastingRollSubject(
        spell.id,
        step: step,
        spellName: spell.customName,
      ),
    );
  }

  // What the damage or healing roll adds to its dice at the step: the
  // attribute of the spell and its flat bonus.
  static int effectModifier(
    SpellRoll roll,
    List<CharacterAttribute> attributes,
  ) {
    final attribute = roll.attribute;

    return roll.bonus +
        (attribute == null ? 0 : attributeValue(attributes, attribute));
  }

  // The damage or healing roll at the power step, or null for a spell
  // without one. [subject] replaces the usual one, such as for the effect
  // of a magic mishap.
  static DiceRoll? createEffectRoll({
    required Spell spell,
    required int step,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String bonusLabel,
    DiceRollSubject? subject,
  }) {
    final roll = spell.rollAt(step);

    if (roll == null) return null;

    final attribute = roll.attribute;

    return DiceRoll(
      type: DiceRollType.damage,
      diceCount: roll.diceCount,
      modifier: attribute == null ? 0 : attributeValue(attributes, attribute),
      modifierLabel: attribute == null ? null : attributeLabel,
      extraModifier: roll.bonus == 0 ? null : roll.bonus,
      extraModifierLabel: bonusLabel,
      subject:
          subject ??
          SpellEffectRollSubject(
            spellId: spell.id,
            isHealing: roll.kind == SpellRollKind.healing,
            spellName: spell.customName,
          ),
    );
  }

  // The highest power step the character can cast now: the spell's own
  // limit, or for a spell without one the last step the Mana pays for.
  // Never below 0, so the weakest version always shows.
  static int highestStep(
    Spell spell, {
    required int availableMana,
    required int armorStrain,
  }) {
    final maxStep = spell.maxStep;

    if (maxStep != null) return maxStep;

    final stepCost = spell.scaling!.stepCost;
    final spare = availableMana - armorStrain - spell.manaCost;

    return spare < stepCost ? 0 : spare ~/ stepCost;
  }
}
