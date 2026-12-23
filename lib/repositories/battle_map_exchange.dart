//lib/repositories/battle_map_exchange.dart

import 'dart:async';
import 'dart:convert';

import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/services/battle_map_json_codec.dart';

// Carries the events of the battle map to every device at the table. Every
// event comes back on [events], the ones this device sent included, so each
// device applies the same events in the same order.
abstract class BattleMapExchange {
  Stream<BattleMapEvent> get events;

  // Tells that some events may have been lost, as after a long time offline.
  Stream<void> get gaps;

  // Whether other devices may hear what is sent.
  bool get isShared;

  // This device, and the devices known to be at the table with it. Some may be
  // missing, so a controller asks for the map of the table in any case.
  String get deviceId;
  Set<String> get deviceIds;

  // Throws when the event could not be sent. No Future when there is nothing
  // to wait for.
  FutureOr<void> send(BattleMapEvent event);

  Future<void> close();
}

// The exchange of the players at a table.
class TableBattleMapExchange implements BattleMapExchange {
  final GameTableSession _session;

  @override
  final String deviceId;

  const TableBattleMapExchange(this._session, {required this.deviceId});

  @override
  Stream<BattleMapEvent> get events => _session.battleMapEvents;

  @override
  Stream<void> get gaps => _session.gaps;

  @override
  bool get isShared => true;

  @override
  Set<String> get deviceIds => {
    deviceId,
    for (final player in _session.players) player.playerId,
  };

  @override
  Future<void> send(BattleMapEvent event) =>
      _session.publishBattleMapEvent(event);

  // The rolls go on through the session, so the table itself ends it.
  @override
  Future<void> close() async {}
}

// The exchange of one device, for the heroes and the game master who play on
// it. Every event goes through JSON, as it does over the network.
class LocalBattleMapExchange implements BattleMapExchange {
  static const _codec = BattleMapJsonCodec();

  // Sync: nobody else can be faster, so every action stands at once.
  final _events = StreamController<BattleMapEvent>.broadcast(sync: true);

  @override
  Stream<BattleMapEvent> get events => _events.stream;

  @override
  Stream<void> get gaps => const Stream.empty();

  @override
  bool get isShared => false;

  @override
  String get deviceId => 'local';

  @override
  Set<String> get deviceIds => {deviceId};

  @override
  void send(BattleMapEvent event) {
    if (_events.isClosed) return;

    final received = _codec.decode(
      jsonDecode(jsonEncode(_codec.encode(event))),
    );
    if (received != null) _events.add(received);
  }

  @override
  Future<void> close() => _events.close();
}
