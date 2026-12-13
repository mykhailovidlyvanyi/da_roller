//lib/repositories/pubnub_game_table_repository.dart

import 'dart:async';

import 'package:pubnub/pubnub.dart';

import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/services/roll_record_json_codec.dart';

// A table is a PubNub channel named after its PIN. Presence tells who is at
// the table, each player's presence state holds the name of their
// character, and every roll is one message in the channel.
class PubNubGameTableRepository implements GameTableRepository {
  static const String channelPrefix = 'da_roller.table.';

  const PubNubGameTableRepository();

  @override
  Future<GameTableSession> join({
    required PubNubKeys keys,
    required String pin,
    required String playerId,
    required String name,
  }) async {
    final pubnub = PubNub(
      defaultKeyset: Keyset(
        publishKey: keys.publishKey,
        subscribeKey: keys.subscribeKey,
        userId: UserId(playerId),
      ),
    );

    final session = _PubNubGameTableSession(
      pubnub: pubnub,
      channel: '$channelPrefix$pin',
      playerId: playerId,
      name: name,
    );

    try {
      await session._start();
    } catch (error) {
      await session._close();
      throw GameTableException(_details(error));
    }

    return session;
  }
}

class _PubNubGameTableSession implements GameTableSession {
  static const _codec = RollRecordJsonCodec();
  static const _rollType = 'roll';

  final PubNub _pubnub;
  final String _channel;
  final String _playerId;
  String _name;

  // Names of the players at the table by their ids. An empty name is a
  // player whose name has not come yet.
  final Map<String, String> _names = {};

  final _playersController = StreamController<List<TablePlayer>>.broadcast();
  final _rollsController = StreamController<RollRecord>.broadcast();

  Subscription? _subscription;
  final List<StreamSubscription<Object?>> _listeners = [];

  _PubNubGameTableSession({
    required this._pubnub,
    required this._channel,
    required this._playerId,
    required this._name,
  });

  @override
  List<TablePlayer> get players {
    final others =
        _names.entries
            .where((entry) => entry.key != _playerId)
            .map((entry) => TablePlayer(playerId: entry.key, name: entry.value))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));

    return List.unmodifiable([
      TablePlayer(playerId: _playerId, name: _name),
      ...others,
    ]);
  }

  @override
  Stream<List<TablePlayer>> get playersChanges => _playersController.stream;

  @override
  Stream<RollRecord> get rolls => _rollsController.stream;

  // Checks both keys before the player is told they are at the table: the
  // here now call needs a working subscribe key and Presence, the signal a
  // working publish key.
  Future<void> _start() async {
    await _refreshPlayers();
    await _pubnub.signal(_channel, {'type': 'hello'});

    final subscription = _pubnub.subscribe(
      channels: {_channel},
      withPresence: true,
    );
    _subscription = subscription;

    _listeners
      ..add(subscription.messages.listen(_onMessage))
      ..add(subscription.presence.listen(_onPresence));

    await _pubnub.setState({'name': _name}, channels: {_channel});
    _notifyPlayers();
  }

  @override
  Future<void> publishRoll(RollRecord record) async {
    try {
      await _pubnub.publish(_channel, {
        'type': _rollType,
        ..._codec.encode(record),
      });
    } catch (error) {
      throw GameTableException(_details(error));
    }
  }

  @override
  Future<void> rename(String name) async {
    if (name == _name) return;

    _name = name;
    _notifyPlayers();

    try {
      await _pubnub.setState({'name': name}, channels: {_channel});
    } catch (error) {
      throw GameTableException(_details(error));
    }
  }

  @override
  Future<void> leave() async {
    try {
      await _pubnub.announceLeave(channels: {_channel});
    } catch (_) {
      // The player leaves anyway; Presence drops them after its timeout.
    }

    await _close();
  }

  Future<void> _close() async {
    for (final listener in _listeners) {
      await listener.cancel();
    }
    _listeners.clear();

    await _subscription?.cancel();
    _subscription = null;

    await _pubnub.dispose();
    await _playersController.close();
    await _rollsController.close();
  }

  void _onMessage(Envelope envelope) {
    // PubNub sends the rolls of this player back to them; the history has
    // them already.
    if (envelope.uuid.value == _playerId) return;

    final payload = envelope.payload;
    if (payload is! Map || payload['type'] != _rollType) return;

    final record = _codec.decode(payload);
    if (record != null && !_rollsController.isClosed) {
      _rollsController.add(record);
    }
  }

  void _onPresence(PresenceEvent event) {
    final playerId = event.uuid?.value;

    switch (event.action) {
      case PresenceAction.join when playerId != null:
        _names.putIfAbsent(playerId, () => _nameFromState(event.state));
      case PresenceAction.stateChange when playerId != null:
        _names[playerId] = _nameFromState(event.state);
      case PresenceAction.leave || PresenceAction.timeout when playerId != null:
        _names.remove(playerId);
      case PresenceAction.interval:
        // With many players PubNub sends changes in batches, or only asks
        // for a fresh list.
        if (event.hereNowRefresh) {
          unawaited(_refreshPlayers().then((_) => _notifyPlayers()));
          return;
        }
        for (final id in event.join) {
          _names.putIfAbsent(id.value, () => '');
        }
        for (final id in [...event.leave, ...event.timeout]) {
          _names.remove(id.value);
        }
      default:
        return;
    }

    _notifyPlayers();
  }

  Future<void> _refreshPlayers() async {
    final result = await _pubnub.hereNow(
      channels: {_channel},
      stateInfo: StateInfo.all,
    );

    final occupants = result.channels[_channel]?.uuids.values ?? const [];

    _names
      ..clear()
      ..addEntries(
        occupants.map(
          (occupant) => MapEntry(occupant.uuid, _nameFromState(occupant.state)),
        ),
      );
  }

  void _notifyPlayers() {
    if (!_playersController.isClosed) _playersController.add(players);
  }

  static String _nameFromState(Object? state) {
    final name = state is Map ? state['name'] : null;

    return name is String ? name : '';
  }
}

String _details(Object error) =>
    error is PubNubException ? error.message : error.toString();
