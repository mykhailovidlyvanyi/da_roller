//lib/models/dice/roll_target.dart

// Who a roll was made against: a token of the battle map, by its label at the
// time of the roll and its id.
class RollTarget {
  final String name;
  final String tokenId;

  const RollTarget({required this.name, required this.tokenId});

  @override
  bool operator ==(Object other) =>
      other is RollTarget && other.name == name && other.tokenId == tokenId;

  @override
  int get hashCode => Object.hash(name, tokenId);

  @override
  String toString() => 'RollTarget($name, $tokenId)';
}
