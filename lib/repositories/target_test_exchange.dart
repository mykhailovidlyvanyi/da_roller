//lib/repositories/target_test_exchange.dart

import 'dart:async';

import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/target_test_json_codec.dart';

// Carries the events of tests between characters to every device at the
// table. Every event comes back on [events], the ones this device sent
// included, so each device works out the tests from the same events in the
// same order.
// TODO: Send them through the PubNub table, as the rolls are.
abstract class TargetTestExchange {
  Stream<TargetTestEvent> get events;

  Future<void> send(TargetTestEvent event);

  Future<void> close();
}

// The exchange of one device, for the heroes who play on it, until the battle
// map is shared through PubNub. Every event goes through JSON, as it will over
// the network.
class LocalTargetTestExchange implements TargetTestExchange {
  static const _codec = TargetTestJsonCodec();

  final _events = StreamController<TargetTestEvent>.broadcast();

  @override
  Stream<TargetTestEvent> get events => _events.stream;

  @override
  Future<void> send(TargetTestEvent event) async {
    if (_events.isClosed) return;

    final received = _codec.decode(_codec.encode(event));
    if (received != null) _events.add(received);
  }

  @override
  Future<void> close() => _events.close();
}
