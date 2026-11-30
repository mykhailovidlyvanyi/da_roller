//lib/models/character/character_creation_steps.dart

class CharacterCreationStep {
  final String id;
  final String title;

  const CharacterCreationStep({required this.id, required this.title});
}

const characterCreationSteps = [
  CharacterCreationStep(id: 'attributes', title: 'Attributes'),
  CharacterCreationStep(id: 'race', title: 'Race'),
  CharacterCreationStep(id: 'gender', title: 'Gender'),
  CharacterCreationStep(id: 'background', title: 'Background'),
  CharacterCreationStep(id: 'class', title: 'Class'),
  CharacterCreationStep(id: 'defence-and-speed', title: 'Defence and Speed'),
  CharacterCreationStep(
    id: 'name-and-appearances',
    title: 'Name and Appearances',
  ),
  CharacterCreationStep(id: 'equipment', title: 'Equipment'),
  CharacterCreationStep(
    id: 'goals-and-relationships',
    title: 'Goals and Relationships',
  ),
];
