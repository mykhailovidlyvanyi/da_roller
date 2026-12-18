//lib/widgets/character/actions_section/action_notes.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_combat.dart';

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
