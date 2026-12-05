//lib/models/character/character_focus_source.dart

enum CharacterFocusSourceType {
  background,
  characterClass,
  specialAbility,
  custom,
}

class CharacterFocusSource {
  final CharacterFocusSourceType type;

  // Identifies the specific source, e.g. soldier,
  // warrior_level_2, warrior_level_5.
  final String id;

  const CharacterFocusSource({required this.type, required this.id});

  @override
  bool operator ==(Object other) =>
      other is CharacterFocusSource && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}
