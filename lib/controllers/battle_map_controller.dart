//lib/controllers/battle_map_controller.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';

// The battle map every screen of the app shares, kept while the app runs.
class BattleMapController extends ChangeNotifier {
  static const int maxUndoSteps = 50;

  BattleMap _map = const BattleMap();

  // Maps before each of the last actions, oldest first.
  final List<BattleMap> _previous = [];

  BattleMap get map => _map;

  bool get canUndo => _previous.isNotEmpty;

  // Returns false and leaves the map as it is when the action is refused.
  bool perform(BattleMapAction action, {required BattleMapActor by}) {
    final next = _map.apply(action, by: by);
    if (next == null) return false;

    _previous.add(_map);
    if (_previous.length > maxUndoSteps) _previous.removeAt(0);

    _map = next;
    notifyListeners();
    return true;
  }

  // Takes back the last action, whoever made it. Only the game master may.
  bool undo({required BattleMapActor by}) {
    if (!by.isGameMaster || _previous.isEmpty) return false;

    _map = _previous.removeLast();
    notifyListeners();
    return true;
  }
}
