//lib/widgets/character/actions_section/action_notes.dart

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';

// Why an action of [cost] is out of this turn, or null when it is not.
String? actionUsedNote(
  AppLocalizations l10n,
  CharacterCombat combat,
  ActionCost cost,
) {
  final isUsed = switch (cost) {
    ActionCost.major => !combat.hasMajorAction,
    ActionCost.minor => !combat.hasMinorAction,
    ActionCost.free => false,
  };
  if (!isUsed) return null;
  if (combat.majorActionsUsed == 0) return l10n.twoMinorActionsUsedNote;

  return cost == ActionCost.major
      ? l10n.majorActionUsedNote
      : l10n.minorActionUsedNote;
}

// What the spells in effect say against an action of [cost], or null when they allow
// it. [isMove] is for one that takes the character somewhere, [isRun] for one that
// takes them there at a run. The second minor action
// of a turn is taken in place of the major one.
String? spellRestrictionNote(
  AppLocalizations l10n,
  Iterable<SpellInEffect> spells,
  CharacterCombat combat, {
  required ActionCost cost,
  bool isMove = false,
  bool isRun = false,
  required bool isAttack,
}) {
  final takesMajorAction =
      cost == ActionCost.major ||
      cost == ActionCost.minor && combat.minorActionsUsed > 0;
  final forbidding =
      spells.forbiddingAll.firstOrNull ??
      (isMove ? spells.forbiddingMoves.firstOrNull : null) ??
      (isRun ? spells.forbiddingRuns.firstOrNull : null) ??
      (isAttack ? spells.forbiddingAttacks.firstOrNull : null) ??
      (takesMajorAction ? spells.forbiddingMajorActions.firstOrNull : null);

  return forbidding == null
      ? null
      : l10n.actionForbiddenBySpell(
          getSpellName(forbidding.spell, l10n.localeName),
        );
}

// Why the Health given to [name] changed nothing.
String healthRefusedText(
  AppLocalizations l10n,
  String name,
  HealthRefusalReason reason,
) => switch (reason) {
  HealthRefusalReason.notDying => l10n.revivalRefused(name),
  HealthRefusalReason.forbidden => l10n.healingRefused(name),
};

// "until the end of the round" and the like.
String effectDurationText(AppLocalizations l10n, EffectDuration duration) =>
    switch (duration) {
      EffectDuration.nextAction => l10n.effectNextAction,
      EffectDuration.nextTest => l10n.effectNextTest,
      EffectDuration.round => l10n.effectRound,
      EffectDuration.nextTurn => l10n.effectNextTurn,
      EffectDuration.encounter => l10n.effectEncounter,
    };

// The tooltip of a button: what it does, then why not now. A grey button that
// still works says so.
String actionTooltip(
  AppLocalizations l10n,
  String text, {
  List<String> reasons = const [],
  bool stillWorks = false,
}) => [
  text,
  ...reasons,
  if (reasons.isNotEmpty && stillWorks) l10n.actionStillWorks,
].join('\n');
