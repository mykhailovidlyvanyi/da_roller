//lib/data/stunts/combat_stunts.dart

import 'package:da_roller/models/stunts/stunt.dart';

// TODO: Lower stunt costs from talents and class powers:
// - Weapon and Shield Style Expert: Defensive Stance for 1 SP.
// - Pierce Armor for 1 SP: rogue power rogue_pierce_armor_bonus, and
//   Polearm Style Master with a military fork or a two-handed spear.
// - Thrown Weapon Style Master: Pierce Armor deals penetrating damage.

// Combat stunts in the order of the rulebook table, cheapest first.
const List<Stunt> combatStunts = [
  Stunt(id: 'skirmish', cost: 1, isScalable: true),
  Stunt(id: 'rapid_reload', cost: 1),
  Stunt(id: 'stay_aware', cost: 1),
  Stunt(id: 'knock_prone', cost: 2),
  Stunt(id: 'defensive_stance', cost: 2),
  Stunt(id: 'disarm', cost: 2),
  Stunt(id: 'mighty_blow', cost: 2),
  Stunt(id: 'pierce_armor', cost: 2),
  Stunt(id: 'taunt', cost: 2),
  Stunt(id: 'threaten', cost: 2),
  Stunt(id: 'lightning_attack', cost: 3),
  Stunt(id: 'dual_strike', cost: 4),
  Stunt(id: 'seize_the_initiative', cost: 4),
  Stunt(id: 'lethal_blow', cost: 5),
];
