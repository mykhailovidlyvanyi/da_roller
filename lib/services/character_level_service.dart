//lib/services/character_level_service.dart

import 'package:da_roller/data/attribute_advance_costs.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/talent_focus_service.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';

// Level up rules.
//
// Every level adds Health (Constitution + 1d6 at levels 2-10, Constitution
// only at levels 11-20), Mana for classes with Mana (Magic + 1d6) and one
// attribute advance: a primary attribute of the class at even levels and a
// secondary one at odd levels. The advance adds to the progress of the
// attribute; once the progress reaches the cost of the next rating (see
// attributeAdvanceCosts) the attribute grows by 1 and keeps what is left over.
//
// Every level also gives one focus of the same kind of attribute as the
// advance. From level 11 on, a focus the character has in one of those
// attributes may be improved from +2 to +3 instead.
//
// Then come the class powers of the level, see ClassLevelPowerService.
// Their choices are checked on the character with the advance and the
// focus of the level, so a class focus cannot repeat the level focus.
//
// Every method is pure: it receives a Character and returns an updated copy.

// A focus the level may give: a new one or the improvement of one the
// character has.
class LevelUpFocusOption {
  final String focusId;

  // Uppercase, as CharacterAttribute.name.
  final String attributeName;

  final bool isImprovement;

  const LevelUpFocusOption({
    required this.focusId,
    required this.attributeName,
    required this.isImprovement,
  });
}

class CharacterLevelService {
  CharacterLevelService._();

  static const int maxLevel = Character.maxLevel;

  // Prefix of attribute bonus keys of level advances, for example 'level_2'.
  static const String advanceBonusKeyPrefix = 'level_';

  static String advanceBonusKey(int level) => '$advanceBonusKeyPrefix$level';

  // The level of an advance bonus key, or null for other keys.
  static int? advanceLevel(String bonusKey) {
    if (!bonusKey.startsWith(advanceBonusKeyPrefix)) return null;

    return int.tryParse(bonusKey.substring(advanceBonusKeyPrefix.length));
  }

  // A character being created has no level yet and cannot level up.
  static bool canLevelUp(Character character) {
    final level = character.level;

    return level != null && level < maxLevel;
  }

  // True when the advance of this level goes to a primary attribute.
  static bool isPrimaryAdvance(int level) => level.isEven;

  // Attributes that may take the advance of this level. Without a known
  // class, any attribute may.
  static List<String> advanceAttributes(Character character, int level) {
    final classId = character.info.characterClassId;

    for (final characterClass in characterClassData) {
      if (characterClass.id != classId) continue;

      return isPrimaryAdvance(level)
          ? characterClass.primaryAttributes
          : characterClass.secondaryAttributes;
    }

    return character.attributes.map((attribute) => attribute.name).toList();
  }

  static bool hasHealthRoll(int level) => CharacterHealth.levelHasRoll(level);

  // Classes with Mana gain it at every level.
  static bool hasMana(Character character) => character.mana != null;

  static int attributeValue(Character character, String name) {
    return _attribute(character, name)?.value ?? 0;
  }

  static CharacterAttribute? _attribute(Character character, String name) {
    for (final attribute in character.attributes) {
      if (attribute.name == name) return attribute;
    }

    return null;
  }

  // Advances spent on the attribute toward its next rating.
  static int advanceProgress(Character character, String name) {
    return _attribute(character, name)?.advanceProgress ?? 0;
  }

  // Advances needed to raise the attribute by 1, or null when the table has
  // no higher rating for it.
  static int? advanceCost(Character character, String name) {
    return advancesToReach(attributeValue(character, name) + 1);
  }

  // True when the advance of this level may go to the attribute.
  static bool canSpendAdvance(Character character, int level, String name) {
    return advanceAttributes(character, level).contains(name) &&
        advanceCost(character, name) != null;
  }

  // Spends the advance of the level on the attribute. When the progress
  // reaches the cost, the attribute grows by 1 with a bonus of the level.
  // What is left over stays as the progress toward the next rating, even when
  // it is enough for it: a level raises an attribute by no more than 1.
  static Character spendAdvance(Character character, int level, String name) {
    if (!canSpendAdvance(character, level, name)) {
      throw ArgumentError('The advance of level $level cannot go to $name.');
    }

    final cost = advanceCost(character, name)!;

    return character.copyWith(
      attributes: character.attributes.map((attribute) {
        if (attribute.name != name) return attribute;

        final progress = attribute.advanceProgress + 1;

        if (progress < cost) {
          return attribute.copyWith(advanceProgress: progress);
        }

        return attribute.copyWith(
          bonuses: {...attribute.bonuses, advanceBonusKey(level): 1},
          advanceProgress: progress - cost,
        );
      }).toList(),
    );
  }

