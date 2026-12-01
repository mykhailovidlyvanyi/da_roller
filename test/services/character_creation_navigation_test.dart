//test/services/character_creation_navigation_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/services/character_creation_navigation.dart';

void main() {
  late CharacterCreationNavigation navigation;

  setUp(() {
    navigation = const CharacterCreationNavigation();
  });

  group('getCurrentStep', () {
    test('returns the first step when step ID is null', () {
      expect(navigation.getCurrentStep(null).id, 'attributes');
    });

    test('returns the requested step', () {
      expect(navigation.getCurrentStep('race').id, 'race');
    });

    test('returns the first step for an unknown ID', () {
      expect(navigation.getCurrentStep('unknown').id, 'attributes');
    });
  });

  group('getNextStep', () {
    test('returns the next step', () {
      expect(navigation.getNextStep('attributes')?.id, 'race');
    });

    test('returns null on the last step', () {
      expect(navigation.getNextStep('goals-and-relationships'), isNull);
    });
  });

  group('getPreviousStep', () {
    test('returns the previous step', () {
      expect(navigation.getPreviousStep('race')?.id, 'attributes');
    });

    test('returns null on the first step', () {
      expect(navigation.getPreviousStep('attributes'), isNull);
    });
  });

  group('canGoNext and canGoPrevious', () {
    test('checks navigation availability', () {
      expect(navigation.canGoNext('attributes'), isTrue);
      expect(navigation.canGoPrevious('attributes'), isFalse);

      expect(navigation.canGoNext('goals-and-relationships'), isFalse);
      expect(navigation.canGoPrevious('goals-and-relationships'), isTrue);
    });
  });

  group('getProgress', () {
    test('returns progress for the first step', () {
      expect(
        navigation.getProgress('attributes'),
        1 / characterCreationSteps.length,
      );
    });

    test('returns progress for a middle step', () {
      final classIndex = characterCreationSteps.indexWhere(
        (step) => step.id == 'class',
      );

      expect(
        navigation.getProgress('class'),
        (classIndex + 1) / characterCreationSteps.length,
      );
    });

    test('returns 100% progress for the last step', () {
      expect(navigation.getProgress('goals-and-relationships'), 1);
    });
  });

  test('supports a custom step sequence', () {
    const customSteps = [
      CharacterCreationStep(id: 'race', title: 'Race'),
      CharacterCreationStep(id: 'class', title: 'Class'),
    ];

    const customNavigation = CharacterCreationNavigation(steps: customSteps);

    expect(customNavigation.getNextStep('race')?.id, 'class');
    expect(customNavigation.getPreviousStep('class')?.id, 'race');
    expect(customNavigation.getProgress('class'), 1);
  });
}
