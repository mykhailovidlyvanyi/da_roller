//lib/models/dice/roll_target.dart

// Who a roll was made against: a token of the battle map, by its label at the
// time of the roll and its id.
class RollTarget {
  final String name;
  final String tokenId;

  // The character of a hero token, so the history of that hero shows the
  // rolls made against them. Null for an NPC.
  final String? characterId;

  const RollTarget({
    required this.name,
    required this.tokenId,
    this.characterId,
  });

  @override
  bool operator ==(Object other) =>
      other is RollTarget &&
      other.name == name &&
      other.tokenId == tokenId &&
      other.characterId == characterId;

  @override
  int get hashCode => Object.hash(name, tokenId, characterId);

  @override
  String toString() => 'RollTarget($name, $tokenId, $characterId)';
}
