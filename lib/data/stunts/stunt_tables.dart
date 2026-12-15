//lib/data/stunts/stunt_tables.dart

import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/stunts/stunt.dart';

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