  // The first level whose focus may improve one the character has.
  static const int focusImprovementLevel = 11;

  static bool canImproveFocus(int level) => level >= focusImprovementLevel;

  // The source of the focus a level gives, for example 'level_5'.
  static CharacterFocusSource focusSource(int level) {
    return CharacterFocusSource(
      type: CharacterFocusSourceType.level,
      id: advanceBonusKey(level),
    );
  }

  // Focuses the level may give, by the attributes of advanceAttributes:
  // new catalog focuses the character may have and does not have yet,
  // then, from level 11, the focuses of those attributes that are not
  // improved yet.
  static List<LevelUpFocusOption> focusOptions(Character character, int level) {
    final info = character.info;
    final ownedIds = {
      for (final attribute in character.attributes)
        for (final focus in attribute.focuses) focus.focusId,
    };
    final options = <LevelUpFocusOption>[];

    for (final name in advanceAttributes(character, level)) {
      for (final focus in focuses) {
        if (focus.attribute.toUpperCase() != name) continue;
        if (ownedIds.contains(focus.id)) continue;

        final isAvailable = focus.isAvailableFor(
          race: info.race,
          isGreyWarden: info.isGreyWarden,
          isTranquil: info.isTranquil,
        );

        if (!isAvailable) continue;

        options.add(
          LevelUpFocusOption(
            focusId: focus.id,
            attributeName: name,
            isImprovement: false,
          ),
        );
      }

      if (!canImproveFocus(level)) continue;

      final owned = _attribute(character, name)?.focuses ?? const [];
      final improvable = <String>{};

      for (final focus in owned) {
        if (focus.isImproved) continue;
        if (_isImproved(character, focus.focusId)) continue;

        improvable.add(focus.focusId);
      }

      options.addAll(
        improvable.map(
          (focusId) => LevelUpFocusOption(
            focusId: focusId,
            attributeName: name,
            isImprovement: true,
          ),
        ),
      );
    }

    return options;
  }

  static bool _isImproved(Character character, String focusId) {
    return character.attributes.any(
      (attribute) => attribute.focuses.any(
        (focus) => focus.focusId == focusId && focus.isImproved,
      ),
    );
  }

  static LevelUpFocusOption? focusOption(
    Character character,
    int level,
    String focusId,
  ) {
    for (final option in focusOptions(character, level)) {
      if (option.focusId == focusId) return option;
    }

    return null;
  }

  // True when the level may give the focus.
  static bool canTakeFocus(Character character, int level, String focusId) {
    return focusOption(character, level, focusId) != null;
  }

  // Gives the focus of the level: adds a new focus to its attribute or
  // improves the focus the character has.
  static Character takeFocus(Character character, int level, String focusId) {
    final option = focusOption(character, level, focusId);

    if (option == null) {
      throw ArgumentError('The focus of level $level cannot be $focusId.');
    }

    return character.copyWith(
      attributes: character.attributes.map((attribute) {
        if (attribute.name != option.attributeName) return attribute;

        if (!option.isImprovement) {
          return attribute.copyWith(
            focuses: [
              ...attribute.focuses,
              CharacterFocusAssignment(
                focusId: focusId,
                source: focusSource(level),
              ),
            ],
          );
        }

        var isDone = false;

        return attribute.copyWith(
          focuses: attribute.focuses.map((focus) {
            if (isDone || focus.focusId != focusId) return focus;

            isDone = true;

            return focus.copyWith(isImproved: true);
          }).toList(),
        );
      }).toList(),
    );
  }

  // Health this level adds. Needs the 1d6 roll at levels up to 10.
  static int healthGain(Character character, int level, int? roll) {
    final constitution = attributeValue(
      character,
      CharacterHealth.attributeName,
    );

    return constitution + (hasHealthRoll(level) ? roll ?? 0 : 0);
  }

  static int manaGain(Character character, int roll) {
    return attributeValue(character, CharacterMana.attributeName) + roll;
  }

