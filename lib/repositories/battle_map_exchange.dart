//lib/repositories/battle_map_exchange.dart

import 'dart:async';
import 'dart:convert';

import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/services/battle_map_json_codec.dart';

// Carries the events of the battle map to every device at the table. Every
// event comes back on [events], the ones this device sent included, so each
// device applies the same events in the same order.
// TODO: Send them through the PubNub table, as the rolls are.
abstract class BattleMapExchange {
  Stream<BattleMapEvent> get events;

  // Tells that some events may have been lost, as after a long time offline.
  Stream<void> get gaps;

  // This device, and all the devices at the table with it. The list has to be
  // complete before a controller is connected: one that sees nobody takes its
  // own map for that of the table, and asks for no other.
  String get deviceId;
  Set<String> get deviceIds;

  // Throws when the event could not be sent. No Future when there is nothing
  // to wait for.
  FutureOr<void> send(BattleMapEvent event);

  Future<void> close();
}

// The exchange of one device, for the heroes and the game master who play on
// it. Every event goes through JSON, as it will over the network.
class LocalBattleMapExchange implements BattleMapExchange {
  static const _codec = BattleMapJsonCodec();

  // Sync: nobody else can be faster, so every action stands at once.
  final _events = StreamController<BattleMapEvent>.broadcast(sync: true);

  @override
  Stream<BattleMapEvent> get events => _events.stream;

  @override
  Stream<void> get gaps => const Stream.empty();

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
