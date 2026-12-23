//lib/controllers/battle_map_controller.dart

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';

// The battle map every screen of the app shares, kept while the app runs.
class BattleMapController extends ChangeNotifier {
  static const int maxUndoSteps = 50;

  BattleMap _map = const BattleMap();

  // Maps before each of the last actions, oldest first, with the steps these
  // actions were.
  final List<({int step, BattleMap map})> _previous = [];

  int _lastStep = 0;
  final Set<int> _undone = {};

  BattleMap get map => _map;

  bool get canUndo => _previous.isNotEmpty;

  // The step the last action was, to ask [isUndone] about it later.
  int get lastStep => _lastStep;

  bool isUndone(int step) => _undone.contains(step);

  // Returns false and leaves the map as it is when the action is refused.
  bool perform(BattleMapAction action, {required BattleMapActor by}) {
    if (action is RemoveNpcFromBattleMap) return _forgetNpc(action, by);

    final next = _map.apply(action, by: by);
    if (next == null) return false;

    _previous.add((step: ++_lastStep, map: _map));
    if (_previous.length > maxUndoSteps) _previous.removeAt(0);

    _map = next;
    notifyListeners();
    return true;
  }

  // A deleted NPC leaves the earlier maps too, or an undo would bring back a
  // token of nobody. The steps that changed only its tokens go with it.
  bool _forgetNpc(RemoveNpcFromBattleMap action, BattleMapActor by) {
    final maps = [for (final (step: _, :map) in _previous) map, _map];
    if (!by.isGameMaster ||
        maps.every((map) => map.copiesOf(action.npcId).isEmpty)) {
      return false;
    }

    final left = <({int step, BattleMap map})>[];
    var last = maps.first.withoutNpc(action.npcId);
    for (final (index, (:step, map: _)) in _previous.indexed) {
      final next = maps[index + 1].withoutNpc(action.npcId);
      // A token no action touched is the same object on both maps.
      if (listEquals(last.tokens, next.tokens)) continue;

      left.add((step: step, map: last));
      last = next;
    }

    _map = last;
    _previous
      ..clear()
      ..addAll(left);
    notifyListeners();
    return true;
  }

  // Takes back the last action, whoever made it. Only the game master may.
  bool undo({required BattleMapActor by}) {
    if (!by.isGameMaster || _previous.isEmpty) return false;

    final (:step, :map) = _previous.removeLast();
    _undone.add(step);
    _map = map;
    notifyListeners();
    return true;
  }
}
