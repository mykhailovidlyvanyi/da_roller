//lib/repositories/game_table_repository.dart

import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/models/table/target_test_event.dart';

// Joins tables of players. Today a table lives in PubNub; tests use a fake,
// and the rest of the app does not know which one it talks to.
abstract class GameTableRepository {
  // Joins the table with the given PIN in the space of the keys, under the
  // name of the character. Throws a GameTableException when the keys do not
  // work or the table cannot be reached. The session knows everyone who was at
  // the table before, and hears all that is sent there from then on.
  Future<GameTableSession> join({
    required PubNubKeys keys,
    required String pin,
    required String playerId,
    required String name,
    bool isGameMaster = false,
  });
}

// One stay at a table, from joining to leaving.
abstract class GameTableSession {
  // Everyone at the table, this player included.
  List<TablePlayer> get players;

  // Whether the service that lists the players knows of this one. When it does
  // not for long, it does not watch the table, and [players] lacks the others.
  bool get isListed;

  // A new list of players whenever someone joins, leaves or is renamed.
  Stream<List<TablePlayer>> get playersChanges;

  // Rolls of the other players. Rolls of this player are not repeated here.
  Stream<RollRecord> get rolls;

  Future<void> publishRoll(RollRecord record);

  // What happens on the battle map, in the same order for every player. The
  // events of this player come back here too.
  Stream<BattleMapEvent> get battleMapEvents;

  // Throws a GameTableException when the event could not be sent.
  Future<void> publishBattleMapEvent(BattleMapEvent event);

  // The tests between characters and the damage dealt to heroes. The events of
  // this player come back here too, and one event may come twice.
  Stream<TargetTestEvent> get targetTestEvents;

  // Throws a GameTableException when the event could not be sent.
  Future<void> publishTargetTestEvent(TargetTestEvent event);

  // Tells that this player may have missed some of what was sent, as after a
  // time offline.
  Stream<void> get gaps;

  // Shows this player under another name, for example after a switch to
  // another character. The others see it once the table can be reached.
  Future<void> rename(String name, {required bool isGameMaster});

  // Looks for what was missed, as when the app comes back to the screen: the
  // system may have cut it off the table meanwhile.
  Future<void> refresh();

  Future<void> leave();
}

class GameTableException implements Exception {
  // What went wrong, as the service told it. Shown under the message of the
  // app, to help find the cause.
  final String details;

  const GameTableException(this.details);

  @override
  String toString() => 'GameTableException: $details';
}
