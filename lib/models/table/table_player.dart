//lib/models/table/table_player.dart

// A player at the table, named after their character.
class TablePlayer {
  // Id of the device of the player, as PubNub knows it.
  final String playerId;

  final String name;

  const TablePlayer({required this.playerId, required this.name});

  @override
  bool operator ==(Object other) =>
      other is TablePlayer && other.playerId == playerId && other.name == name;

  @override
  int get hashCode => Object.hash(playerId, name);
}
