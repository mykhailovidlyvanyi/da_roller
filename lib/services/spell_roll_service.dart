//lib/services/spell_roll_service.dart

import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/models/table/cast_test.dart';

// The rolls of a spell:
// - the spellcasting roll: 3d6 + Magic + the focus of the spell's school,
//   which must equal or beat the target number of the spell;
// - the damage or healing roll of the spell, at its power step.
// Spellpower, which targets test against, is 10 + Magic + that focus.
class SpellRollService {
  const SpellRollService._();

  static const String magicAttribute = 'MAGIC';
  static const String willpowerAttribute = 'WILLPOWER';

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

  // The damage of the first [dice] dice of [result], with all its modifiers,
  // as a target takes it who gets only a share of one roll.
  static int damageOfFirstDice(DiceRollResult result, int dice) {
    final share = result.diceResults
        .take(dice < 0 ? 0 : dice)
        .fold(0, (sum, die) => sum + die);

    return share + result.roll.totalModifier;
  }

  // What a target takes of [result], the roll of [spellRoll] all the targets of a
  // cast share. [dice] is how many of its dice are theirs, all when null, and
  // [resisted] what passing the test left them, null for one who failed it. A
  // lesser damage takes the first dice of the same roll and only its own bonuses,
  // with those of the effects on the roll. Null for one who takes nothing.
  static DamageShare? shareOf(
    DiceRollResult result, {
    required SpellRoll spellRoll,
    required List<CharacterAttribute> attributes,
    ResistedEffect? resisted,
    int? dice,
  }) {
    final own = dice ?? result.diceResults.length;

    return switch (resisted) {
      null || SameDamage() => (dice: own, bonus: 0),
      NoDamage() => null,
      OneDieLess() => (dice: own - 1, bonus: 0),
      ReducedDamage(:final roll) => (
        dice: own - spellRoll.diceCount + roll.diceCount,
        bonus:
            effectModifier(roll, attributes) -
            effectModifier(spellRoll, attributes),
      ),
    };
  }

  // The damage of half the Magic of the caster, rounded down.
  static int halfMagic(int magic) => max(0, magic) ~/ 2;

  // The damage [share] is of [result], see [shareOf].
  static int damageOfShare(DiceRollResult result, DamageShare share) =>
      max(0, damageOfFirstDice(result, share.dice) + share.bonus);

  // The damage or healing roll at the power step, or null for a spell
  // without one. [subject] replaces the usual one, such as for the effect
  // of a magic mishap, and [roll] the dice of the step, such as the lesser
  // damage of a target who resisted the spell.
  static DiceRoll? createEffectRoll({
    required Spell spell,
    required int step,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String bonusLabel,
    DiceRollSubject? subject,
    SpellRoll? roll,
    int? castDragonDie,
    String dragonDieLabel = '',
  }) {
    roll ??= spell.rollAt(step);

    if (roll == null) return null;

    final attribute = roll.attribute;
    // The Dragon Die of the cast, when the roll adds it and it is known.
    final dragonDie = roll.addsCastDragonDie ? castDragonDie ?? 0 : 0;
    final extra = roll.bonus + dragonDie;

    return DiceRoll(
      type: DiceRollType.damage,
      diceCount: roll.diceCount,
      modifier: attribute == null ? 0 : attributeValue(attributes, attribute),
      modifierLabel: attribute == null ? null : attributeLabel,
      extraModifier: extra == 0 ? null : extra,
      extraModifierLabel: roll.bonus == 0 && dragonDie != 0
          ? dragonDieLabel
          : bonusLabel,
      subject:
          subject ??
          SpellEffectRollSubject(
            spellId: spell.id,
            isHealing: roll.kind == SpellRollKind.healing,
            isMana: roll.kind.isMana,
            spellName: spell.customName,
          ),
    );
  }
}
