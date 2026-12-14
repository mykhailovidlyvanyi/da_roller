//lib/models/character/background_resistance.dart

// A bonus or penalty a Background gives to the ability tests that resist
// something, such as spells.
class BackgroundResistance {
  // Key of the name and description in resistance_translations.dart.
  final String id;

  // Added to the tests the resistance covers. Negative for a penalty.
  final int bonus;

  const BackgroundResistance({required this.id, required this.bonus});
}
