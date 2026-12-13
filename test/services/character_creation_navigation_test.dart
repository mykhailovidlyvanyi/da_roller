//test/services/character_creation_navigation_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/services/character_creation_navigation.dart';

void main() {
  late CharacterCreationNavigation navigation;

  const steps = CharacterCreationStep.values;

  setUp(() {
    navigation = const CharacterCreationNavigation();
  });

  group('getCurrentStep', () {
    test('returns the first step when the step is null', () {
      expect(navigation.getCurrentStep(null), CharacterCreationStep.attributes);
    });

    test('returns the requested step', () {
      expect(
        navigation.getCurrentStep(CharacterCreationStep.race),
        CharacterCreationStep.race,
      );
    });

    test('returns the first step for a step outside the sequence', () {
      const customNavigation = CharacterCreationNavigation(
        steps: [CharacterCreationStep.race, CharacterCreationStep.gender],
      );

      expect(
        customNavigation.getCurrentStep(CharacterCreationStep.equipment),
        CharacterCreationStep.race,
      );
    });
  });

  group('getNextStep', () {
    test('returns the next step', () {
      expect(
        navigation.getNextStep(CharacterCreationStep.attributes),
        CharacterCreationStep.race,
      );
    });

    test('returns null on the last step', () {
      expect(
        navigation.getNextStep(CharacterCreationStep.goalsAndRelationships),
        isNull,
      );
    });
  });

  group('getPreviousStep', () {
    test('returns the previous step', () {
      expect(
        navigation.getPreviousStep(CharacterCreationStep.race),
        CharacterCreationStep.attributes,
      );
    });

    test('returns null on the first step', () {
      expect(
        navigation.getPreviousStep(CharacterCreationStep.attributes),
        isNull,
      );
    });
  });

  group('canGoNext and canGoPrevious', () {
    test('checks navigation availability', () {
      expect(navigation.canGoNext(CharacterCreationStep.attributes), isTrue);
      expect(
        navigation.canGoPrevious(CharacterCreationStep.attributes),
        isFalse,
      );

      expect(
        navigation.canGoNext(CharacterCreationStep.goalsAndRelationships),
        isFalse,
      );
      expect(
        navigation.canGoPrevious(CharacterCreationStep.goalsAndRelationships),
        isTrue,
      );
    });
  });

  group('getProgress', () {
    test('returns progress for the first step', () {
      expect(
        navigation.getProgress(CharacterCreationStep.attributes),
        1 / steps.length,
      );
    });

    test('returns progress for a middle step', () {
      final classIndex = steps.indexOf(CharacterCreationStep.characterClass);

      expect(
        navigation.getProgress(CharacterCreationStep.characterClass),
        (classIndex + 1) / steps.length,
      );
    });

    test('returns 100% progress for the last step', () {
      expect(
        navigation.getProgress(CharacterCreationStep.goalsAndRelationships),
        1,
      );
    });
  });

  test('supports a custom step sequence', () {
    const customNavigation = CharacterCreationNavigation(
      steps: [CharacterCreationStep.race, CharacterCreationStep.characterClass],
    );

    expect(
      customNavigation.getNextStep(CharacterCreationStep.race),
      CharacterCreationStep.characterClass,
    );
    expect(
      customNavigation.getPreviousStep(CharacterCreationStep.characterClass),
      CharacterCreationStep.race,
    );
    expect(
      customNavigation.getProgress(CharacterCreationStep.characterClass),
      1,
    );
  });

  group('forCharacter', () {
    Character character(String classId) {
      return Character(info: CharacterInfo(characterClassId: classId));
    }

    test('puts the Grimoire step after the Class step for a mage', () {
      final mageNavigation = CharacterCreationNavigation.forCharacter(
        character('mage'),
      );

      expect(
        mageNavigation.getNextStep(CharacterCreationStep.characterClass),
        CharacterCreationStep.grimoire,
      );
      expect(
        mageNavigation.getNextStep(CharacterCreationStep.grimoire),
        CharacterCreationStep.nameAndAppearances,
      );
    });

    test('skips the Grimoire step for other classes', () {
      for (final classId in ['', 'warrior', 'rogue']) {
        final classNavigation = CharacterCreationNavigation.forCharacter(
          character(classId),
        );

        expect(
          classNavigation.getNextStep(CharacterCreationStep.characterClass),
          CharacterCreationStep.nameAndAppearances,
        );
      }
    });
  });
}
