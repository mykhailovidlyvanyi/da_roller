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
