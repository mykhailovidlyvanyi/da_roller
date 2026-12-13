//lib/models/character/character_creation_steps.dart

// Character creation steps, in the order they are shown.
enum CharacterCreationStep {
  attributes('attributes'),
  race('race'),
  gender('gender'),
  background('background'),
  characterClass('class'),
  // Shown only to mages.
  grimoire('grimoire'),
  nameAndAppearances('name-and-appearances'),
  equipment('equipment'),
  goalsAndRelationships('goals-and-relationships');

  const CharacterCreationStep(this.id);

  // Stable ID, safe to store. Do not change it when renaming a value.
  final String id;

  // Translation key of the step name.
  String get nameId => 'creation_step.$id.name';

  // Finds a step by its stable ID.
  static CharacterCreationStep? fromId(String? id) {
    for (final step in values) {
      if (step.id == id) return step;
    }

    return null;
  }
}