  // The character with the advance, the focus and the class powers of
  // the level, or null when a choice does not suit the level.
  // powerChoices holds the choice of each class power by its id, languages
  // the ones chosen for a talent that gives them and talentFocuses the focuses
  // chosen for a talent, by its id.
  static Character? _applyChoices(
    Character character, {
    required int level,
    required String? attributeName,
    required String? focusId,
    required Map<String, String> powerChoices,
    required List<String> languages,
    required Map<String, List<String>> talentFocuses,
  }) {
    final powers = ClassLevelPowerService.powersAt(character, level);
    final powerIds = powers.map((power) => power.id).toSet();

    if (!powerChoices.keys.every(powerIds.contains)) return null;

    var result = character;

    if (attributeName != null) {
      result = spendAdvance(result, level, attributeName);
    }

    if (focusId != null) {
      result = takeFocus(result, level, focusId);
    }

    for (final power in powers) {
      final choice = powerChoices[power.id];

      if (!ClassLevelPowerService.isChoiceValid(result, power, choice)) {
        return null;
      }

      result = ClassLevelPowerService.apply(result, power, choice);
    }

    final isLanguagesDone = TalentLanguageService.isChoiceValid(
      TalentLanguageService.knownLanguages(character),
      languages,
      requiredLanguageCount(character, level, powerChoices),
    );

    if (!isLanguagesDone) return null;

    final talentIds = chosenTalents(character, level, powerChoices);
    if (!talentFocuses.keys.every(talentIds.contains)) return null;

    for (final talentId in talentIds) {
      final focusIds = talentFocuses[talentId] ?? const [];

      if (!TalentFocusService.isChoiceValid(result, talentId, focusIds)) {
        return null;
      }

      result = TalentFocusService.addFocuses(result, talentId, focusIds);
    }

    return TalentLanguageService.addLanguages(result, languages);
  }

  // The talents chosen at this level.
  static Set<String> chosenTalents(
    Character character,
    int level,
    Map<String, String> powerChoices,
  ) => {
    for (final power in ClassLevelPowerService.powersAt(character, level))
      if (power.type == ClassPowerType.talent) ?powerChoices[power.id],
  };

  // How many languages the talents chosen at this level give.
  static int requiredLanguageCount(
    Character character,
    int level,
    Map<String, String> powerChoices,
  ) {
    var count = 0;

    for (final power in ClassLevelPowerService.powersAt(character, level)) {
      final talentId = powerChoices[power.id];
      if (power.type != ClassPowerType.talent || talentId == null) continue;

      final rank = ClassLevelPowerService.nextTalentLevel(character, talentId);
      if (rank == null) continue;

      count += TalentLanguageService.requiredCount(
        TalentLanguageService.knownLanguages(character),
        talentId,
        rank,
      );
    }

    return count;
  }

  // The character with the choices of the level that suit it, applied in
  // the order of levelUp; the others are left out. With beforePowerId it
  // stops at that class power: its options are made for the result.
  static Character preview(
    Character character, {
    required int level,
    String? attributeName,
    String? focusId,
    Map<String, String> powerChoices = const {},
    String? beforePowerId,
  }) {
    var result = character;

    if (attributeName != null &&
        canSpendAdvance(result, level, attributeName)) {
      result = spendAdvance(result, level, attributeName);
    }

    if (focusId != null && canTakeFocus(result, level, focusId)) {
      result = takeFocus(result, level, focusId);
    }

    for (final power in ClassLevelPowerService.powersAt(character, level)) {
      if (power.id == beforePowerId) break;

      final choice = powerChoices[power.id];

      if (choice == null ||
          !ClassLevelPowerService.isChoiceValid(result, power, choice)) {
        continue;
      }

      result = ClassLevelPowerService.apply(result, power, choice);
    }

    return result;
  }

  // True when every choice of the level is made. The advance must be spent
  // unless no attribute of the level can take it, and the focus must be
  // taken unless the level has none to give. So must the choice of every
  // class power that has options left.
  static bool isComplete(
    Character character, {
    required int level,
    required String? attributeName,
    required String? focusId,
    Map<String, String> powerChoices = const {},
    List<String> languages = const [],
    Map<String, List<String>> talentFocuses = const {},
    required int? healthRoll,
    required int? manaRoll,
  }) {
    final isAdvanceDone = attributeName == null
        ? !advanceAttributes(
            character,
            level,
          ).any((name) => canSpendAdvance(character, level, name))
        : canSpendAdvance(character, level, attributeName);

    final isFocusDone = focusId == null
        ? focusOptions(character, level).isEmpty
        : canTakeFocus(character, level, focusId);

    if (!isAdvanceDone || !isFocusDone) return false;

    final isPowersDone =
        _applyChoices(
          character,
          level: level,
          attributeName: attributeName,
          focusId: focusId,
          powerChoices: powerChoices,
          languages: languages,
          talentFocuses: talentFocuses,
        ) !=
        null;

    return isPowersDone &&
        (!hasHealthRoll(level) || healthRoll != null) &&
        (!hasMana(character) || manaRoll != null);
  }

