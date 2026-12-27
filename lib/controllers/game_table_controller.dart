//lib/controllers/game_table_controller.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/repositories/battle_map_exchange.dart';
import 'package:da_roller/repositories/game_table_repository.dart';
import 'package:da_roller/repositories/pubnub_game_table_repository.dart';
import 'package:da_roller/repositories/target_test_exchange.dart';

enum GameTableStatus { away, joining, seated }

// The table this device sits at. Rolls made here go to the other players,
// and their rolls go to the roll history. The battle map is the one of the
// table while the device sits there, and stays here when it leaves. The tests
// between characters go to the table too.
class GameTableController extends ChangeNotifier {
  static final _pinPattern = RegExp(r'^[A-Z0-9]{4,12}$');

  final GameTableRepository _repository;
  final RollHistoryController _rollHistory;
  final BattleMapController? _battleMap;
  final TargetTestsController? _targetTests;

  // Who this device is at every table. New on each start of the app.
  final String playerId;

  GameTableStatus _status = GameTableStatus.away;
  String? _pin;
  PubNubKeys? _keys;
  List<TablePlayer> _players = const [];
  bool _isGameMaster = false;

  // Who this player became while they were joining, null when nobody new.
  ({String name, bool isGameMaster})? _renamed;

  GameTableSession? _session;
  final List<StreamSubscription<Object?>> _listeners = [];

  // The goodbye to the last table, which may still be on its way.
  Future<void>? _leaving;

  bool _isDisposed = false;

  GameTableController({
    required this._rollHistory,
    this._battleMap,
    this._targetTests,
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

  bool get isGameMaster => _isGameMaster;

  // Whether nobody else can have an NPC this device does not know. The game
  // master loses them when the app starts anew, but the map keeps the tokens.
  bool get isOnlyGameMaster => switch (_status) {
    GameTableStatus.away => true,
    GameTableStatus.joining => false,
    // A player whose name has not come yet may be a game master.
    GameTableStatus.seated =>
      isListed &&
          !_players
              .skip(1)
              .any((player) => player.isGameMaster || player.name.isEmpty),
  };

  // False when PubNub does not tell who is at the table.
  bool get isListed => _session?.isListed ?? true;

  // The PIN in the form tables are found by, or null when it cannot be one:
  // 4 to 12 letters or digits, case ignored.
  static String? normalizePin(String text) {
    final pin = text.trim().toUpperCase();

    return _pinPattern.hasMatch(pin) ? pin : null;
  }

  // Sits at the table with the given PIN under the name of the character,
  // leaving the current table first. Throws a GameTableException when the
  // table cannot be reached; the player is then away. [isGameMaster] stays
  // until this device leaves the table, whatever characters it plays there.
  Future<void> join({
    required PubNubKeys keys,
    required String pin,
    required String name,
    bool isGameMaster = false,
  }) async {
    if (_status == GameTableStatus.joining) return;

    // A goodbye that comes after this player is back would take them away.
    final leaving = leave();
    _status = GameTableStatus.joining;
    _renamed = null;
    _notify();
    await leaving;

    final GameTableSession session;

    try {
      session = await _repository.join(
        keys: keys,
        pin: pin,
        playerId: playerId,
        name: name,
        isGameMaster: isGameMaster,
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
    _isGameMaster = isGameMaster;
    _status = GameTableStatus.seated;

    _listeners
      ..add(session.playersChanges.listen(_onPlayersChanged))
      ..add(session.rolls.listen(_rollHistory.add));
    _battleMap?.connect(TableBattleMapExchange(session, deviceId: playerId));
    _targetTests?.connect(TableTargetTestExchange(session));

    _notify();

    if (_renamed case (:final name, :final isGameMaster)) {
      unawaited(rename(name, isGameMaster: isGameMaster));
    }
  }

  Future<void> leave() async {
    if (_session case final session?) _leaving = _leave(session);
    await _leaving;
  }

  Future<void> _leave(GameTableSession session) async {
    // The player is away at once; the goodbye to the table may take a
    // moment on a slow network.
    final listeners = List.of(_listeners);
    _listeners.clear();
    _session = null;
    _pin = null;
    _players = const [];
    _isGameMaster = false;
    _status = GameTableStatus.away;
    // TODO: Consider how a player who leaves in the middle of a fight goes on. The
    // fight stays on their map and nobody there can end it, so they cannot level up
    // and wait for the turn of another one. It could be paused while they are away,
    // but not removed: the sheets would lose their effects, and the first one back
    // at an empty table would bring the others a map without the fight.
    // The app that closes takes the map with it.
    if (!_isDisposed) _battleMap?.connect(LocalBattleMapExchange());
    final lastTests = _isDisposed ? null : _targetTests?.disconnect();
    _notify();

    for (final listener in listeners) {
      await listener.cancel();
    }
    await lastTests;
    await session.leave();
  }

  // Sends a roll made on this device to the other players, without its
  // details when it hides them. A roll that cannot be sent stays only in the history of this device.
  Future<void> shareRoll(RollRecord record) async {
    final session = _session;
    if (session == null || record.isRemote) return;

    try {
      await session.publishRoll(
        record.hidesDetails ? record.withoutDetails() : record,
      );
    } on GameTableException catch (error) {
      debugPrint('Roll was not sent to the table: ${error.details}');
    }
  }

  // Shows this player under the name of another character, or as the game
  // master.
  Future<void> rename(String name, {bool isGameMaster = false}) async {
    if (_status == GameTableStatus.joining) {
      _renamed = (
        name: name,
        isGameMaster: isGameMaster || (_renamed?.isGameMaster ?? false),
      );
      return;
    }

    final session = _session;
    if (session == null) return;

    // The session tells of the change through playersChanges. Screens rename
    // while they are built, when the listeners must not be called.
    _isGameMaster = _isGameMaster || isGameMaster;
    await session.rename(name, isGameMaster: _isGameMaster);
  }

  // Looks for what the table did while the app was away from the screen.
  Future<void> refresh() async => _session?.refresh();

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
