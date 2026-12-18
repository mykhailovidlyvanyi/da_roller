//lib/models/spells/magic_mishap.dart

import 'package:da_roller/models/spells/spell.dart';

// The results of the Magic Mishaps table, by the dragon die of the failed
// Willpower test.
enum MagicMishapEffect {
  manaDrain,
  manaBurn,
  backlash,
  wrongTarget,
  lostInFade,
  torment;

  // The table row for a dragon die from 1 to 6.
  static MagicMishapEffect fromDragonDie(int dragonDie) {
    if (dragonDie < 1 || dragonDie > 6) {
      throw ArgumentError('A dragon die is between 1 and 6: $dragonDie.');
    }

    return values[dragonDie - 1];
  }

  int get dragonDie => index + 1;
}

// A magic mishap of a spell: the spell failed to cast with 1 on the dragon
// die. [step] is the power step it was cast at.
class MagicMishap {
  final Spell spell;
  final int step;

  // What a talent takes off the cost.
  final int discount;

  const MagicMishap({required this.spell, this.step = 0, this.discount = 0});

  // The Mana the spell cost at its power step, armor strain not included.
  // Paying it again keeps the mage on their feet.
  int get manaCost => spell.manaCostAt(step) - discount;

  // What Mana Drain and Mana Burn take: twice the cost.
  int get penalty => manaCost * 2;
}
