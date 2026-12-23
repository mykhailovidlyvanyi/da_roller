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

  Future<void> send(BattleMapEvent event);

  Future<void> close();
}

// The exchange of one device, for the heroes and the game master who play on
// it. Every event goes through JSON, as it will over the network.
class LocalBattleMapExchange implements BattleMapExchange {
  static const _codec = BattleMapJsonCodec();

  final _events = StreamController<BattleMapEvent>.broadcast();

  @override
  Stream<BattleMapEvent> get events => _events.stream;

  @override
  Future<void> send(BattleMapEvent event) async {
    if (_events.isClosed) return;

    final received = _codec.decode(
      jsonDecode(jsonEncode(_codec.encode(event))),
    );
    if (received != null) _events.add(received);
  }

  @override
  Future<void> close() => _events.close();
}
