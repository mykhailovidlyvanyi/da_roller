//lib/widgets/character/attributes/attribute_rolls.dart

import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';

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
