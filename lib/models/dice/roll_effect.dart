//lib/models/dice/roll_effect.dart

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/weapons/weapon.dart';

// What an action or a spell in effect adds to a roll. [name] is shown.
// [isPenetrating] when the bonus is damage that pierces armour by itself.
typedef RollEffect = ({
  String name,
  int bonus,
  int extraDice,
  bool isPenetrating,
});

// Nothing adds to the rolls of [weapon].
List<RollEffect> noRollEffects(Weapon weapon) => const [];

extension RollEffectsTotal on Iterable<RollEffect> {
  int get totalBonus => fold(0, (sum, effect) => sum + effect.bonus);
}

extension RollEffectsOnRoll on DiceRoll {
  DiceRoll withEffects(Iterable<RollEffect> effects) => effects.fold(
    this,
    (roll, effect) => roll
        .withBonus(effect.bonus, effect.name)
        .withExtraDice(effect.extraDice)
        .withPenetratingBonus(effect.isPenetrating ? effect.bonus : 0),
  );
}
