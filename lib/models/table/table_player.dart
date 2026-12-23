//lib/models/table/table_player.dart

// A player at the table, named after their character.
class TablePlayer {
  // Id of the device of the player, as PubNub knows it.
  final String playerId;

  final String name;

  // Whether the game master plays on that device. A hero may act from it too.
  final bool isGameMaster;

  const TablePlayer({
    required this.playerId,
    required this.name,
    this.isGameMaster = false,
  });

  @override
  bool operator ==(Object other) =>
      other is TablePlayer &&
      other.playerId == playerId &&
      other.name == name &&
      other.isGameMaster == isGameMaster;

  @override
  int get hashCode => Object.hash(playerId, name, isGameMaster);
}
