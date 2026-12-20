// lib/services/character_class_service.dart

import 'dart:math';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';

import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/character_language_service.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';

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

    for (final power in classData.powersAt(1)) {
      if (power.selectionOptions.isEmpty) continue;

      final selectedOptions = character.classSelection.selectionsFor(power.id);

      if (selectedOptions.length != requiredOptionCount(character, power) ||
          selectedOptions.toSet().length != selectedOptions.length ||
          !selectedOptions.every(availableOptions(character, power).contains)) {
        return false;
      }
    }

    return TalentLanguageService.isChoiceValid(
      knownLanguages(character),
      selectedLanguages(character),
      requiredLanguageCount(character),
    );
  }

  // Key of the languages chosen for a level 1 talent, kept with the options
  // of the class powers.
  static const String talentLanguagesKey = 'talent_languages';

  static List<String> selectedLanguages(Character character) =>
      character.classSelection.selectionsFor(talentLanguagesKey);

  // The languages of the Background: during creation they are not on the
  // character yet.
  static Set<String> knownLanguages(Character character) =>
      TalentLanguageService.knownLanguages(
        CharacterLanguageService.withBackgroundLanguages(character),
      );

  // How many languages the chosen level 1 talents give.
  static int requiredLanguageCount(Character character) {
    final powers = selectedClass(character)?.powersAt(1) ?? const [];
    var count = 0;

    for (final power in powers) {
      final rank = power.rank;
      if (power.type != ClassPowerType.talent || rank == null) continue;

      for (final talentId in character.classSelection.selectionsFor(power.id)) {
        count += TalentLanguageService.requiredCount(
          knownLanguages(character),
          talentId,
          rank,
        );
      }
    }

    return count;
  }

  // Options of a level 1 power the character may take: talents only with
  // their requirements met.
  static List<String> availableOptions(Character character, ClassPower power) {
    return power.type == ClassPowerType.talent
        ? ClassLevelPowerService.options(character, power)
        : power.selectionOptions;
  }

  // How many options of a level 1 power the player has to take. Fewer than
  // usual when low attributes leave too few talents, so that the step can
  // still be passed. A talent that only lacks a weapon group the player can
  // choose for the class counts as open.
  static int requiredOptionCount(Character character, ClassPower power) {
    final groups =
        selectedClass(character)?.additionalWeaponGroupSelection?.options ??
        const <WeaponGroup>[];
    final withGroups = groups.fold(
      character,
      (current, group) => current.addWeaponProficiency(
        group,
        CharacterWeaponProficiencySource(
          type: CharacterWeaponProficiencySourceType.characterClass,
          id: character.info.characterClassId,
        ),
      ),
    );

    return min(
      power.selectionCount,
      availableOptions(withGroups, power).length,
    );
  }

  // Drops the chosen options the character may no longer take, for example a
  // talent whose weapon group was returned, and the languages of a talent
  // that is no longer chosen.
  static Character withoutUnavailableOptions(Character character) {
    final classData = selectedClass(character);
    if (classData == null) return character;

    final selections = Map.of(character.classSelection.powerSelections);

    for (final power in classData.powersAt(1)) {
      final selected = selections[power.id];
      if (selected == null) continue;

      final available = availableOptions(character, power);
      final kept = selected.where(available.contains).toList();

      if (kept.isEmpty) {
        selections.remove(power.id);
      } else {
        selections[power.id] = kept;
      }
    }

    final updated = character.copyWith(
      classSelection: character.classSelection.copyWith(
        powerSelections: selections,
      ),
    );

    if (!selections.containsKey(talentLanguagesKey) ||
        requiredLanguageCount(updated) > 0) {
      return updated;
    }

    return updated.copyWith(
      classSelection: updated.classSelection.copyWith(
        powerSelections: {...selections}..remove(talentLanguagesKey),
      ),
    );
  }

  // The Class step is complete when the selected class is still available,
  // all of its required selections are made, starting Health is rolled and,
  // for a class with Mana, starting Mana is rolled.
  static bool isStepComplete(Character character) {
    return availableClassesFor(character)
            .contains(character.info.characterClassId) &&
        isSelectionComplete(character) &&
        character.health != null &&
        (!hasMana(character) || character.mana != null);
  }

  // True when the selected available class has Mana (Mage).
  static bool hasMana(Character character) {
    return selectedClass(character)?.baseMana != null;
  }

  // The selected class while it is still available, or null.
  static CharacterClass? selectedClass(Character character) {
    final selectedClassId = character.info.characterClassId;

    if (!availableClassesFor(character).contains(selectedClassId)) {
      return null;
    }

    return findById(selectedClassId);
  }

  // Current value of an attribute, bonuses included.
  static int attributeValue(Character character, String name) {
    for (final attribute in character.attributes) {
      if (attribute.name == name) return attribute.value;
    }

    return 0;
  }

  // Constitution added to starting Health.
  static int startingHealthConstitution(Character character) {
    return attributeValue(character, CharacterHealth.attributeName);
  }

  // Starting Health without the die: the class base value plus
  // Constitution. Null while no available class is selected.
  static int? startingHealthModifier(Character character) {
    final characterClass = selectedClass(character);

    if (characterClass == null) return null;

    return characterClass.baseHealth + startingHealthConstitution(character);
  }

  // Keeps level 1 Health with its parts: the class base value, the current
  // Constitution and the rolled 1d6. Sets max and current Health to it.
  // Returns the character unchanged while no available class is selected.
  static Character withStartingHealthRoll(Character character, int roll) {
    final characterClass = selectedClass(character);

    if (characterClass == null) return character;

    final health = CharacterHealth.starting(
      baseHealth: characterClass.baseHealth,
      constitution: startingHealthConstitution(character),
      roll: roll,
    );

    return _withMaxHealth(character.copyWith(health: health), health.maxHealth);
  }

  // Discards starting Health; max and current Health go back to default.
  static Character withoutStartingHealth(Character character) {
    return _withMaxHealth(
      character.copyWith(clearHealth: true),
      CharacterCombat().maxHealth,
    );
  }

  // Magic added to starting Mana.
  static int startingManaMagic(Character character) {
    return attributeValue(character, CharacterMana.attributeName);
  }

  // Starting Mana without the die: the class base value plus Magic.
  // Null while no available class with Mana is selected.
  static int? startingManaModifier(Character character) {
    final baseMana = selectedClass(character)?.baseMana;

    if (baseMana == null) return null;

    return baseMana + startingManaMagic(character);
  }

  // Keeps level 1 Mana with its parts: the class base value, the current
  // Magic and the rolled 1d6. Sets max and current Mana to it.
  // Returns the character unchanged while no available class with Mana
  // is selected.
  static Character withStartingManaRoll(Character character, int roll) {
    final baseMana = selectedClass(character)?.baseMana;

    if (baseMana == null) return character;

    final mana = CharacterMana.starting(
      baseMana: baseMana,
      magic: startingManaMagic(character),
      roll: roll,
    );

    return _withMaxMana(character.copyWith(mana: mana), mana.maxMana);
  }

  // Discards starting Mana; max and current Mana go back to default.
  static Character withoutStartingMana(Character character) {
    return _withMaxMana(
      character.copyWith(clearMana: true),
      CharacterCombat().maxMana,
    );
  }

  // Discards starting Health and Mana.
  static Character withoutStartingResources(Character character) {
    return withoutStartingMana(withoutStartingHealth(character));
  }

  static Character _withMaxMana(Character character, int? mana) {
    final combat = character.combat;

    return character.copyWith(
      combat: CharacterCombat(
        shieldActive: combat.shieldActive,
        maxHealth: combat.maxHealth,
        currentHealth: combat.currentHealth,
        maxMana: mana,
        currentMana: mana,
        bonusHealth: combat.bonusHealth,
        bonusMana: combat.bonusMana,
        damageTaken: combat.damageTaken,
        includeArmor: combat.includeArmor,
        penetratingDamage: combat.penetratingDamage,
        isMounted: combat.isMounted,
        isProne: combat.isProne,
        dyingRoundsPassed: combat.dyingRoundsPassed,
        customValues: combat.customValues,
      ),
    );
  }

  static Character _withMaxHealth(Character character, int health) {
    final combat = character.combat;

    return character.copyWith(
      combat: CharacterCombat(
        shieldActive: combat.shieldActive,
        maxHealth: health,
        currentHealth: health,
        maxMana: combat.maxMana,
        currentMana: combat.currentMana,
        bonusHealth: combat.bonusHealth,
        bonusMana: combat.bonusMana,
        damageTaken: combat.damageTaken,
        includeArmor: combat.includeArmor,
        penetratingDamage: combat.penetratingDamage,
        isMounted: combat.isMounted,
        isProne: combat.isProne,
        dyingRoundsPassed: combat.dyingRoundsPassed,
        customValues: combat.customValues,
      ),
    );
  }

  // Weapon groups granted by the selected class: its own groups plus the
  // additional groups selected for it. Empty while the class is unavailable.
  static Set<WeaponGroup> classWeaponGroups(Character character) {
    final characterClass = selectedClass(character);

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

  // Weapon proficiencies granted at character creation: the groups of the
  // class first, then the groups of Background rolls. A group the class
  // already grants is not added twice: its roll may grant a Focus instead.
  static List<CharacterWeaponProficiency> creationWeaponProficiencies(
    Character character,
  ) {
    final classSource = CharacterWeaponProficiencySource(
      type: CharacterWeaponProficiencySourceType.characterClass,
      id: character.info.characterClassId,
    );
    final proficiencies = [
      for (final group in classWeaponGroups(character))
        CharacterWeaponProficiency(group: group, source: classSource),
    ];

    final bonuses = character.rollBackgroundBonuses;

    for (var index = 0; index < bonuses.length; index++) {
      final bonus = bonuses[index];
      final group = bonus.weaponGroup;

      if (bonus.type != CharacterRollBackgroundBonusType.weaponProficiency ||
          group == null ||
          proficiencies.any((proficiency) => proficiency.group == group)) {
        continue;
      }

      proficiencies.add(
        CharacterWeaponProficiency(
          group: group,
          source: CharacterWeaponProficiencySource(
            type: CharacterWeaponProficiencySourceType.backgroundRoll,
            id: CharacterBackgroundService.rollBonusKey(index + 1),
          ),
        ),
      );
    }

    // TODO: Add weapon proficiencies granted by other sources:
    // race, background, talents, abilities, etc.

    return proficiencies;
  }

  // Gives sources to weapon groups saved without them: the class, then a
  // Background roll, else other. Files of version 1 kept only the groups.
  static List<CharacterWeaponProficiency> withSources(
    Character character,
    List<WeaponGroup> groups,
  ) {
    final creation = creationWeaponProficiencies(character);

    return [
      for (final group in groups)
        creation
                .where((proficiency) => proficiency.group == group)
                .firstOrNull ??
            CharacterWeaponProficiency(
              group: group,
              source: const CharacterWeaponProficiencySource(
                type: CharacterWeaponProficiencySourceType.other,
                id: '',
              ),
            ),
    ];
  }

  // Recalculates the final weapon proficiency list.
  // Also grants or removes roll bonus fallback Focuses, which depend on the
  // weapon groups the class grants.
  static Character withUpdatedWeaponProficiencies(Character character) {
    final creation = creationWeaponProficiencies(character);

    return character.copyWith(
      weaponProficiencies: [
        ...creation,
        // Groups from level up and other sources stay.
        ...character.weaponProficiencies.where(
          (proficiency) =>
              !_isCreationSource(proficiency.source) &&
              !creation.any((gained) => gained.group == proficiency.group),
        ),
      ],
      attributes: CharacterBackgroundService.syncRollBonusFallbackFocuses(
        character.attributes,
        character.rollBackgroundBonuses,
        classWeaponGroups: classWeaponGroups(character),
      ),
    );
  }

  static bool _isCreationSource(CharacterWeaponProficiencySource source) {
    return source.type == CharacterWeaponProficiencySourceType.characterClass ||
        source.type == CharacterWeaponProficiencySourceType.backgroundRoll;
  }
}
