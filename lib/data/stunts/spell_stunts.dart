//lib/data/stunts/spell_stunts.dart

import 'package:da_roller/models/stunts/stunt.dart';

// TODO: Show the effect of Primal Magic Master: with a Primal spell the extra
// damage of Mighty Spell can hit more targets, for 1 SP each.

// Spell stunts in the order of the rulebook table, cheapest first. Bought
// with the stunt points of a successful spellcasting roll.
const List<Stunt> spellStunts = [
  Stunt(id: 'powerful_casting', cost: 1, isScalable: true, maxCost: 3),
  Stunt(id: 'skillful_casting', cost: 2),
  Stunt(id: 'mighty_spell', cost: 2),
  Stunt(id: 'mana_shield', cost: 3),
  Stunt(id: 'fast_casting', cost: 4),
  Stunt(id: 'imposing_spell', cost: 4),
];
