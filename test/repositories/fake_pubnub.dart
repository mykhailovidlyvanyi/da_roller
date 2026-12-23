//test/repositories/fake_pubnub.dart

import 'dart:async';
import 'dart:convert';

import 'package:pubnub/core.dart';

// PubNub without a network: it answers the requests of the real library, for
// one channel.
class FakePubNub {
  static bool isLeave(List<String> path) => path.last == 'leave';
  static bool isHeartbeat(List<String> path) => path.last == 'heartbeat';
  static bool isState(List<String> path) => path.last == 'data';
  static bool isPublish(List<String> path) => path.first == 'publish';
  static bool isList(List<String> path) =>
      path.length == 6 && path[1] == 'presence';
  // PubNub takes no longer message, and it goes in the address of the request.
  static const _maxUriLength = 32 * 1024;

  final String channel;

  // The devices that cannot reach it, by their ids.
  final Set<String> _offline = {};

  // Whether a subscription tells Presence that the device is here, as with old
  // keys. With new ones only a heartbeat does.
  bool countsSubscriptions = false;

  // Whether Presence watches the channel. It gives an empty list otherwise.
  bool watchesChannel = true;

  // For how long it gives everybody the same list of the devices.
  Duration listAge = const Duration(seconds: 3);
  Object? _list;

  // How long Presence takes to notice a device.
  Duration presenceDelay = Duration.zero;

  // Called with the path of each request but those for messages, and the device,
  // before the request comes to PubNub and before the answer to the device. It
  // may take its time, or throw to lose it.
  Future<void> Function(List<String> path, String id)? onRequest;
  Future<void> Function(List<String> path, String id)? onAnswer;

  final Map<String, Object?> _states = {};
  final Map<String, Timer> _timeouts = {};
  final List<({int time, Map<String, Object?> message})> _log = [];
  final Set<_Handler> _waiting = {};
  int _time = 1000;

  FakePubNub(this.channel);

  Set<String> get present => _states.keys.toSet();

  INetworkingModule call() => _Networking(this);

  void goOffline(String id) {
    _offline.add(id);
    for (final handler in _waiting.where((h) => h.deviceId == id).toList()) {
      handler.fail();
    }
  }

  // The connection [id] listens on breaks, and nobody tells the device.
  void breakSilently(String id) =>
      _waiting.removeWhere((handler) => handler.deviceId == id);

  void comeBack(String id) => _offline.remove(id);

  // PubNub keeps only the latest messages for a device that is away.
  void forgetMessages() => _log.clear();

  // Presence drops a device that is silent for long.
  void timeOut(String id) {
    _forget(id);
    _tellPresence('timeout', id);
  }

  void _forget(String id) {
    _states.remove(id);
    _timeouts.remove(id)?.cancel();
  }

  void _add(String channel, String senderId, Object? payload, {int type = 0}) {
    _log.add((
      time: ++_time,
      message: {
        'a': '1',
        'c': channel,
        'd': payload,
        'e': type,
        'f': 0,
        'i': senderId,
        'p': {'t': '$_time', 'r': 1},
      },
    ));
    for (final handler in _waiting.toList()) {
      handler.deliver();
    }
  }

  void _tellPresence(String action, String id, {Object? state}) {
    if (!watchesChannel) return;

    _add('$channel-pnpres', '', {
      'action': action,
      'uuid': id,
      'occupancy': _states.length,
      'timestamp': 0,
      'data': ?state,
    });
  }

  void notice(String id) {
    if (!watchesChannel || _states.containsKey(id)) return;

    Timer(presenceDelay, () {
      if (_states.containsKey(id)) return;
      _states[id] = null;
      _tellPresence('join', id);
    });
  }

  String _batch(int since) => jsonEncode({
    't': {'t': '$_time', 'r': 1},
    'm': [
      for (final (:time, :message) in _log)
        if (time > since) message,
    ],
  });

