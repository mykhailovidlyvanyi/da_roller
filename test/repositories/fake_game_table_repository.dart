//test/repositories/fake_game_table_repository.dart

import 'dart:async';

import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/table/table_player.dart';
import 'package:da_roller/repositories/game_table_repository.dart';

// A table without a network. Tests add other players and their rolls, and
// read what this player sent.
class FakeGameTableRepository implements GameTableRepository {
  // When set, join fails with these details.
  String? failure;

  // Players already at the table when this player joins.
  List<TablePlayer> otherPlayers;

  FakeGameTableSession? session;
  PubNubKeys? joinedKeys;
  String? joinedPin;

  FakeGameTableRepository({this.otherPlayers = const []});

  @override
  Future<GameTableSession> join({
    required PubNubKeys keys,
    required String pin,
    required String playerId,
    required String name,
  }) async {
    final failure = this.failure;
    if (failure != null) throw GameTableException(failure);

    joinedKeys = keys;
    joinedPin = pin;

    return session = FakeGameTableSession(
      me: TablePlayer(playerId: playerId, name: name),
      others: otherPlayers,
    );
  }
}

class FakeGameTableSession implements GameTableSession {
  TablePlayer _me;
  final List<TablePlayer> _others;

  final published = <RollRecord>[];
  bool hasLeft = false;

  final _playersController = StreamController<List<TablePlayer>>.broadcast();
  final _rollsController = StreamController<RollRecord>.broadcast();

  FakeGameTableSession({required this._me, required List<TablePlayer> others})
    : _others = List.of(others);

  @override
  List<TablePlayer> get players => [_me, ..._others];

  @override
  Stream<List<TablePlayer>> get playersChanges => _playersController.stream;

  @override
  Stream<RollRecord> get rolls => _rollsController.stream;

  void addPlayer(TablePlayer player) {
    _others.add(player);
    _playersController.add(players);
  }

  void receiveRoll(RollRecord record) => _rollsController.add(record);

  @override
  Future<void> publishRoll(RollRecord record) async {
    published.add(record);
  }

  @override
  Future<void> rename(String name) async {
    _me = TablePlayer(playerId: _me.playerId, name: name);
    _playersController.add(players);
  }

  @override
  Future<void> leave() async {
    hasLeft = true;
  }
}
