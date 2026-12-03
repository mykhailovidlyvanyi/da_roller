//lib/models/character/character_language_source.dart

enum CharacterLanguageSourceType {
  background,
  randomBackgroundBonus,
  talent,
  race,
  other,
}

class CharacterLanguageSource {
  final CharacterLanguageSourceType type;
  final String id;
  final bool canSpeak;
  final bool canRead;

  const CharacterLanguageSource({
    required this.type,
    required this.id,
    this.canSpeak = false,
    this.canRead = false,
  });
}
