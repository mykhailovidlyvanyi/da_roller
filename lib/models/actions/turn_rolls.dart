//lib/models/actions/turn_rolls.dart

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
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

  // Where the token of an NPC stood when the turn started, or when it first
  // acted later. The battle map sets it.
  HexCell? turnStart;

  // Grows with every turn, see ActionsSection.
  int turnNumber = 0;

  void startTurn() {
    spellStages.clear();
    attacks.startTurn();
    spellSecondaries.clear();
    castDragonDice.clear();
    spellTargets.clear();
    turnStart = null;
    turnNumber++;
  }
}
