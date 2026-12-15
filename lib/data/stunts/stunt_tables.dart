//lib/data/stunts/stunt_tables.dart

import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/stunts/stunt.dart';

// TODO: Add the exploration and roleplaying stunts, and then the talents that
// change them:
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

// The stunts the stunt points of a roll can buy, or null for a roll that
// generates none.
List<Stunt>? stuntTableFor(DiceRollType type) => switch (type) {
  DiceRollType.attack => combatStunts,
  DiceRollType.spellcasting => spellStunts,
  _ => null,
};

// A stunt table with the custom stunts of an NPC in it, cheapest first. Of
// the stunts with the same cost the custom ones come first.
List<Stunt> withCustomStunts(List<Stunt> table, List<Stunt> custom) {
  final costs = {
    for (final stunt in [...custom, ...table]) stunt.cost,
  }.toList()..sort();

  return [
    for (final cost in costs) ...[
      ...custom.where((stunt) => stunt.cost == cost),
      ...table.where((stunt) => stunt.cost == cost),
    ],
  ];
}
