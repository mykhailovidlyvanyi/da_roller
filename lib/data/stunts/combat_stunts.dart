//lib/data/stunts/combat_stunts.dart

import 'package:da_roller/models/stunts/stunt.dart';

// TODO: Show how talents and class powers change the effect of stunts (the
// costs they lower are in StuntCostService):
// - Thrown Weapon Style Master: Pierce Armor deals penetrating damage.
// - Unarmed Style Master: +2 to the attack roll of Disarm.
// - Polearm Style Expert: after the Activate action an opponent must win an
//   opposed attack roll to use Skirmish on the character.
// - Mounted Combat Style Master: Knock Prone cannot dismount the character.
// - Warrior level 17 (warrior_sweeping_dual_strike): Dual Strike with a melee
//   attack hits two secondary targets instead of one, all adjacent to the
//   character.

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
