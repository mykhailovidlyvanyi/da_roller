//lib/models/actions/combat_effect.dart

// When an effect ends.
// [nextTest] also ends with the next turn of the character, unused or not.
enum EffectDuration { nextAction, nextTest, round, nextTurn, encounter }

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
  heroicGesture('heroic_gesture', EffectDuration.encounter),
  defensiveStance('defensive_stance', EffectDuration.nextTurn, isStunt: true),
  manaShield('mana_shield', EffectDuration.nextTurn, isStunt: true),
  stayAware('stay_aware', EffectDuration.nextTest, isStunt: true);

  // The GameAction that gives the effect, or the Stunt when [isStunt]. Its name
  // is the name of the effect.
  final String actionId;
  final EffectDuration duration;

  final bool isStunt;

  const CombatEffectKind(this.actionId, this.duration, {this.isStunt = false});

  // The effect the stunt [stuntId] leaves on the one who performs it, or null.
  static CombatEffectKind? ofStunt(String stuntId) {
    for (final kind in values) {
      if (kind.isStunt && kind.actionId == stuntId) return kind;
    }
    return null;
  }
}

class CombatEffect {
  final CombatEffectKind kind;

  // The bonus the player chose for Guard Up: 1 or 2. Other effects work
  // theirs out from the talents, see CombatEffectService.
  final int amount;

  // Whether a turn has started since the effect did. One until the next test
  // lasts through that turn and ends with it.
  final bool isFromEarlierTurn;

  const CombatEffect(
    this.kind, {
    this.amount = 1,
    this.isFromEarlierTurn = false,
  });
}
