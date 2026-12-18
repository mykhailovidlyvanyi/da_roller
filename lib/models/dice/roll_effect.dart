//lib/models/dice/roll_effect.dart

import 'package:da_roller/models/dice/dice_roll.dart';

// What an action or a spell in effect adds to a roll. [name] is shown.
typedef RollEffect = ({String name, int bonus, int extraDice});

extension RollEffectsOnRoll on DiceRoll {
  DiceRoll withEffects(Iterable<RollEffect> effects) => effects.fold(
    this,
    (roll, effect) => roll
        .withBonus(effect.bonus, effect.name)
        .withExtraDice(effect.extraDice),
  );
}