  // Raises the character to the next level. Health and Mana use the
  // attribute values from before the advance. The focus options are the
  // same before and after the advance: it changes no focus. Max and current Health and
  // Mana grow by the gain.
  static Character levelUp(
    Character character, {
    required String? attributeName,
    required String? focusId,
    Map<String, String> powerChoices = const {},
    List<String> languages = const [],
    Map<String, List<String>> talentFocuses = const {},
    int? healthRoll,
    int? manaRoll,
  }) {
    final currentLevel = character.level;

    if (currentLevel == null) {
      throw StateError('A character being created has no level to raise.');
    }

    final level = currentLevel + 1;

    if (level > maxLevel) {
      throw StateError('The character is already at level $maxLevel.');
    }

    if (!isComplete(
      character,
      level: level,
      attributeName: attributeName,
      focusId: focusId,
      powerChoices: powerChoices,
      languages: languages,
      talentFocuses: talentFocuses,
      healthRoll: healthRoll,
      manaRoll: manaRoll,
    )) {
      throw ArgumentError('Level $level needs every choice to be made.');
    }

    final healthGain = CharacterLevelService.healthGain(
      character,
      level,
      healthRoll,
    );
    final manaGain = hasMana(character)
        ? CharacterLevelService.manaGain(character, manaRoll!)
        : 0;

    final combat = character.combat;
    final maxMana = combat.maxMana;
    final currentMana = combat.currentMana;

    // CharacterCombat is mutable, so the copy gets a new instance.
    final updatedCombat = CharacterCombat(
      shieldActive: combat.shieldActive,
      maxHealth: combat.maxHealth + healthGain,
      currentHealth: combat.currentHealth + healthGain,
      maxMana: maxMana == null ? null : maxMana + manaGain,
      currentMana: currentMana == null ? null : currentMana + manaGain,
      bonusHealth: combat.bonusHealth,
      bonusMana: combat.bonusMana,
      damageTaken: combat.damageTaken,
      includeArmor: combat.includeArmor,
      penetratingDamage: combat.penetratingDamage,
      isMounted: combat.isMounted,
      isProne: combat.isProne,
      dyingRoundsPassed: combat.dyingRoundsPassed,
      effects: combat.effects,
      spells: combat.spells,
      isInEncounter: combat.isInEncounter,
      majorActionsUsed: combat.majorActionsUsed,
      minorActionsUsed: combat.minorActionsUsed,
      hasHalfMoveLeft: combat.hasHalfMoveLeft,
      metersLeft: combat.metersLeft,
      runMetersLeft: combat.runMetersLeft,
      metersPaid: combat.metersPaid,
      runMetersPaid: combat.runMetersPaid,
      canMoveBecomeRun: combat.canMoveBecomeRun,
      unloadedWeaponIds: combat.unloadedWeaponIds,
      customValues: combat.customValues,
    );

    final chosen = _applyChoices(
      character,
      level: level,
      attributeName: attributeName,
      focusId: focusId,
      powerChoices: powerChoices,
      languages: languages,
      talentFocuses: talentFocuses,
    )!;

    return chosen.copyWith(
      level: level,
      combat: updatedCombat,
      health: _addHealthLevel(character, level, healthRoll),
      mana: _addManaLevel(character, level, manaRoll),
    );
  }

  // Gives [now] the levels that made [raised] of [start]. What the fight has done
  // to the character meanwhile stays: Health, Mana, effects, ammunition.
  static Character withLevelsOf(
    Character now,
    Character raised, {
    required Character start,
  }) {
    final combat = now.combat;
    final healthGain = raised.combat.maxHealth - start.combat.maxHealth;
    final manaGain = (raised.combat.maxMana ?? 0) - (start.combat.maxMana ?? 0);
    int? withMana(int? mana) => mana == null ? null : mana + manaGain;

    return raised.copyWith(
      combat: combat.copyWith(
        maxHealth: combat.maxHealth + healthGain,
        currentHealth: combat.currentHealth + healthGain,
        mana: (
          max: withMana(combat.maxMana),
          current: withMana(combat.currentMana),
        ),
      ),
      inventory: now.inventory,
      equipment: now.equipment,
    );
  }

  // Keeps the Health of the level with its parts. The history grows only
  // while it matches the character level; a character made without the
  // Class step keeps it as it is.
  static CharacterHealth? _addHealthLevel(
    Character character,
    int level,
    int? roll,
  ) {
    final health = character.health;

    if (health == null || health.level != level - 1) return health;

    return health.addLevel(
      constitution: attributeValue(character, CharacterHealth.attributeName),
      roll: hasHealthRoll(level) ? roll : null,
    );
  }

  static CharacterMana? _addManaLevel(
    Character character,
    int level,
    int? roll,
  ) {
    final mana = character.mana;

    if (mana == null || roll == null || mana.level != level - 1) return mana;

    return mana.addLevel(
      magic: attributeValue(character, CharacterMana.attributeName),
      roll: roll,
    );
  }
}
