//lib/models/actions/turn_rolls.dart

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// What a character rolled this turn, so the damage and healing buttons know
// whether it is their time and whom they are rolled against. The spells are
// by their ids.
class TurnRolls {
  // The power steps of the spells, see SpellCasting. A new turn keeps them.
  final Map<String, int> spellSteps = {};

  // The trade of Expert Strike, see ExpertStrikeService. A new turn keeps it.
  int expertStrike = 0;

  final attacks = TurnAttacks();

  // The last attack or cast, while its stunt points wait for another device to
  // tell whether it hit, see DiceRoll.askedAttackId. A new turn keeps it, as it
  // keeps the attack itself.
  DiceRollResult? stuntsAwaited;

  // See SpellCasting.effectStages.
  final Map<String, EffectRollStage> spellStages = {};

  // Who the last cast of a spell went on to after its first target, see
  // Spell.secondaryTargets.
  final Map<String, List<RollTarget>> spellSecondaries = {};

  // The Dragon Die of the last cast of a spell, for the damage that adds it.
  final Map<String, int> castDragonDice = {};

  // Who the last cast of a spell was made against: its damage or healing is
  // rolled against the same one.
  final Map<String, RollTarget> spellTargets = {};

  // What the last cast of a spell took, while the test of its target is open. A
  // new turn keeps it, as it keeps the test.
  final Map<String, SpentAction> casts = {};

  // The last shot of each weapon that has to be reloaded, by DiceRollResult.id.
  final Map<String, String> lastShots = {};

  // The effects bought with stunt points, each with the roll that gave the
  // points last, by DiceRollResult.id. A cast and its points may wait longer
  // than a turn.
  final Map<CombatEffectKind, String> stuntEffects = {};

  // What the cancelled attacks and casts had started: the effects, and the spells
  // by DiceRollResult.id. A later one that ended them does not bring them back
  // when it is cancelled too.
  final Set<CombatEffect> cancelledEffects = Set.identity();
  final Set<String> cancelledCasts = {};

  // Grows with every action, and with a walk that takes one, to tell whether an
  // attack was the last.
  int actionsMade = 0;

  // Grows with every test, those of attacks and casts too.
  int testsMade = 0;

  // The cancelled Charges whose token is back where it stood, so their action
  // comes back. The table may tell it when the sheet is closed, so they wait
  // here for the next one, see [onTokenBack].
  final List<SpentAction> tokensBack = [];

  // Set by the open sheet.
  void Function()? onTokenBack;

  void addTokenBack(SpentAction spent) {
    tokensBack.add(spent);
    onTokenBack?.call();
  }

  // Does [walk] with [combat] and counts it when it takes an action.
  void countWalk(CharacterCombat combat, void Function() walk) {
    final before = (combat.majorActionsUsed, combat.minorActionsUsed);
    walk();
    if ((combat.majorActionsUsed, combat.minorActionsUsed) != before) {
      actionsMade++;
    }
  }

  // Where the token of an NPC stood when the turn started, or when it first
  // acted later. The battle map sets it.
  HexCell? turnStart;

  // Grows with every turn, see ActionsSection.
  int turnNumber = 0;

  // Grows with the turns that take a round off the spells: the first one of an
  // encounter does not.
  int roundsPassed = 0;

  // Takes back the last cast of a spell.
  void forgetCast(String spellId) {
    casts.remove(spellId);
    spellStages.remove(spellId);
    spellTargets.remove(spellId);
    spellSecondaries.remove(spellId);
    castDragonDice.remove(spellId);
  }

  // To bring back with [restore].
  TurnRolls copy() => TurnRolls()
    .._takeFrom(this)
    ..turnNumber = turnNumber;

  // Goes back to [earlier], a [copy] of this, as the open sheet keeps this one. The
  // turn gets a number of its own: a walk the table tells of later is not of it.
  void restore(TurnRolls earlier) {
    _takeFrom(earlier);
    turnNumber++;
  }

  void _takeFrom(TurnRolls other) {
    void take<K, V>(Map<K, V> own, Map<K, V> others) => own
      ..clear()
      ..addAll(others);

    take(spellSteps, other.spellSteps);
    take(spellStages, other.spellStages);
    take(spellSecondaries, other.spellSecondaries);
    take(castDragonDice, other.castDragonDice);
    take(spellTargets, other.spellTargets);
    take(casts, other.casts);
    take(lastShots, other.lastShots);
    take(stuntEffects, other.stuntEffects);
    attacks.takeFrom(other.attacks);
    cancelledEffects
      ..clear()
      ..addAll(other.cancelledEffects);
    cancelledCasts
      ..clear()
      ..addAll(other.cancelledCasts);
    tokensBack
      ..clear()
      ..addAll(other.tokensBack);
    expertStrike = other.expertStrike;
    stuntsAwaited = other.stuntsAwaited;
    actionsMade = other.actionsMade;
    testsMade = other.testsMade;
    turnStart = other.turnStart;
    roundsPassed = other.roundsPassed;
  }

  void startTurn({bool passesRound = true}) {
    if (passesRound) roundsPassed++;
    endTurn();
    turnStart = null;
    turnNumber++;
  }

  // The hits and the casts of the turn are over: their damage may still be rolled,
  // but it is dealt to nobody.
  void endTurn() {
    spellStages.clear();
    attacks.endTurn();
    spellSecondaries.clear();
    castDragonDice.clear();
    spellTargets.clear();
  }
}
