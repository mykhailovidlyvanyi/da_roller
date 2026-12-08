//lib/models/dice/dice_roll.dart

enum DiceRollType {
  attribute,
  attack,
  damage,
  simple3d6roll,
  simple2d6roll,
  simple1d6roll,
  attributeGeneration,
}

class DiceRoll {
  final DiceRollType type;
  final int diceCount;
  final int modifier;
  final String? modifierLabel;

  // A second modifier shown apart from the first one, for example the bonus
  // of a focus next to the attribute value.
  final int? extraModifier;
  final String? extraModifierLabel;

  final int? targetDieIndex;

  const DiceRoll({
    required this.type,
    required this.diceCount,
    this.modifier = 0,
    this.modifierLabel,
    this.extraModifier,
    this.extraModifierLabel,
    this.targetDieIndex,
  }) : assert(diceCount > 0),
       assert(
         type != DiceRollType.simple1d6roll ||
             (diceCount == 1 &&
                 targetDieIndex != null &&
                 targetDieIndex >= 0 &&
                 targetDieIndex < 3),
       );

  int get totalModifier => modifier + (extraModifier ?? 0);
}
