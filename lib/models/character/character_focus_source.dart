//lib/models/character/character_focus_source.dart

enum CharacterFocusSourceType {
  background,
  characterClass,
  specialAbility,
  // The focus every level up gives, see CharacterLevelService.
  level,
  custom,
}

class CharacterFocusSource {
  final CharacterFocusSourceType type;

  // Identifies the specific source, e.g. soldier, warrior_level_2 or
  // level_5 for the focus of level 5.
  final String id;

  const CharacterFocusSource({required this.type, required this.id});

  @override
  bool operator ==(Object other) =>
      other is CharacterFocusSource && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}
