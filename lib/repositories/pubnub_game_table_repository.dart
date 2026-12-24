//lib/repositories/pubnub_game_table_repository.dart

import 'dart:async';

import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:pubnub/core.dart'
    show Core, INetworkingModule, IParserModule, ParserException;
import 'package:pubnub/pubnub.dart';

import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/battle_map_event.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/services/battle_map_json_codec.dart';
import 'package:da_roller/services/roll_record_json_codec.dart';
import 'package:da_roller/services/target_test_json_codec.dart';

// A table is a PubNub channel named after its PIN. Presence tells who is at
// the table, each player's presence state holds the name of their
// character, and every roll and event of the battle map or of a test is one
// message in the channel.
class PubNubGameTableRepository implements GameTableRepository {
  static const String channelPrefix = 'da_roller.table.';

  // By default a player back online could wait for over half a minute.
  static final _retries = RetryPolicy.exponential(maximumDelay: 5000);

  // Tests answer the requests themselves; they go to PubNub otherwise.
  final INetworkingModule Function()? networking;

  const PubNubGameTableRepository({this.networking});

  @override
  Future<GameTableSession> join({
    required PubNubKeys keys,
    required String pin,
    required String playerId,
    required String name,
    bool isGameMaster = false,
  }) async {
    final pubnub = PubNub(
      // Over HTTP/2 a subscription that starts anew would stay on the same
      // connection, even one that is long dead.
      networking:
          networking?.call() ??
          NetworkingModule(retryPolicy: _retries, enableHttp2: false),
      parser: _TableParser(),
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
      me: (name: name, isGameMaster: isGameMaster),
    );

    try {
      await session._start();
    } catch (error) {
      await session.leave();
      throw GameTableException(_details(error));
    }

    return session;
  }
}

// PubNub leaves the state out for a player who has not sent it yet, and the
// library then fails to read the whole list of players.
class _TableParser implements IParserModule {
  @override
  void register(Core core) {}

  @override
  Future<T> decode<T>(String input, {String type = 'json'}) async {
    try {
      final json = jsonDecode(input);
      if (json case {'uuids': final List<Object?> occupants}) {
        for (final occupant in occupants) {
          if (occupant is Map<String, dynamic>) {
            occupant['state'] ??= <String, dynamic>{};
          }
        }
      }

      return json as T;
    } catch (error) {
      throw ParserException('Cannot read the answer of PubNub.', error);
    }
  }

  @override
  Future<String> encode<T>(T input, {String type = 'json'}) async =>
      jsonEncode(input);
}

// What the presence state of a player tells.
typedef _PlayerState = ({String name, bool isGameMaster});

// Something Presence tells about the players, by their ids.
typedef _PlayersChange = void Function(Map<String, _PlayerState> states);

class _PubNubGameTableSession implements GameTableSession {
  static const _codec = RollRecordJsonCodec();
  static const _mapCodec = BattleMapJsonCodec();
  static const _testCodec = TargetTestJsonCodec();
  static const _rollType = 'roll';

  // How long the table may take to hear this player.
  static const _startTimeout = Duration(seconds: 15);

  // Presence hears of a player a moment after they subscribe.
  static const _presenceDelay = Duration(milliseconds: 500);
  static const _maxPresenceChecks = 10;

  // On a slow network this many checks would take minutes.
  static const _maxPresenceWait = Duration(seconds: 10);

  // PubNub may answer with a list of players that is 3 seconds old.
  static const _maxListAge = Duration(seconds: 4);

  // Presence knows only of the players who tell it that they are here: with new
  // keys a subscription is no sign of it. It forgets one who has been silent for
  // the timeout. A hidden tab of a browser may be a minute late.
  static const _heartbeatInterval = Duration(minutes: 2);
  static const _heartbeatTimeout = Duration(minutes: 5);

  // Between two tries to come back to the table.
  static const _recoveryDelay = Duration(seconds: 3);

  // Before an event is sent once more.
  static const _resendDelay = Duration(seconds: 1);

  // How long an event of this player may take to come back to them.
  static const _echoTimeout = Duration(seconds: 10);

  static const _PlayerState _unknown = (name: '', isGameMaster: false);

  final PubNub _pubnub;
  final String _channel;
  final String _playerId;
  _PlayerState _me;

  // The players at the table by their ids. An empty name is a player whose
  // name has not come yet.
  final Map<String, _PlayerState> _states = {};

