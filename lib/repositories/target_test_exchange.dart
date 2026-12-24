//lib/repositories/target_test_exchange.dart

import 'dart:async';

import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/services/target_test_json_codec.dart';

// Carries the events of tests between characters. Every event comes back on
// [events], the ones this device sent included.
abstract class TargetTestExchange {
  Stream<TargetTestEvent> get events;

  // This device may have missed some of them, as after a time offline.
  Stream<void> get gaps;

  // Throws when the event could not be sent.
  Future<void> send(TargetTestEvent event);

  Future<void> close();
}

// The exchange of the players at a table.
class TableTargetTestExchange implements TargetTestExchange {
  final GameTableSession _session;

  const TableTargetTestExchange(this._session);

  @override
  Stream<TargetTestEvent> get events => _session.targetTestEvents;

  @override
  Stream<void> get gaps => _session.gaps;

  @override
  Future<void> send(TargetTestEvent event) =>
      _session.publishTargetTestEvent(event);

  // The rolls go on through the session, so the table itself ends it.
  @override
  Future<void> close() async {}
}

// The exchange of one device, for the heroes and the game master who play on
// it. Every event goes through JSON, as it does over the network.
class LocalTargetTestExchange implements TargetTestExchange {
  static const _codec = TargetTestJsonCodec();

  final _events = StreamController<TargetTestEvent>.broadcast();

  @override
  Stream<TargetTestEvent> get events => _events.stream;

  @override
  Stream<void> get gaps => const Stream.empty();

  @override
  Future<void> send(TargetTestEvent event) async {
    if (_events.isClosed) return;

    final received = _codec.decode(_codec.encode(event));
    if (received != null) _events.add(received);
  }

  @override
  Future<void> close() => _events.close();
}
