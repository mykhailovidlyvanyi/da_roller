//lib/services/character_creation_navigation.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';

class CharacterCreationNavigation {
  final List<CharacterCreationStep> steps;

  const CharacterCreationNavigation({
    this.steps = CharacterCreationStep.values,
  });

  // The steps the character goes through: the Grimoire step only for mages.
  factory CharacterCreationNavigation.forCharacter(Character character) {
    return CharacterCreationNavigation(
      steps: CharacterCreationStep.values
          .where(
            (step) =>
                step != CharacterCreationStep.grimoire || character.info.isMage,
          )
          .toList(),
    );
  }

  // A missing or unknown step starts from the first step.
  int _getCurrentIndex(CharacterCreationStep? step) {
    final index = step == null ? -1 : steps.indexOf(step);
    return index == -1 ? 0 : index;
  }

  CharacterCreationStep getCurrentStep(CharacterCreationStep? step) {
    if (steps.isEmpty) {
      throw StateError('Character creation steps cannot be empty.');
    }

    return steps[_getCurrentIndex(step)];
  }

  CharacterCreationStep? getNextStep(CharacterCreationStep? step) {
    if (steps.isEmpty) return null;

    final index = _getCurrentIndex(step);

    if (index >= steps.length - 1) return null;

    return steps[index + 1];
  }

  CharacterCreationStep? getPreviousStep(CharacterCreationStep? step) {
    if (steps.isEmpty) return null;

    final index = _getCurrentIndex(step);

    if (index <= 0) return null;

    return steps[index - 1];
  }

  bool canGoNext(CharacterCreationStep? step) => getNextStep(step) != null;

  bool canGoPrevious(CharacterCreationStep? step) =>
      getPreviousStep(step) != null;

  double getProgress(CharacterCreationStep? step) {
    if (steps.isEmpty) return 0;

    final index = _getCurrentIndex(step);

    return (index + 1) / steps.length;
  }
}
