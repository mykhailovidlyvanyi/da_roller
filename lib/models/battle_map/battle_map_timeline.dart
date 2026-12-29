//lib/models/battle_map/battle_map_timeline.dart

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/table/battle_map_event.dart';

// The battle map with what a rewind of the turn needs: how the map was when the
// turn started, and the steps made since then.
class BattleMapTimeline {
  BattleMap _map;

  // Those that came to nothing: refused, or taken back with their turn.
  final Set<int> _undone;

  // May be that of an earlier turn, see [turnStart].
  BattleMap? _turnStart;

  // The steps a rewind of the turn that goes on takes back, as far as this device
  // knows of them.
  final Set<int> _turnSteps;

  BattleMapTimeline() : this._(const BattleMap(), {}, null, {});

  BattleMapTimeline._(
    this._map,
    this._undone,
    this._turnStart,
    this._turnSteps,
  );

  BattleMapTimeline copy() =>
      BattleMapTimeline._(_map, {..._undone}, _turnStart, {..._turnSteps});

  // Goes on from the map of another device, with none of the steps to it. The
  // start of the turn is still good while that turn goes on.
  BattleMapTimeline startingFrom(BattleMap map) =>
      BattleMapTimeline._(map, {..._undone}, _turnStart, {});

  // The map when the turn that goes on started. Null while there is no turn, and
  // when this device was not there then.
  BattleMap? get turnStart {
    final start = _turnStart;

    return start != null && turnOf(start) == turnOf(_map) ? start : null;
  }

  void forgetTurnStart() => _turnStart = null;

  // The turn that goes on on [map], see Encounter.turnId. Null out of a fight, and
  // before it has begun.
  static String? turnOf(BattleMap map) => switch (map.encounter) {
    final fight? when fight.hasBegun => fight.turnId,
    _ => null,
  };

  BattleMap get map => _map;

  bool isUndone(int step) => _undone.contains(step);

  // Whether a step came to nothing, as when another device was faster.
  void setUndone(int step, bool isUndone) =>
      isUndone ? _undone.add(step) : _undone.remove(step);

  // Makes [event] the step [step]. Returns false and leaves the map as it is
  // when the action is refused.
  bool apply(BattleMapEvent event, int step) {
    if (_isTakenBack(event)) return false;

    final turn = turnOf(_map);
    if (!_apply(event, step)) return false;

    final next = turnOf(_map);
    if (next != null && next != turn) {
      _turnStart = _map;
      _turnSteps.clear();
    } else if (next != null && event is BattleMapActionSent) {
      _addToStart(event, step, next);
    }
    return true;
  }

  // It came after the rewind of its turn.
  bool _isTakenBack(BattleMapEvent event) =>
      event is BattleMapActionSent &&
      !event.action.isLasting &&
      (_map.encounter?.isRewound(event.turnId) ?? false);

  // What was done to a token before the turn that goes on, and came late, stays
  // when that turn is taken back.
  void _addToStart(BattleMapActionSent event, int step, String turnId) {
    if (event.action is EncounterAction ||
        event.action is RemoveNpcFromBattleMap ||
        turnStart == null ||
        !Encounter.isBefore(event.turnId, turnId)) {
      return;
    }

    final next = _turnStart!.apply(event.action, by: event.by);
    if (next == null || turnOf(next) != turnId) return;

    _turnStart = next;
    _turnSteps.remove(step);
  }

  bool _apply(BattleMapEvent event, int step) {
    switch (event) {
      case BattleMapActionSent(
        action: RemoveNpcFromBattleMap(:final npcId),
        :final by,
      ):
        if (!_forgetNpc(npcId, by)) return false;
      case BattleMapActionSent(:final action, :final by):
        final next = _map.apply(action, by: by);
        if (next == null) return false;

        if (action is RewindTurn) _undone.addAll(_turnSteps);
        if (action is! EncounterAction) _turnSteps.add(step);
        _map = next;
      case BattleMapStateSent(:final map):
        if (map != _map) _turnSteps.add(step);
        _map = map;
      case BattleMapRequested() || BattleMapCompared() || BattleMapAnswered():
        break;
    }
    // It may have been refused on a map that was not that of the table.
    _undone.remove(step);
    return true;
  }

  // A deleted NPC leaves the start of the turn too, or a rewind would bring back a
  // token of nobody.
  bool _forgetNpc(String npcId, BattleMapActor by) {
    final start = _turnStart;
    if (!by.isGameMaster ||
        _map.copiesOf(npcId).isEmpty &&
            (start == null || start.copiesOf(npcId).isEmpty)) {
      return false;
    }

    _map = _map.withoutNpc(npcId);
    _turnStart = start?.withoutNpc(npcId);
    return true;
  }
}