  // For each list of players that is on its way, what Presence has told since it
  // was asked for, and shortly before. The list may be older than that.
  final Set<List<_PlayersChange>> _changesSinceAsked = {};

  // What it has told in the last [_maxListAge], oldest first.
  final List<_PlayersChange> _recentChanges = [];

  // Runs while a list that lacked somebody may still be the one PubNub gives.
  Timer? _strangerTimer;

  final _playersController = StreamController<List<TablePlayer>>.broadcast();
  final _rollsController = StreamController<RollRecord>.broadcast();
  final _mapEventsController = StreamController<BattleMapEvent>.broadcast();
  final _testEventsController = StreamController<TargetTestEvent>.broadcast();
  final _gapsController = StreamController<void>.broadcast();

  Subscription? _subscription;
  final List<StreamSubscription<Object?>> _listeners = [];

  bool _isClosed = false;
  bool _isRecovering = false;

  // The subscription may have broken since the last try to start it anew.
  bool _mayBeBroken = false;

  // Of the events of this player that have not come back yet, by their ids.
  final Map<String, Timer> _echoTimers = {};

  Timer? _heartbeatTimer;

  // The last word to Presence that this player is here.
  Future<void>? _heartbeat;

  // While the state of this player is on its way.
  Future<void>? _sendingState;

  _PubNubGameTableSession({
    required this._pubnub,
    required this._channel,
    required this._playerId,
    required this._me,
  });

  @override
  List<TablePlayer> get players {
    TablePlayer playerOf(String id, _PlayerState state) => TablePlayer(
      playerId: id,
      name: state.name,
      isGameMaster: state.isGameMaster,
    );
    final others = [
      for (final MapEntry(key: id, value: state) in _states.entries)
        if (id != _playerId) playerOf(id, state),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return List.unmodifiable([playerOf(_playerId, _me), ...others]);
  }

  @override
  bool get isListed => _states.containsKey(_playerId);

  @override
  Stream<List<TablePlayer>> get playersChanges => _playersController.stream;

  @override
  Stream<RollRecord> get rolls => _rollsController.stream;

  @override
  Stream<BattleMapEvent> get battleMapEvents => _mapEventsController.stream;

  @override
  Stream<TargetTestEvent> get targetTestEvents => _testEventsController.stream;

  @override
  Stream<void> get gaps => _gapsController.stream;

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
    final hasStarted = subscription.whenStarts;

    _listeners
      ..add(subscription.messages.listen(_onMessage, onError: (_) => refresh()))
      // PubNub gives up after a few tries, or at once when it does not know
      // what went wrong. The same errors come here too.
      ..add(subscription.presence.listen(_onPresence, onError: (_) {}))
      ..add(_pubnub.signals.networkIsUp.listen((_) => refresh()));

    // Nothing sent from here on is missed.
    await hasStarted.timeout(_startTimeout);
    await _introduce();
    _notifyPlayers();
    if (_isClosed) return;

    _heartbeatTimer = Timer.periodic(
      _heartbeatInterval,
      (_) => _tryOrRefresh(_sendHeartbeat),
    );
  }

  Future<void> _sendHeartbeat() async {
    if (_isClosed) return;

    await (_heartbeat = _pubnub.announceHeartbeat(
      channels: {_channel},
      heartbeat: _heartbeatTimeout.inSeconds,
    ));
  }

  // Learns who is at the table, and tells who this player is. Of two players
  // who come at the same time at least the later one has to see the other.
  // Presence hears them one by one, so once this player is on its list,
  // everyone who came before is there too. It keeps no state of a player it
  // has not heard yet.
  Future<void> _introduce() async {
    await _sendHeartbeat();
    var isLate = false;
    final timer = Timer(_maxPresenceWait, () => isLate = true);
    try {
      for (var check = 0; check < _maxPresenceChecks && !isLate; check++) {
        final hasThisPlayer = await _refreshPlayers();
        if (_isClosed || hasThisPlayer) break;

        await Future<void>.delayed(_presenceDelay);
      }
    } finally {
      timer.cancel();
    }
    if (_isClosed || _states[_playerId] == _me) return;

    try {
      await _sendState();
    } catch (error) {
      if (isListed) rethrow;
      // Presence may not watch the table at all. If it does, it tells when this
      // player comes, and gets the state then.
      debugPrint('The name was not sent: ${_details(error)}');
    }
  }

  // One at a time, as an older state must not come after a newer one.
  Future<void> _sendState() => _sendingState ??= _sendLatestState()
      .whenComplete(() => _sendingState = null);