  Object? _answer(List<String> path, Map<String, String> query, String id) {
    switch (path) {
      case ['signal' || 'publish', _, _, _, _, _, final json]:
        _add(
          channel,
          id,
          jsonDecode(json),
          type: path.first == 'signal' ? 1 : 0,
        );
        return [1, 'Sent', '$_time'];
      case ['v2', 'presence', _, _, 'channel', _]:
        if (_list case final list?) return list;

        final list = {
          'status': 200,
          'message': 'OK',
          'occupancy': _states.length,
          'uuids': [
            for (final MapEntry(key: uuid, value: state) in _states.entries)
              {'uuid': uuid, 'state': ?state},
          ],
        };
        if (listAge > Duration.zero) {
          _list = list;
          Timer(listAge, () => _list = null);
        }
        return list;
      case ['v2', 'presence', _, _, 'channel', _, 'heartbeat']:
        notice(id);
        _timeouts[id]?.cancel();
        _timeouts[id] = Timer(
          Duration(seconds: int.parse(query['heartbeat']!)),
          () => timeOut(id),
        );
        return {'status': 200, 'message': 'OK', 'service': 'Presence'};
      case ['v2', 'presence', _, _, 'channel', _, 'leave']:
        _forget(id);
        _tellPresence('leave', id);
        return {'status': 200, 'action': 'leave', 'message': 'OK'};
      case ['v2', 'presence', _, _, 'channel', _, 'uuid', _, 'data']:
        final state = jsonDecode(query['state']!);
        if (_states.containsKey(id)) _states[id] = state;
        _tellPresence('state-change', id, state: state);
        return {'status': 200, 'message': 'OK', 'payload': state};
      default:
        throw StateError('Unknown request: $path');
    }
  }
}

class _Networking implements INetworkingModule {
  final FakePubNub _server;

  _Networking(this._server);

  @override
  void register(Core core) {}

  @override
  Uri getOrigin() => Uri.https('fake');

  @override
  Future<IRequestHandler> handler() async => _Handler(_server);
}

class _Handler extends IRequestHandler {
  final FakePubNub _server;
  final _response = Completer<IResponse>();

  String deviceId = '';
  int _since = 0;

  _Handler(this._server) {
    // Nobody waits for it when the answer came at once.
    _response.future.ignore();
  }

  @override
  bool get isCancelled => _response.isCompleted;

  @override
  void cancel([dynamic reason]) {
    _server._waiting.remove(this);
    if (!isCancelled) _response.completeError(RequestCancelException(reason));
  }

  void fail() {
    _server._waiting.remove(this);
    if (!isCancelled) _response.completeError(RequestOtherException('offline'));
  }

  void deliver() {
    if (_server._log.every((entry) => entry.time <= _since)) return;

    _server._waiting.remove(this);
    if (!isCancelled) _response.complete(_Response(_server._batch(_since)));
  }

  @override
  Future<IResponse> response(Request request) async {
    final uri = request.uri!;
    deviceId = uri.queryParameters['uuid'] ?? uri.pathSegments[7];
    if (_server._offline.contains(deviceId)) {
      throw RequestOtherException('offline');
    }
    if (uri.toString().length > FakePubNub._maxUriLength) {
      throw RequestOtherException('the message is too long');
    }
    if (uri.pathSegments.take(2).join('/') != 'v2/subscribe') {
      await _server.onRequest?.call(uri.pathSegments, deviceId);
      final answer = jsonEncode(
        _server._answer(uri.pathSegments, uri.queryParameters, deviceId),
      );
      await _server.onAnswer?.call(uri.pathSegments, deviceId);
      return _Response(answer);
    }

    if (_server.countsSubscriptions) _server.notice(deviceId);
    _since = int.parse(uri.queryParameters['tt']!);
    // The first request only tells the time to go on from.
    if (_since == 0) {
      return _Response(
        jsonEncode({
          't': {'t': '${_server._time}', 'r': 1},
          'm': const <Object>[],
        }),
      );
    }

    _server._waiting.add(this);
    deliver();
    return _response.future;
  }
}

class _Response implements IResponse {
  @override
  final String text;

  _Response(this.text);

  @override
  int get statusCode => 200;

  @override
  Map<String, List<String>> get headers => const {};

  @override
  List<int> get byteList => utf8.encode(text);
}
