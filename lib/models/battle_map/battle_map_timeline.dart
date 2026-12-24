//lib/models/battle_map/battle_map_timeline.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/table/battle_map_event.dart';

// The map before a step, without the fight on it, and the event that step was.
typedef _Step = ({int step, String eventId, BattleMap map});

// The battle map with the steps that led to it, for the game master to take
// back. What happens in the fight is no step: an undo brings the tokens back and
// leaves the turns as they are.
class BattleMapTimeline {
  static const int maxSteps = 50;

  BattleMap _map;

  // Oldest first.
  final List<_Step> _previous;
  final Set<int> _undone;

  BattleMapTimeline() : this._(const BattleMap(), [], {});

  BattleMapTimeline._(this._map, this._previous, this._undone);

  BattleMapTimeline copy() =>
      BattleMapTimeline._(_map, [..._previous], {..._undone});

  // Goes on from the map of another device, with none of the steps to it.
  BattleMapTimeline startingFrom(BattleMap map) =>
      BattleMapTimeline._(map, [], {..._undone});

  BattleMap get map => _map;

  bool get canUndo => _previous.isNotEmpty;

  // The event an undo takes back and the map it brings back.
  ({String eventId, BattleMap map})? get lastStep =>
      switch (_previous.lastOrNull) {
        (step: _, :final eventId, :final map) => (eventId: eventId, map: map),
        null => null,
      };

  bool isUndone(int step) => _undone.contains(step);

  bool canUndoEvent(String eventId) =>
      _previous.any((step) => step.eventId == eventId);

  // Whether a step came to nothing, as when another device was faster.
  void setUndone(int step, bool isUndone) =>
      isUndone ? _undone.add(step) : _undone.remove(step);

  // Makes [event] the step [step]. Returns false and leaves the map as it is
  // when the action is refused.
  bool apply(BattleMapEvent event, int step) {
    switch (event) {
      case BattleMapActionSent(
        action: RemoveNpcFromBattleMap(:final npcId),
        :final by,
      ):
        if (!_forgetNpc(npcId, by)) return false;
      case BattleMapActionSent(:final action, :final by):
        final next = _map.apply(action, by: by);
        if (next == null) return false;

        if (action is EncounterAction) {
          _map = next;
        } else {
          _push(next, step, event.id);
        }
      case BattleMapStateSent(:final map, :final undoneId):
        _applyState(map, undoneId, step, event.id);
      case BattleMapRequested() || BattleMapCompared() || BattleMapAnswered():
        break;
    }
    // It may have been refused on a map that was not that of the table.
    _undone.remove(step);
    return true;
  }

  void _push(BattleMap next, int step, String eventId) {
    _previous.add((
      step: step,
      eventId: eventId,
      map: _map.withEncounter(null),
    ));
    if (_previous.length > maxSteps) _previous.removeAt(0);
    _map = next;
  }

  void _applyState(BattleMap map, String? undoneId, int step, String eventId) {
    final undone = undoneId == null
        ? -1
        : _previous.lastIndexWhere((step) => step.eventId == undoneId);

    if (undone >= 0) {
      // What others did before the undo reached them goes with it. What they
      // did before the undone step stays, though the one who took it back may
      // not have had it yet: that is why [map] is not taken.
      final before = _previous[undone].map;
      _undone.addAll(_previous.skip(undone).map((step) => step.step));
      _previous.removeRange(undone, _previous.length);
      _map = before.withEncounter(_map.encounter);
      return;
    }

    // An undo of a step that is not known here.
    final next = undoneId == null ? map : map.withEncounter(_map.encounter);
    if (next != _map) _push(next, step, eventId);
  }

  // A deleted NPC leaves the earlier maps too, or an undo would bring back a
  // token of nobody. The steps that changed only its tokens go with it.
  bool _forgetNpc(String npcId, BattleMapActor by) {
    final current = _map.withoutNpc(npcId);
    final maps = [
      for (final step in _previous) step.map,
      _map.withEncounter(null),
    ];
    if (!by.isGameMaster || maps.every((map) => map.copiesOf(npcId).isEmpty)) {
      return false;
    }

    final left = <_Step>[];
    var last = maps.first.withoutNpc(npcId);
    for (final (index, (:step, :eventId, map: _)) in _previous.indexed) {
      final next = maps[index + 1].withoutNpc(npcId);
      if (last == next) continue;

      left.add((step: step, eventId: eventId, map: last));
      last = next;
    }

    _map = current;
    _previous
      ..clear()
      ..addAll(left);
    return true;
  }
}
