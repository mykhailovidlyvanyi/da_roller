//lib/models/character/combat_stat.dart

// Numbers of the combat block the app works out, which the player may change
// by hand (see CharacterCombat.customValue).
enum CombatStat {
  defence,
  meleeDefence,
  shieldBonus,
  armorRating,

  // Shown and changed as a negative number: +1 makes the penalty smaller.
  armorPenalty,
  armorStrain,
  speed,
  charge,
  run,
}
