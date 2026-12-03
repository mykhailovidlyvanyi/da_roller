//lib/models/character/character_language_source.dart

enum CharacterLanguageSourceType {
  background,
  randomBackgroundBonus,
  homeCounty,
  talent,
  race,
  other,
}

class CharacterLanguageSource {
  final CharacterLanguageSourceType type;
  final String id;

  const CharacterLanguageSource({required this.type, required this.id});
}
