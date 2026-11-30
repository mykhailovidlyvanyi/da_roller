//lib/models/character/starting_resource.dart

class StartingResource {
  final int baseValue;
  final String? attributeName;
  final int diceCount;
  final int diceSides;

  const StartingResource({
    required this.baseValue,
    this.attributeName,
    this.diceCount = 0,
    this.diceSides = 6,
  });

  /// Calculates the resource value using attribute and dice results.
  int calculate({
    Map<String, int> attributes = const {},
    List<int> diceResults = const [],
  }) {
    if (diceResults.length != diceCount) {
      throw ArgumentError(
        'Expected $diceCount dice results, '
        'but received ${diceResults.length}.',
      );
    }

    for (final result in diceResults) {
      if (result < 1 || result > diceSides) {
        throw ArgumentError('Dice result must be between 1 and $diceSides.');
      }
    }

    final attributeValue = attributeName == null
        ? 0
        : attributes[attributeName] ?? 0;

    final diceTotal = diceResults.fold<int>(
      0,
      (total, result) => total + result,
    );

    return baseValue + attributeValue + diceTotal;
  }
}
