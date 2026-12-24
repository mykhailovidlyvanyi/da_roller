//lib/controllers/turn_runner.dart

import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/services/spent_action_service.dart';

// The start of a turn and the end of an encounter of one character, the same
// whether its sheet is open or not.
class TurnRunner {
  TurnRunner._();

  // Forgets what was rolled in the turn before. What still waits for another
  // device stays.
  static void resetRolls(
    TurnRolls rolls, {
    bool passesRound = true,
    void Function()? onTurnReset,
    bool Function(List<String> testIds)? canCancelCast,
    List<String> Function(String spellId)? awaitedTargetsOf,
  }) {
    rolls.startTurn(passesRound: passesRound);
    onTurnReset?.call();
    rolls.casts.removeWhere(
      (spellId, spent) =>
          !(canCancelCast?.call(spent.testIds) ?? false) &&
          (awaitedTargetsOf?.call(spellId).isEmpty ?? true),
    );
  }

  // The initiative is rolled: the character has a whole turn, not started yet.
  static void enterEncounter(
    Character character,
    TurnRolls rolls,
    TargetActionResolver? targets,
  ) {
    _resetRolls(rolls, targets, passesRound: false);
    character.combat.startEncounter();
  }

  // [isFirst] for the first turn of the encounter, which takes no round off the
  // spells.
  static void startTurn(
    Character character,
    TurnRolls rolls,
    TargetActionResolver? targets, {
    bool isFirst = false,
  }) {
    _resetRolls(rolls, targets, passesRound: !isFirst);
    character.combat.startTurn(passesRound: !isFirst);
  }

  // Nobody waits for an answer any more: the attacks and casts without one are
  // taken back. [onCancelled] hears of each of them.
  static Character endEncounter(
    Character character,
    TurnRolls rolls,
    TargetActionResolver? targets, {
    required void Function(SpentAction spent, String? attackId) onCancelled,
  }) {
    var left = character;
    final hasTests = targets?.tests != null;

    if (hasTests) rolls.attacks.settle(targets!.answerTo);
    for (final attack in rolls.attacks.awaited) {
      final spent = attack.spent;
      if (spent == null || !rolls.attacks.cancel(attack)) continue;

      onCancelled(spent, attack.id);
      if (!attack.wasAnswered) {
        left = SpentActionService.refund(left, spent, rolls);
      }
    }
    for (final MapEntry(key: spellId, value: spent)
        in rolls.casts.entries.toList()) {
      if (!hasTests || !targets!.canCancelCast(spent.testIds)) continue;

      targets.closeSpellTests(spellId);
      rolls.forgetCast(spellId);
      onCancelled(spent, null);
      left = SpentActionService.refund(left, spent, rolls);
    }
    if (hasTests) targets!.cancelTests();

    _resetRolls(rolls, targets, passesRound: true);
    left.combat.endEncounter();
    return left;
  }

  static void _resetRolls(
    TurnRolls rolls,
    TargetActionResolver? targets, {
    required bool passesRound,
  }) {
    final hasTests = targets?.tests != null;

    resetRolls(
      rolls,
      passesRound: passesRound,
      onTurnReset: targets?.startTurn,
      canCancelCast: hasTests ? targets!.canCancelCast : null,
      awaitedTargetsOf: hasTests ? targets!.awaitedTargetsOf : null,
    );
  }
}
