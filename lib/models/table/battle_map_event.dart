//lib/models/table/battle_map_event.dart

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';

// What the devices at the table tell each other about the battle map. No
// device is in charge of it: each one applies the same actions by the same
// rules, and asks for the whole map when it may have missed some.
sealed class BattleMapEvent {
  const BattleMapEvent();
}

// Someone changed the map.
class BattleMapActionSent extends BattleMapEvent {
  final String id;
  final BattleMapAction action;
  final BattleMapActor by;

  // Of the map the action was made on, see BattleMap.checksum.
  final int checksum;

  const BattleMapActionSent({
    required this.id,
    required this.action,
    required this.by,
    required this.checksum,
  });
}

// A device asks for the whole map, as when it has just come to the table.
class BattleMapRequested extends BattleMapEvent {
  final String requestId;

  const BattleMapRequested(this.requestId);
}

// The whole map, to take in place of the one a device has.
class BattleMapStateSent extends BattleMapEvent {
  final BattleMap map;

  // The request it answers. Null when nobody asked, as after an undo.
  final String? requestId;

  const BattleMapStateSent(this.map, {this.requestId});
}
