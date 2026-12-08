//lib/models/character/character_talent_source.dart

enum CharacterTalentSourceType {
  classPower,
  // A talent rank a class power gave at level up.
  levelUp,
  background,
  race,
  other,
}

class CharacterTalentSource {
  final CharacterTalentSourceType type;

  /// Identifies the specific source, e.g. a class power name or background ID.
  final String id;

  const CharacterTalentSource({required this.type, required this.id});
}
