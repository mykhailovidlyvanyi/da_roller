//lib/data/stunts/stunt_tables.dart

import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/stunts/stunt.dart';

// TODO: Add the exploration and roleplaying stunts, and then the talents
// and class powers that change them:
// - Carousing Master: Flirt or Tower of Will, as chosen, for 3 SP instead of 4
//   and +1 to its opposed roll.
// - Intrigue Expert: And Another Thing for 1 SP instead of 2 and +1 to the
//   tests it allows.
// - Intrigue Master: Stunned Silence for 2 SP instead of 3, and it can start a
//   combat encounter with the others surprised.
// - Observation Expert: That Makes Me Wonder for 2 SP instead of 3.
// - Observation Master: That's Just Wrong for 2 SP instead of 3, with +2
//   instead of +1.
// - Oratory Expert: Sway the Crowd affects three more people instead of one.
// - Rogue level 6 (rogue_that_makes_me_wonder_bonus): That Makes Me Wonder for
//   2 SP instead of 3.
// - Rogue level 13 (rogue_with_a_flourish_bonus): With a Flourish for 3 SP
//   instead of 4.

// The stunts the stunt points of a roll can buy, or null for a roll that
// generates none.
List<Stunt>? stuntTableFor(DiceRollType type) => switch (type) {
  DiceRollType.attack => combatStunts,
  DiceRollType.spellcasting => spellStunts,
  _ => null,
};

// A stunt table with the stunts only its character has in it, custom ones of
// an NPC or those of a class power, cheapest first. Of the stunts with the
// same cost the own ones come first.
List<Stunt> withOwnStunts(List<Stunt> table, List<Stunt> own) {
  final costs = {
    for (final stunt in [...own, ...table]) stunt.cost,
  }.toList()..sort();

  return [
    for (final cost in costs) ...[
      ...own.where((stunt) => stunt.cost == cost),
      ...table.where((stunt) => stunt.cost == cost),
    ],
  ];
}
