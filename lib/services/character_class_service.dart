// lib/services/character_class_service.dart

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';

import 'package:da_roller/services/character_background_service.dart';

// Class rules used during character creation.
class CharacterClassService {
  CharacterClassService._();

  // Finds a Class using its stable ID.
  static CharacterClass? findById(String id) {
    for (final characterClass in characterClassData) {
      if (characterClass.id == id) return characterClass;
    }

    return null;
  }

  // Returns classes available for the selected race, gender, and background.
  static List<String> availableClasses({
    required String race,
    required String gender,
    required String backgroundId,
  }) {
    final background = CharacterBackgroundService.findAvailable(
      backgroundId,
      race: race,
      gender: gender,
    );

    if (background == null) return characterClasses;

    final backgroundClasses = background.getBackgroundClassChooseOneForRace(
      race,
    );

    return backgroundClasses.isEmpty ? characterClasses : backgroundClasses;
  }

  // Classes available for the character's current race, gender and background.
  static List<String> availableClassesFor(Character character) {
    return availableClasses(
      race: character.info.race,
      gender: character.info.gender,
      backgroundId: character.info.backgroundId,
    );
  }

  // Checks whether all required class selections have been completed.
  static bool isSelectionComplete(Character character) {
    final selectedClassId = character.info.characterClassId;

    if (selectedClassId.isEmpty) return false;

    final classData = findById(selectedClassId);

    if (classData == null) return false;

    final weaponSelection = classData.additionalWeaponGroupSelection;

    if (weaponSelection != null) {
      final selectedGroups = character.classSelection.additionalWeaponGroups;

      if (selectedGroups.length != weaponSelection.selectionCount ||
          selectedGroups.toSet().length != selectedGroups.length ||
          !selectedGroups.every(weaponSelection.options.contains)) {
        return false;
      }
    }

    for (final power in classData.powers) {
      if (power.selectionOptions.isEmpty) continue;

      final selectedOptions = character.classSelection.selectionsFor(
        power.name,
      );

      if (selectedOptions.length != power.selectionCount ||
          selectedOptions.toSet().length != selectedOptions.length ||
          !selectedOptions.every(power.selectionOptions.contains)) {
        return false;
      }
    }

    return true;
  }

  // The Class step is complete when the selected class is still available
  // and all of its required selections are made.
  static bool isStepComplete(Character character) {
    return availableClassesFor(character)
            .contains(character.info.characterClassId) &&
        isSelectionComplete(character);
  }

  // Weapon groups granted by the selected class: its own groups plus the
  // additional groups selected for it. Empty while the class is unavailable.
  static Set<WeaponGroup> classWeaponGroups(Character character) {
    final selectedClassId = character.info.characterClassId;

    if (!availableClassesFor(character).contains(selectedClassId)) {
      return {};
    }

    final characterClass = findById(selectedClassId);

    if (characterClass == null) return {};

    final groups = <WeaponGroup>{...characterClass.weaponGroups};
    final selection = characterClass.additionalWeaponGroupSelection;

    if (selection != null) {
      groups.addAll(
        character.classSelection.additionalWeaponGroups.where(
          selection.options.contains,
        ),
      );
    }

    return groups;
  }

  // Collects weapon proficiencies granted by all character creation sources.
  static List<WeaponGroup> weaponProficiencies(Character character) {
    final proficiencies = classWeaponGroups(character);

    // Weapon proficiencies granted by Background rolls. A group the class
    // already grants is not added twice: its roll may grant a Focus instead.
    for (final bonus in character.rollBackgroundBonuses) {
      if (bonus.type == CharacterRollBackgroundBonusType.weaponProficiency) {
        proficiencies.add(bonus.weaponGroup!);
      }
    }

    // TODO: Add weapon proficiencies granted by other sources:
    // race, background, talents, abilities, etc.

    return proficiencies.toList();
  }

  // Recalculates the final weapon proficiency list.
  // Also grants or removes roll bonus fallback Focuses, which depend on the
  // weapon groups the class grants.
  static Character withUpdatedWeaponProficiencies(Character character) {
    return character.copyWith(
      weaponProficiencies: weaponProficiencies(character),
      attributes: CharacterBackgroundService.syncRollBonusFallbackFocuses(
        character.attributes,
        character.rollBackgroundBonuses,
        classWeaponGroups: classWeaponGroups(character),
      ),
    );
  }
}
