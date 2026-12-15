//lib/models/actions/combat_effect.dart

// When an effect ends.
enum EffectDuration { nextAction, round, nextTurn, encounter }

// What an action leaves in effect after it is taken. Kept in saved characters
// by name.
enum CombatEffectKind {
  aim('aim', EffectDuration.nextAction),
  guardUp('guard_up', EffectDuration.round),
  defend('defend', EffectDuration.nextTurn),
  allOutAttack('all_out_attack', EffectDuration.nextTurn),
  standFirm('stand_firm', EffectDuration.nextTurn),
  pressTheAttack('press_the_attack', EffectDuration.nextTurn),
  prepare('prepare', EffectDuration.nextTurn),
  singleWeapon('single_weapon_stance', EffectDuration.encounter),
  dualWeaponAttack('dual_weapon_stance', EffectDuration.encounter),
  dualWeaponDefence('dual_weapon_stance', EffectDuration.encounter),
  polearm('polearm_stance', EffectDuration.encounter),
  heroicGesture('heroic_gesture', EffectDuration.encounter);

  // The GameAction that gives the effect. Its name is the name of the effect.
  final String actionId;
  final EffectDuration duration;

  const CombatEffectKind(this.actionId, this.duration);
}

class CombatEffect {
  final CombatEffectKind kind;

  // The bonus the player chose for Guard Up: 1 or 2. Other effects work
  // theirs out from the talents, see CombatEffectService.
  final int amount;

  const CombatEffect(this.kind, {this.amount = 1});
}
