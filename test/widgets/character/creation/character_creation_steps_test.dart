//test/widgets/character/creation/character_creation_steps_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/l10n/character_creation_step/character_creation_step_name_translations.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';

void main() {
  const steps = CharacterCreationStep.values;

  group('CharacterCreationStep', () {
    test('contains unique step IDs', () {
      final ids = steps.map((step) => step.id).toList();

      expect(ids.toSet().length, ids.length);
    });

    test('keeps stable step IDs', () {
      expect(steps.map((step) => step.id), [
        'attributes',
        'race',
        'gender',
        'background',
        'class',
        'grimoire',
        'name-and-appearances',
        'equipment',
        'goals-and-relationships',
      ]);
    });

    test('contains Class step after Background step', () {
      expect(
        steps.indexOf(CharacterCreationStep.characterClass),
        steps.indexOf(CharacterCreationStep.background) + 1,
      );
    });

    test('contains Goals and Relationships as the last step', () {
      expect(steps.last, CharacterCreationStep.goalsAndRelationships);
    });

    test('finds a step by its ID', () {
      expect(
        CharacterCreationStep.fromId('class'),
        CharacterCreationStep.characterClass,
      );
      expect(CharacterCreationStep.fromId('unknown'), isNull);
      expect(CharacterCreationStep.fromId(null), isNull);
    });
  });

  group('getCharacterCreationStepName', () {
    test('has an English name for every step', () {
      for (final step in steps) {
        expect(
          characterCreationStepNameTranslations['en']![step.nameId],
          isNotNull,
          reason: '${step.id} has no English name',
        );
      }
    });

    test('returns the expected names', () {
      expect(
        getCharacterCreationStepName(
          CharacterCreationStep.characterClass,
          'en',
        ),
        'Class',
      );
      expect(
        getCharacterCreationStepName(
          CharacterCreationStep.goalsAndRelationships,
          'en',
        ),
        'Goals and Relationships',
      );
    });

    test('falls back to English for an unknown language', () {
      expect(
        getCharacterCreationStepName(CharacterCreationStep.race, 'xx'),
        'Race',
      );
    });
  });
}
