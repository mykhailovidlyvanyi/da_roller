//lib/widgets/character/attributes/attribute_rolls.dart

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// What the tests of an attribute get on top of its value: the armour [penalty]
// and the effects of actions. Only to show: the rolls below take the penalty
// alone, the effects are added to every roll of the sheet later.
// Null when nothing changes.
({int total, String tooltip})? testChange(
  AppLocalizations l10n, {
  required int penalty,
  required List<RollEffect> effects,
}) {
  final total = effects.fold(-penalty, (sum, effect) => sum + effect.bonus);
  if (total == 0) return null;

  return (
    total: total,
    tooltip: [
      if (penalty > 0) l10n.armorDexterityPenaltyTooltip(penalty),
      for (final effect in effects)
        '${effect.name}: '
            '${l10n.effectTests(formatSignedModifier(effect.bonus))}',
    ].join('\n'),
  );
}

// A test of the attribute: 3d6 plus the attribute value, less [penalty]
// (the armour penalty to Dexterity, see ArmorPenaltyService).
DiceRoll attributeRoll(
  CharacterAttribute attribute,
  AppLocalizations l10n, {
  int penalty = 0,
}) {
  return DiceRoll(
    type: DiceRollType.attribute,
    diceCount: 3,
    modifier: attribute.value - penalty,
    modifierLabel: l10n.attribute,
    subject: AttributeRollSubject(attribute.name),
  );
}

// A focus test adds the bonus of the focus to the attribute value.
DiceRoll focusRoll(
  CharacterAttribute attribute,
  CharacterFocusAssignment focus,
  AppLocalizations l10n, {
  int penalty = 0,
}) {
  return DiceRoll(
    type: DiceRollType.attribute,
    diceCount: 3,
    modifier: attribute.value - penalty,
    modifierLabel: l10n.attribute,
    extraModifier: focus.bonus,
    extraModifierLabel: l10n.focus,
    subject: FocusRollSubject(
      attributeName: attribute.name,
      focusId: focus.focusId,
    ),
  );
}
