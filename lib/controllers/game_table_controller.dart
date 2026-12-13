//lib/controllers/game_table_controller.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/repositories/pubnub_game_table_repository.dart';

enum GameTableStatus { away, joining, seated }

// The table this device sits at. Rolls made here go to the other players,
// and their rolls go to the roll history.
class GameTableController extends ChangeNotifier {
  static final _pinPattern = RegExp(r'^[A-Z0-9]{4,12}$');

  final GameTableRepository _repository;
  final RollHistoryController _rollHistory;

  // Who this device is at every table. New on each start of the app.
  final String playerId;

  GameTableStatus _status = GameTableStatus.away;
  String? _pin;
  PubNubKeys? _keys;
  List<TablePlayer> _players = const [];

  GameTableSession? _session;
  final List<StreamSubscription<Object?>> _listeners = [];

  bool _isDisposed = false;

  GameTableController({
    required this._rollHistory,
    GameTableRepository? repository,
    String? playerId,
  }) : _repository = repository ?? const PubNubGameTableRepository(),
       playerId = playerId ?? const Uuid().v4();

  GameTableStatus get status => _status;
  bool get isSeated => _status == GameTableStatus.seated;

  // PIN of the table, while seated at one.
  String? get pin => _pin;

  // The keys of the last table joined, so the player enters only the PIN
  // next time. Kept until the app is closed.
  PubNubKeys? get keys => _keys;

  // Everyone at the table, this player first.
  List<TablePlayer> get players => _players;

  // The PIN in the form tables are found by, or null when it cannot be one:
  // 4 to 12 letters or digits, case ignored.
  static String? normalizePin(String text) {
    final pin = text.trim().toUpperCase();

    return _pinPattern.hasMatch(pin) ? pin : null;
  }

  // Sits at the table with the given PIN under the name of the character,
  // leaving the current table first. Throws a GameTableException when the
  // table cannot be reached; the player is then away.
  Future<void> join({
    required PubNubKeys keys,
    required String pin,
    required String name,
  }) async {
    if (_status == GameTableStatus.joining) return;

    await leave();

    _status = GameTableStatus.joining;
    _notify();

    final GameTableSession session;

    try {
      session = await _repository.join(
        keys: keys,
        pin: pin,
        playerId: playerId,
        name: name,
      );
    } catch (_) {
      _status = GameTableStatus.away;
      _notify();
      rethrow;
    }

    if (_isDisposed) {
      await session.leave();
      return;
    }

    _session = session;
    _keys = keys;
    _pin = pin;
    _players = session.players;
    _status = GameTableStatus.seated;

    _listeners
      ..add(session.playersChanges.listen(_onPlayersChanged))
      ..add(session.rolls.listen(_rollHistory.add));

    _notify();
  }

  Future<void> leave() async {
    final session = _session;
    if (session == null) return;

    // The player is away at once; the goodbye to the table may take a
    // moment on a slow network.
    final listeners = List.of(_listeners);
    _listeners.clear();
    _session = null;
    _pin = null;
    _players = const [];
    _status = GameTableStatus.away;
    _notify();

    for (final listener in listeners) {
      await listener.cancel();
    }
    await session.leave();
  }

  // Sends a roll made on this device to the other players. A roll that
  // cannot be sent stays only in the history of this device.
  Future<void> shareRoll(RollRecord record) async {
    final session = _session;
    if (session == null || record.isRemote) return;

    try {
      await session.publishRoll(record);
    } on GameTableException catch (error) {
      debugPrint('Roll was not sent to the table: ${error.details}');
    }
  }

  // Shows this player under the name of another character.
  Future<void> rename(String name) async {
    final session = _session;
    if (session == null) return;

    try {
      await session.rename(name);
    } on GameTableException catch (error) {
      debugPrint('Name was not sent to the table: ${error.details}');
    }
  }

  void _onPlayersChanged(List<TablePlayer> players) {
    _players = players;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(leave());
    super.dispose();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }
}
