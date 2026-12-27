//lib/models/table/battle_map_event.dart

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';

// The map of a device after the event [eventId]: its checksum, see
// BattleMap.checksum, and how many changes it had seen. Another device with
// another checksum after the same event knows that the two have come apart,
// and the one with the worse map takes that of the other. [isGuess] is true for
// a map chosen while a device that may have a better one was silent.
typedef BattleMapSeen = ({
  String eventId,
  int revision,
  int checksum,
  bool isGuess,
});

// What the devices at the table tell each other about the battle map. No
// device is in charge of it: each one applies the same actions by the same
// rules, and asks for the whole map when it may have missed some.
sealed class BattleMapEvent {
  final String id;

  const BattleMapEvent({required this.id});
}

// Someone changed the map.
class BattleMapActionSent extends BattleMapEvent {
  final BattleMapAction action;
  final BattleMapActor by;

  // The turn it belongs to, see Encounter.turnId: for the Health a hit takes that
  // of the hit. Null out of a fight, and before it has begun.
  final String? turnId;

  // After the last event the device had received. Null while it does not have
  // the map of the table yet.
  final BattleMapSeen? seen;

  const BattleMapActionSent({
    required super.id,
    required this.action,
    required this.by,
    this.turnId,
    this.seen,
  });
}

// A device tells one that has come apart from it, so that one asks for the
// map, or one with the same map that it is no guess.
class BattleMapCompared extends BattleMapEvent {
  final BattleMapSeen seen;

  const BattleMapCompared({required super.id, required this.seen});
}

// A device asks for the whole map, as when it has just come to the table.
class BattleMapRequested extends BattleMapEvent {
  final String deviceId;

  // The better map it knows of, when it asks because of it.
  final BattleMapSeen? seen;

  // The events of the device it does not know the outcome of.
  final List<String> pendingIds;

  const BattleMapRequested({
    required super.id,
    required this.deviceId,
    this.seen,
    this.pendingIds = const [],
  });
}

// What a device that answers a request knows of its own map.
enum BattleMapTrust {
  // It is the one of the table.
  sure,

  // It was, but may have missed something: the device asks for it itself.
  mayBeOld,

  // The table has not seen it: the device has just come and asks itself.
  own,
}

// Answers a request with the map as it was when the request came. Only for the
// device that asked.
class BattleMapAnswered extends BattleMapEvent {
  final String requestId;
  final String deviceId;
  final BattleMap map;
  final int revision;

  final BattleMapTrust trust;

  // The devices that were silent when [map] was chosen. Empty when it is no
  // guess.
  final Set<String> silentIds;

  // The last events on [map], and all it knows of
  // BattleMapRequested.pendingIds, with whether each one stood.
  final Map<String, bool> outcomes;

  const BattleMapAnswered({
    required super.id,
    required this.requestId,
    required this.deviceId,
    required this.map,
    required this.revision,
    required this.trust,
    this.silentIds = const {},
    this.outcomes = const {},
  });
}

// Everybody takes [map] in place of theirs: the game master took back an
// action, or a device brought the map it had set up to an empty table.
class BattleMapStateSent extends BattleMapEvent {
  final BattleMap map;
  final int revision;

  // The action taken back.
  final String? undoneId;

  // The last event on [map]. What has come after it is applied on top. Null
  // for an undo, which takes that back too.
  final String? afterId;

  // The event after which the table was empty, as far as the device that brings
  // the map knows. One that had tokens then does not take it.
  final String? emptyId;

  // As in BattleMapAnswered.
  final Set<String> silentIds;

  const BattleMapStateSent({
    required super.id,
    required this.map,
    required this.revision,
    this.undoneId,
    this.afterId,
    this.emptyId,
    this.silentIds = const {},
  });
}
