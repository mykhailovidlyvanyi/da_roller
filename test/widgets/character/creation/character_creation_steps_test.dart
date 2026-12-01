//test/widgets/character/creation/character_creation_steps_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';

void main() {
  group('CharacterCreationSteps', () {
    test('contains unique step IDs', () {
      final ids = characterCreationSteps.map((step) => step.id).toList();

      expect(ids.toSet().length, ids.length);
    });

    test('contains Class step after Background step', () {
      final backgroundIndex = characterCreationSteps.indexWhere(
        (step) => step.id == 'background',
      );

      final classIndex = characterCreationSteps.indexWhere(
        (step) => step.id == 'class',
      );

      expect(backgroundIndex, greaterThanOrEqualTo(0));
      expect(classIndex, backgroundIndex + 1);
    });

    test('contains Defence and Speed after Class step', () {
      final classIndex = characterCreationSteps.indexWhere(
        (step) => step.id == 'class',
      );

      final defenceIndex = characterCreationSteps.indexWhere(
        (step) => step.id == 'defence-and-speed',
      );

      expect(defenceIndex, classIndex + 1);
    });

    test('has the expected Class step title', () {
      final classStep = characterCreationSteps.firstWhere(
        (step) => step.id == 'class',
      );

      expect(classStep.title, 'Class');
    });

    test('contains Goals and Relationships as the last step', () {
      expect(characterCreationSteps.last.id, 'goals-and-relationships');
    });

    test('has the expected Goals and Relationships step title', () {
      final step = characterCreationSteps.firstWhere(
        (step) => step.id == 'goals-and-relationships',
      );

      expect(step.title, 'Goals and Relationships');
    });
  });
}
