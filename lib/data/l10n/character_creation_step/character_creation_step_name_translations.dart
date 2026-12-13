//lib/data/l10n/character_creation_step/character_creation_step_name_translations.dart

import 'package:da_roller/models/character/character_creation_steps.dart';

const Map<String, Map<String, String>> characterCreationStepNameTranslations = {
  'en': {
    'creation_step.attributes.name': 'Attributes',
    'creation_step.race.name': 'Race',
    'creation_step.gender.name': 'Gender',
    'creation_step.background.name': 'Background',
    'creation_step.class.name': 'Class',
    'creation_step.grimoire.name': 'Grimoire',
    'creation_step.name-and-appearances.name': 'Name and Appearances',
    'creation_step.equipment.name': 'Equipment',
    'creation_step.goals-and-relationships.name': 'Goals and Relationships',
  },
  'uk': {
    'creation_step.attributes.name': 'Атрибути',
    'creation_step.race.name': 'Раса',
    'creation_step.gender.name': 'Стать',
    'creation_step.background.name': 'Походження',
    'creation_step.class.name': 'Клас',
    'creation_step.grimoire.name': 'Ґримуар',
    'creation_step.name-and-appearances.name': "Ім'я та зовнішність",
    'creation_step.equipment.name': 'Спорядження',
    'creation_step.goals-and-relationships.name': 'Цілі та стосунки',
  },
};

String getCharacterCreationStepName(
  CharacterCreationStep step,
  String languageCode,
) {
  return characterCreationStepNameTranslations[languageCode]?[step.nameId] ??
      characterCreationStepNameTranslations['en']?[step.nameId] ??
      step.id;
}
