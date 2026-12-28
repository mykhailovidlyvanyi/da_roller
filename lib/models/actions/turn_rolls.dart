//lib/models/actions/turn_rolls.dart

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// A cast by its DiceRollResult.id, with the tests it asked for, by TestRequest.id.
typedef AwaitedCast = ({String rollId, List<String> testIds});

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
  // Spell.secondaryTargets, or all those in its area, see Spell.area.
  final Map<String, List<RollTarget>> spellSecondaries = {};

  // The Dragon Die of the last cast of a spell, for the damage that adds it.
  final Map<String, int> castDragonDice = {};

  // Who the last cast of a spell was made against: its damage or healing is
  // rolled against the same one.
  final Map<String, RollTarget> spellTargets = {};

  // The last cast of a spell, while the test of its target is open. A new turn
  // keeps it, as it keeps the test.
  final Map<String, AwaitedCast> casts = {};

  // Where the token of an NPC stood when the turn started, or when it first
  // acted later. The battle map sets it.
  HexCell? turnStart;

  // Grows with every turn, see ActionsSection.
  int turnNumber = 0;

  // Forgets the last cast of a spell.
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
    attacks.takeFrom(other.attacks);
    expertStrike = other.expertStrike;
    stuntsAwaited = other.stuntsAwaited;
    turnStart = other.turnStart;
  }

  void startTurn() {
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
