//lib/widgets/character/common/roll_numbers.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// The numbers of rolls as they will be rolled, effects included. A number that
// effects raised is green, one they lowered is red, and any other keeps the
// color of the text around it.

// A part of a number, such as "+2" of "Focus". [change] is what an effect does
// to it: above 0 is good, below 0 is bad, and 0 is for what is no effect.
typedef NumberSource = ({String value, String label, int change});

TextStyle? changeStyle(int change) =>
    change == 0 ? null : TextStyle(color: AppColors.ofChange(change));

TextSpan modifierSpan(DiceRoll roll, List<RollEffect> effects) {
  final total = roll.withEffects(effects).totalModifier;

  return TextSpan(
    text: formatSignedModifier(total),
    style: changeStyle(total - roll.totalModifier),
  );
}

// "2d6 + 3". An extra die outweighs any modifier.
TextSpan damageSpan(DiceRoll roll, List<RollEffect> effects) {
  final changed = roll.withEffects(effects);
  final extraDice = changed.diceCount - roll.diceCount;

  return TextSpan(
    text: formatDamage(
      changed.diceCount,
      changed.totalModifier,
      sides: changed.diceSides,
    ),
    style: changeStyle(
      extraDice != 0 ? extraDice : changed.totalModifier - roll.totalModifier,
    ),
  );
}

// [text] with the color of [change] on [number], the last one like it there.
TextSpan numberSpan(String text, int number, int change) {
  final start = text.lastIndexOf('$number');
  if (change == 0 || start < 0) return TextSpan(text: text);

  final end = start + '$number'.length;
  return TextSpan(
    children: [
      TextSpan(text: text.substring(0, start)),
      TextSpan(text: text.substring(start, end), style: changeStyle(change)),
      TextSpan(text: text.substring(end)),
    ],
  );
}

// What the modifier of a roll is made of, the effects last. [attributeName]
// names the first part instead of its general label.
List<NumberSource> rollSources(
  DiceRoll roll,
  List<RollEffect> effects, {
  required String? attributeName,
  required String languageCode,
}) => [
  for (final (value, label) in [
    (
      roll.modifier,
      attributeName == null
          ? roll.modifierLabel
          : getAttributeName(attributeName, languageCode),
    ),
    (roll.extraModifier ?? 0, roll.extraModifierLabel),
    (roll.bonusModifier ?? 0, roll.bonusModifierLabel),
  ])
    if (value != 0)
      (value: formatSignedModifier(value), label: label ?? '', change: 0),
  for (final (:name, :bonus, :extraDice, isPenetrating: _) in effects) ...[
    if (bonus != 0)
      (value: formatSignedModifier(bonus), label: name, change: bonus),
    if (extraDice != 0)
      (
        value: '+${extraDice}d${roll.diceSides}',
        label: name,
        change: extraDice,
      ),
  ],
];

// " (+3 Strength, +2 Focus, +1 Aiming)", or nothing without sources.
List<InlineSpan> sourceSpans(List<NumberSource> sources) => [
  for (final (index, (:value, :label, :change)) in sources.indexed) ...[
    TextSpan(text: index == 0 ? ' (' : ', '),
    TextSpan(text: value, style: changeStyle(change)),
    TextSpan(text: ' $label'),
  ],
  if (sources.isNotEmpty) const TextSpan(text: ')'),
];
