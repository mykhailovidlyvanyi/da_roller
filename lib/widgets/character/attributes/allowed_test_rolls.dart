//lib/widgets/character/attributes/allowed_test_rolls.dart

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/resistance/resistance_translations.dart';
import 'package:da_roller/l10n/app_localizations.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/services/armor_penalty_service.dart';
import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/character/attributes/attribute_rolls.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// A roll [character] may make for a test, with a [label] such as
// "Constitution (Stamina) +4".
typedef AllowedTestRoll = ({String key, String label, DiceRoll roll});

// The rolls a test of one of [focusIds] allows, as TargetTestService.highlightOf
// lights them: the focuses [character] has, and the attribute alone for others.
//
// TODO: Show on the button all that the roll adds. The roll is right, but the
// number on the button has no bonus of any effect: DmScreen._rollTest adds those of
// the actions (CombatEffectService.applyTo) and of the spells
// (ActiveSpellService.withTestEffects) to NpcTestsPanel.onRoll only once the button is tapped.
// CharacterSheet.testEffects has a part of the same problem, and so have the buttons against
// the spells from turn to turn (SpellTurnPanel).
// For example, an NPC under Anti-Magic Ward rolls with +5 against spellpower, and
// one under Daze with -1, but the button shows neither.
// To see it: put a hero mage and an NPC on the battle map, cast Anti-Magic Ward on
// the NPC as the game master, then cast Daze on it as the hero. The button in the
// panel of the tests has no +5. Tap it: the total of the roll has it.
List<AllowedTestRoll> allowedTestRolls(
  List<String> focusIds,
  Character character,
  AppLocalizations l10n,
) {
  final languageCode = l10n.localeName;
  final highlight = TargetTestService.highlightOf(
    focusIds,
    character.attributes,
  );

  int penaltyOf(CharacterAttribute attribute) => attribute.name == 'DEXTERITY'
      ? ArmorPenaltyService.dexterityPenalty(character)
      : 0;

  return [
    for (final attribute in character.attributes) ...[
      for (final focus in attribute.focuses)
        if (highlight.lightsFocusOf(focus.focusId))
          _labelled(
            focus.focusId,
            '${getAttributeName(attribute.name, languageCode)} '
            '(${getCharacterFocusName(focus.focusId, languageCode)})',
            focusRoll(attribute, focus, l10n, penalty: penaltyOf(attribute)),
          ),
      if (highlight.lightsValueOf(attribute))
        _labelled(
          attribute.name,
          getAttributeName(attribute.name, languageCode),
          attributeRoll(attribute, l10n, penalty: penaltyOf(attribute)),
        ),
    ],
  ];
}

// The same for a test against a spell, each once more with every resistance of
// [character]: the player tells whether it covers the spell.
List<AllowedTestRoll> allowedSpellTestRolls(
  List<String> focusIds,
  Character character,
  AppLocalizations l10n,
) {
  final rolls = allowedTestRolls(focusIds, character, l10n);

  return [
    ...rolls,
    for (final resistance in CharacterBackgroundService.resistances(character))
      for (final (:key, :label, :roll) in rolls)
        (
          key: '$key-${resistance.id}',
          label:
              '$label ${formatSignedModifier(resistance.bonus)} '
              '(${_resistanceName(resistance.id, l10n)})',
          roll: roll.withEffects([
            (
              name: _resistanceName(resistance.id, l10n),
              bonus: resistance.bonus,
              extraDice: 0,
              isPenetrating: false,
            ),
          ]),
        ),
  ];
}

String _resistanceName(String id, AppLocalizations l10n) =>
    l10n.resistanceTo(getResistanceName(id, l10n.localeName));

AllowedTestRoll _labelled(String key, String name, DiceRoll roll) => (
  key: key,
  label: '$name ${formatSignedModifier(roll.totalModifier)}',
  roll: roll,
);
