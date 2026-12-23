//test/repositories/fake_battle_map_table.dart

import 'dart:async';
import 'dart:convert';

import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/repositories/battle_map_exchange.dart';
import 'package:da_roller/services/battle_map_json_codec.dart';

// A table of several devices in one test. It brings every event to each of
// them in the order sent, through JSON.
class FakeBattleMapTable {
  static const _codec = BattleMapJsonCodec();

  final List<FakeBattleMapExchange> _devices = [];

  // Everything sent, oldest first.
  final List<BattleMapEvent> sent = [];

  FakeBattleMapExchange join(String deviceId) {
    final device = FakeBattleMapExchange._(this, deviceId);
    _devices.add(device);
    return device;
  }

  void _bring(BattleMapEvent event) {
    final received = _codec.decode(
      jsonDecode(jsonEncode(_codec.encode(event))),
    )!;
    sent.add(received);
    // Devices that answer each other without end would hang the test.
    if (sent.length > 5000) throw StateError('endless exchange');
    for (final device in _devices) {
      device._receive(received);
    }
  }
}

class FakeBattleMapExchange implements BattleMapExchange {
  final FakeBattleMapTable _table;

  @override
  final String deviceId;

  final _events = StreamController<BattleMapEvent>.broadcast();
  final _gaps = StreamController<void>.broadcast();

  // While it is not null, the events wait here, as on a slow network.
  List<BattleMapEvent>? _held;

  // Loses what comes, as while offline.
  bool losesEvents = false;

  // At the table, but this device does not know.
  final Set<String> unseenIds = {};

  // How long what it sends is on its way.
  Duration delay = Duration.zero;

  // Refuses to send.
  bool isBroken = false;

  // Sends, but takes it for lost, after [answerTimeout].
  bool losesAnswers = false;
  Duration answerTimeout = Duration.zero;

  FakeBattleMapExchange._(this._table, this.deviceId);

  @override
  Stream<BattleMapEvent> get events => _events.stream;

  @override
  Stream<void> get gaps => _gaps.stream;

  @override
  bool get isShared => true;

  @override
  Set<String> get deviceIds => {
    for (final device in _table._devices)
      if (!unseenIds.contains(device.deviceId)) device.deviceId,
  };

  void hold() => _held ??= [];

  // [inOrder] tells how to bring the held events, as they were sent when null.
  void release({List<BattleMapEvent> Function(List<BattleMapEvent>)? inOrder}) {
    final held = _held ?? const [];
    _held = null;
    (inOrder?.call(held) ?? held).forEach(_events.add);
  }

  void comeBack() {
    losesEvents = false;
    _gaps.add(null);
  }

  void repeat(BattleMapEvent event) => _receive(event);

  void _receive(BattleMapEvent event) {
    if (losesEvents) return;
    if (_held case final held?) {
      held.add(event);
    } else {
      _events.add(event);
    }
  }

  @override
  Future<void> send(BattleMapEvent event) async {
    if (isBroken) throw StateError('offline');
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (!_events.isClosed) _table._bring(event);
    if (!losesAnswers) return;

    if (answerTimeout > Duration.zero) {
      await Future<void>.delayed(answerTimeout);
    }
    throw StateError('no answer');
  }

  @override
  Future<void> close() async {
    _table._devices.remove(this);
    await _events.close();
    await _gaps.close();
  }
}
