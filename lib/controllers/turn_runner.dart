//lib/controllers/turn_runner.dart

import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/services/active_spell_service.dart';

// Hears of an attack, with its TurnAttack.id, or a cast that came to nothing. [rollId]
// is DiceRollResult.id.
typedef OnRollDropped = void Function(String rollId, {String? attackId});

// The start of a turn and the end of an encounter of one character, the same
// whether its sheet is open or not.
class TurnRunner {
  TurnRunner._();

  // Forgets what was rolled in the turn before. What still waits for another
  // device stays.
  static void resetRolls(
    TurnRolls rolls, {
    void Function()? onTurnReset,
    List<String> Function(String spellId)? awaitedTargetsOf,
    bool Function(List<String> testIds)? isCastOpen,
  }) {
    rolls.startTurn();
    onTurnReset?.call();
    // The caster may have to roll too, so the test is open though no target is
    // awaited.
    rolls.casts.removeWhere(
      (spellId, cast) =>
          (awaitedTargetsOf?.call(spellId).isEmpty ?? true) &&
          !(isCastOpen?.call(cast.testIds) ?? false),
    );
  }

  // The initiative is rolled: the character has a whole turn, not started yet.
  static void enterEncounter(
    Character character,
    TurnRolls rolls,
    TargetActionResolver? targets,
  ) {
    _resetRolls(rolls, targets);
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
    _resetRolls(rolls, targets);
    character.combat.startTurn(passesRound: !isFirst);
  }

  static void endEncounter(
    Character character,
    TurnRolls rolls,
    TargetActionResolver? targets, {
    required OnRollDropped onDropped,
  }) {
    final hasTests = targets?.tests != null;
    dropAwaited(
      character.combat,
      rolls,
      answerTo: hasTests ? targets!.answerTo : null,
      isCastOpen: hasTests ? targets!.isCastOpen : null,
      onDropped: onDropped,
    );
    if (hasTests) targets!.cancelTests();

    _resetRolls(rolls, targets);
    character.combat.endEncounter();
  }

  // Nobody waits for an answer any more: the attacks without one and the casts
  // whose tests are open come to nothing. What they took stays spent.
  static void dropAwaited(
    CharacterCombat combat,
    TurnRolls rolls, {
    required ({bool? isHit})? Function(String attackId)? answerTo,
    required bool Function(List<String> testIds)? isCastOpen,
    required OnRollDropped onDropped,
  }) {
    if (answerTo != null) rolls.attacks.settle(answerTo);
    for (final attack in rolls.attacks.awaited) {
      if (!rolls.attacks.cancel(attack)) continue;

      onDropped(attack.result?.id ?? attack.id, attackId: attack.id);
    }
    for (final spellId in rolls.casts.keys.toList()) {
      dropCast(
        combat,
        rolls,
        spellId,
        isCastOpen: isCastOpen,
        onDropped: onDropped,
      );
    }
  }

  // The same for the last cast of [spellId]. One that has worked on somebody
  // stands, and so does a zone.
  static void dropCast(
    CharacterCombat combat,
    TurnRolls rolls,
    String spellId, {
    required bool Function(List<String> testIds)? isCastOpen,
    required OnRollDropped onDropped,
  }) {
    final cast = rolls.casts[spellId];
    if (cast == null || !(isCastOpen?.call(cast.testIds) ?? false)) return;

    rolls.forgetCast(spellId);
    for (final spell in combat.spells) {
      if (spell.castId == cast.rollId &&
          !ActiveSpellService.isZoneOnMap(spell)) {
        combat.removeSpell(spell);
      }
    }
    onDropped(cast.rollId);
  }

  static void _resetRolls(TurnRolls rolls, TargetActionResolver? targets) =>
      resetRolls(
        rolls,
        onTurnReset: targets?.startTurn,
        awaitedTargetsOf: targets?.tests == null
            ? null
            : targets!.awaitedTargetsOf,
        isCastOpen: targets?.tests == null ? null : targets!.isCastOpen,
      );
}