  Future<void> _sendLatestState() async {
    _PlayerState sent;
    do {
      sent = _me;
      await _pubnub.setState(
        {'name': sent.name, if (sent.isGameMaster) 'isGameMaster': true},
        channels: {_channel},
      );
    } while (!_isClosed && sent != _me);
  }

  @override
  Future<void> publishRoll(RollRecord record) =>
      _publish({'type': _rollType, ..._codec.encode(record)});

  @override
  Future<void> publishBattleMapEvent(BattleMapEvent event) =>
      _publishEvent(event.id, _mapCodec.encode(event));

  @override
  Future<void> publishTargetTestEvent(TargetTestEvent event) =>
      _publishEvent(event.id, _testCodec.encode(event));

  Future<void> _publishEvent(String id, Map<String, dynamic> message) async {
    // A subscription may break without a word, while sending still works.
    _echoTimers[id]?.cancel();
    _echoTimers[id] = Timer(_echoTimeout, refresh);
    try {
      await _publishTwice(message);
    } catch (_) {
      _echoTimers.remove(id)?.cancel();
      rethrow;
    }
  }

  // Once more when it fails. An event that did come, though the answer of
  // PubNub was lost, does no harm when it comes twice.
  Future<void> _publishTwice(Map<String, dynamic> message) async {
    try {
      await _publish(message, storeMessage: false);
    } on GameTableException {
      await Future<void>.delayed(_resendDelay);
      if (_isClosed) rethrow;
      await _publish(message, storeMessage: false);
    }
  }

  Future<void> _publish(
    Map<String, dynamic> message, {
    bool? storeMessage,
  }) async {
    try {
      await _pubnub.publish(_channel, message, storeMessage: storeMessage);
    } catch (error) {
      throw GameTableException(_details(error));
    }
  }

  @override
  Future<void> rename(String name, {required bool isGameMaster}) async {
    final me = (name: name, isGameMaster: isGameMaster);
    if (me == _me) return;

    _me = me;
    _notifyPlayers();

    await _tryOrRefresh(_sendState);
  }

