//lib/services/character_level_service.dart

import 'package:da_roller/data/attribute_advance_costs.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';

// Level up rules.
//
// Every level adds Health (Constitution + 1d6 at levels 2-10, Constitution
// only at levels 11-20), Mana for classes with Mana (Magic + 1d6) and one
// attribute advance: a primary attribute of the class at even levels and a
// secondary one at odd levels. The advance adds to the progress of the
// attribute; once the progress reaches the cost of the next rating (see
// attributeAdvanceCosts) the attribute grows by 1.
//
// Every method is pure: it receives a Character and returns an updated copy.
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
  // reaches the cost, the attribute grows by 1 with a bonus of the level
  // and the progress starts again.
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

        return CharacterAttribute(
          name: attribute.name,
          baseValue: attribute.baseValue,
          bonuses: {...attribute.bonuses, advanceBonusKey(level): 1},
          customValue: attribute.customValue,
          focuses: attribute.focuses,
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

  // True when every choice of the level is made. The advance must be spent
  // unless no attribute of the level can take it.
  static bool isComplete(
    Character character, {
    required int level,
    required String? attributeName,
    required int? healthRoll,
    required int? manaRoll,
  }) {
    final isAdvanceDone = attributeName == null
        ? !advanceAttributes(
            character,
            level,
          ).any((name) => canSpendAdvance(character, level, name))
        : canSpendAdvance(character, level, attributeName);

    return isAdvanceDone &&
        (!hasHealthRoll(level) || healthRoll != null) &&
        (!hasMana(character) || manaRoll != null);
  }

  // Raises the character to the next level. Health and Mana use the
  // attribute values from before the advance. Max and current Health and
  // Mana grow by the gain.
  static Character levelUp(
    Character character, {
    required String? attributeName,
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
      shieldBonus: combat.shieldBonus,
      shieldActive: combat.shieldActive,
      armor: combat.armor,
      armorPenalty: combat.armorPenalty,
      maxHealth: combat.maxHealth + healthGain,
      currentHealth: combat.currentHealth + healthGain,
      maxMana: maxMana == null ? null : maxMana + manaGain,
      currentMana: currentMana == null ? null : currentMana + manaGain,
      damageTaken: combat.damageTaken,
      includeArmor: combat.includeArmor,
    );

    final advanced = attributeName == null
        ? character
        : spendAdvance(character, level, attributeName);

    return advanced.copyWith(
      level: level,
      combat: updatedCombat,
      health: _addHealthLevel(character, level, healthRoll),
      mana: _addManaLevel(character, level, manaRoll),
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
