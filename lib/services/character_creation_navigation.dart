//lib/services/character_creation_navigation.dart

import 'package:da_roller/models/character/character_creation_steps.dart';

class CharacterCreationNavigation {
  final List<CharacterCreationStep> steps;

  const CharacterCreationNavigation({this.steps = characterCreationSteps});

  int _getCurrentIndex(String? stepId) {
    final index = steps.indexWhere((step) => step.id == stepId);
    return index == -1 ? 0 : index;
  }

  CharacterCreationStep getCurrentStep(String? stepId) {
    if (steps.isEmpty) {
      throw StateError('Character creation steps cannot be empty.');
    }

    return steps[_getCurrentIndex(stepId)];
  }

  CharacterCreationStep? getNextStep(String? stepId) {
    if (steps.isEmpty) return null;

    final index = _getCurrentIndex(stepId);

    if (index >= steps.length - 1) return null;

    return steps[index + 1];
  }

  CharacterCreationStep? getPreviousStep(String? stepId) {
    if (steps.isEmpty) return null;

    final index = _getCurrentIndex(stepId);

    if (index <= 0) return null;

    return steps[index - 1];
  }

  bool canGoNext(String? stepId) => getNextStep(stepId) != null;

  bool canGoPrevious(String? stepId) => getPreviousStep(stepId) != null;

  double getProgress(String? stepId) {
    if (steps.isEmpty) return 0;

    final index = _getCurrentIndex(stepId);

    return (index + 1) / steps.length;
  }
}