  // Nobody else would tell the table when [action] fails.
  Future<void> _tryOrRefresh(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('The table does not know the player: ${_details(error)}');
      unawaited(refresh());
    }
  }

  // The subscription goes on from the last message it had, but PubNub keeps
  // only the latest ones, so some may be lost. Presence forgets a player who is
  // away for long, their name too. The subscription starts anew in any case: a
  // connection that broke while the phone slept may not tell of it for minutes.
  @override
  Future<void> refresh() async {
    _mayBeBroken = true;
    _stopAwaitingEchoes();
    if (_isClosed || _isRecovering) return;

    _isRecovering = true;
    while (!_isClosed) {
      _mayBeBroken = false;
      await _subscription?.restore();
      try {
        await _introduce();
        if (!_mayBeBroken) break;
      } catch (error) {
        debugPrint('The table is out of reach: ${_details(error)}');
      }
      await Future<void>.delayed(_recoveryDelay);
    }
    _isRecovering = false;
    if (_isClosed) return;

    _notifyPlayers();
    _gapsController.add(null);
  }

  @override
  Future<void> leave() async {
    final hasSubscribed = _subscription != null;
    // A subscription that still runs would bring the player back to the table.
    await _stopListening();
    if (hasSubscribed) {
      try {
        // One that comes after the goodbye would bring the player back too.
        await _heartbeat;
      } catch (_) {
        // It did not come.
      }
      try {
        await _pubnub.announceLeave(channels: {_channel});
      } catch (_) {
        // The player leaves anyway; Presence drops them after its timeout.
      }
    }

    await _close();
  }

  void _stopAwaitingEchoes() {
    for (final timer in _echoTimers.values) {
      timer.cancel();
    }
    _echoTimers.clear();
  }

  Future<void> _stopListening() async {
    _isClosed = true;
    _heartbeatTimer?.cancel();
    _strangerTimer?.cancel();
    _stopAwaitingEchoes();
    for (final listener in _listeners) {
      await listener.cancel();
    }
    _listeners.clear();

    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _close() async {
    await _stopListening();
    await _pubnub.dispose();
    await _playersController.close();
    await _rollsController.close();
    await _mapEventsController.close();
    await _testEventsController.close();
    await _gapsController.close();
  }

  void _onMessage(Envelope envelope) {
    if (_isClosed) return;

    final senderId = envelope.uuid.value;
    if (senderId != _playerId && !_states.containsKey(senderId)) {
      // Presence has not told of them yet.
      _askAboutStranger();
    }

    final payload = envelope.payload;
    if (_mapCodec.decode(payload) case final event?) {
      _echoTimers.remove(event.id)?.cancel();
      return _mapEventsController.add(event);
    }
    if (_testCodec.decode(payload) case final event?) {
      _echoTimers.remove(event.id)?.cancel();
      return _testEventsController.add(event);
    }

    // PubNub sends the rolls of this player back to them; the history has
    // them already.
    if (senderId == _playerId) return;
    if (payload is! Map || payload['type'] != _rollType) return;

    final record = _codec.decode(payload);
    if (record != null) _rollsController.add(record);
  }

  // Asks at once, and once more when the list cannot be an old one any more.
  void _askAboutStranger() {
    if (_strangerTimer != null) return;

    unawaited(_updatePlayers());
    _strangerTimer = Timer(_maxListAge, () {
      _strangerTimer = null;
      unawaited(_updatePlayers());
    });
  }

  void _onPresence(PresenceEvent event) {
    final playerId = event.uuid?.value;
    final hasLeft = switch (event.action) {
      PresenceAction.leave || PresenceAction.timeout => playerId == _playerId,
      PresenceAction.interval => [
        ...event.leave,
        ...event.timeout,
      ].any((id) => id.value == _playerId),
      _ => false,
    };
    // A late word: this player is here, but Presence has forgotten who it is.
    if (hasLeft) unawaited(_tryOrRefresh(_introduce));

    final hasCome = switch (event.action) {
      PresenceAction.join => playerId == _playerId,
      PresenceAction.interval => event.join.any((id) => id.value == _playerId),
      _ => false,
    };
    // What it was told before is lost.
    if (hasCome) unawaited(_tryOrRefresh(_sendState));

    switch (event.action) {
      case PresenceAction.join when playerId != null:
        _change(
          (states) =>
              states.putIfAbsent(playerId, () => _stateFrom(event.state)),
        );
      case PresenceAction.stateChange when playerId != null:
        _change((states) => states[playerId] = _stateFrom(event.state));
      case PresenceAction.leave || PresenceAction.timeout when playerId != null:
        _change((states) => states.remove(playerId));
      case PresenceAction.interval:
        // With many players PubNub sends changes in batches, or only asks
        // for a fresh list.
        if (event.hereNowRefresh) {
          unawaited(_updatePlayers());
          return;
        }
        _change((states) {
          for (final id in event.join) {
            states.putIfAbsent(id.value, () => _unknown);
          }
          for (final id in [...event.leave, ...event.timeout]) {
            states.remove(id.value);
          }
        });
      default:
        return;
    }

    _notifyPlayers();
  }

  void _change(_PlayersChange change) {
    change(_states);
    for (final changes in _changesSinceAsked) {
      changes.add(change);
    }
    _recentChanges.add(change);
    Timer(_maxListAge, () => _recentChanges.removeAt(0));
  }

  Future<void> _updatePlayers() async {
    if (_isClosed) return;

    try {
      await _refreshPlayers();
      _notifyPlayers();
    } catch (error) {
      debugPrint('Players of the table are not known: ${_details(error)}');
    }
  }

  // Returns whether this player is on the list as PubNub gave it: an older one
  // may lack those who came before.
  Future<bool> _refreshPlayers() async {
    final changes = [..._recentChanges];
    _changesSinceAsked.add(changes);

    final HereNowResult result;
    try {
      result = await _pubnub.hereNow(
        channels: {_channel},
        stateInfo: StateInfo.all,
      );
    } finally {
      _changesSinceAsked.remove(changes);
    }

    final occupants = result.channels[_channel]?.uuids.values ?? const [];

    _states
      ..clear()
      ..addEntries(
        occupants.map(
          (occupant) => MapEntry(occupant.uuid, _stateFrom(occupant.state)),
        ),
      );
    final hasThisPlayer = isListed;
    for (final change in changes) {
      change(_states);
    }
    return hasThisPlayer;
  }

  void _notifyPlayers() {
    if (!_playersController.isClosed) _playersController.add(players);
  }

  static _PlayerState _stateFrom(Object? state) => switch (state) {
    {'name': final String name} => (
      name: name,
      isGameMaster: state['isGameMaster'] == true,
    ),
    _ => _unknown,
  };
}

String _details(Object error) =>
    error is PubNubException ? error.message : error.toString();
