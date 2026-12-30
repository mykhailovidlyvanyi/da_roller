//lib/widgets/character/actions_section/action_target.dart

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// The token the hero acts against on the battle map, as the rolls against it
// name it, how far it is and whether an action reaches it, null for one made
// on no one. See BattleMapTarget.
// A spell may go on from it to [secondaries], each [fromTarget] metres away
// from it, picked with [picking], see BattleMapTarget.
typedef ActionTarget = ({
  RollTarget token,
  int meters,
  TargetReach? Function(GameAction action) reachOf,
  List<({RollTarget token, int fromTarget})> secondaries,
  SecondaryTargetPicking? picking,
});

// A spell whose area or targets are picked on the map apart has no target.
ActionTarget? _targetOf(ActionTarget? target, GameAction action) =>
    action.spell?.isPickedOnMap ?? false ? null : target;

// Why [action] cannot be made on [target], or null when it can or is made on no
// one.
String? actionTargetNote(
  AppLocalizations l10n,
  ActionTarget? target,
  GameAction action,
) {
  final against = _targetOf(target, action);
  if (against == null) return null;

  return switch (against.reachOf(action)) {
    TargetReach.tooFar => l10n.actionTargetTooFar(
      against.token.name,
      against.meters,
    ),
    TargetReach.tooClose => l10n.actionTargetTooClose(against.token.name),
    TargetReach.inReach || null => null,
  };
}

// Who the rolls of [action] are made against: the target, when the action
// reaches it.
RollTarget? rollTargetOf(ActionTarget? target, GameAction action) {
  final against = _targetOf(target, action);

  return against != null && against.reachOf(action) == TargetReach.inReach
      ? against.token
      : null;
}

// The secondary targets of the spell of [action] that are still near enough to its
// first target, when the action reaches that one.
List<RollTarget> secondaryTargetsOf(ActionTarget? target, GameAction action) {
  final secondary = action.spell?.secondaryTargets;
  if (secondary == null ||
      target == null ||
      rollTargetOf(target, action) == null) {
    return const [];
  }

  return [
    for (final (:token, :fromTarget) in target.secondaries)
      if (fromTarget <= secondary.meters) token,
  ];
}
