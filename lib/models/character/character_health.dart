//lib/models/character/character_health.dart

import 'package:collection/collection.dart';

// Health gained at one level.
//
// Levels 1-10 add Constitution + 1d6, levels 11-20 add Constitution only.
// The 1d6 roll is a single die.
// Constitution is the value it had when the level was gained.
class CharacterHealthLevel {
  final int level;
  final int constitution;

  // The 1d6 rolled for this level. Null for levels 11-20.
  final int? roll;

  CharacterHealthLevel({
    required this.level,
    required this.constitution,
    this.roll,
  }) {
    if (level < 1 || level > CharacterHealth.maxLevel) {
      throw ArgumentError(
        'The level must be between 1 and ${CharacterHealth.maxLevel}.',
      );
    }

    final hasRoll = CharacterHealth.levelHasRoll(level);

    if (hasRoll && roll == null) {
      throw ArgumentError('Level $level needs a 1d6 roll.');
    }

    if (!hasRoll && roll != null) {
      throw ArgumentError('Level $level has no roll.');
    }

    if (roll != null && (roll! < 1 || roll! > CharacterHealth.diceSides)) {
      throw ArgumentError(
        'The roll must be between 1 and ${CharacterHealth.diceSides}.',
      );
    }
  }

  // Health this level adds.
  int get gain => constitution + (roll ?? 0);

  @override
  bool operator ==(Object other) {
    return other is CharacterHealthLevel &&
        other.level == level &&
        other.constitution == constitution &&
        other.roll == roll;
  }

  @override
  int get hashCode => Object.hash(level, constitution, roll);
}

// Every part of the character's maximum Health, kept apart: the class
// base value and what each level added.
//
// The formula is a rule of the game, the same for every class: the class
// base value + Constitution + 1d6 at level 1, Constitution + 1d6 at levels
// 2-10 and Constitution only at levels 11-20. Only the base value comes
// from the class.
class CharacterHealth {
  // The attribute every level adds.
  static const String attributeName = 'CONSTITUTION';

  // The die rolled at levels 1-10.
  static const int diceCount = 1;
  static const int diceSides = 6;

  static const int maxLevel = 20;

  // The last level that adds a 1d6 roll.
  static const int lastRolledLevel = 10;

  static const _levelsEquality = ListEquality<CharacterHealthLevel>();

  // The class base value: 30 for Warrior, 25 for Rogue, 20 for Mage.
  final int baseHealth;

  // One entry per gained level, in order, starting at level 1.
  final List<CharacterHealthLevel> levels;

  CharacterHealth({
    required this.baseHealth,
    required List<CharacterHealthLevel> levels,
  }) : levels = List.unmodifiable(levels) {
    if (levels.isEmpty) {
      throw ArgumentError('Health needs level 1.');
    }

    for (var i = 0; i < levels.length; i++) {
      if (levels[i].level != i + 1) {
        throw ArgumentError('Health levels must go in order from level 1.');
      }
    }
  }

  // Health at level 1: the class base value, Constitution and 1d6.
  factory CharacterHealth.starting({
    required int baseHealth,
    required int constitution,
    required int roll,
  }) {
    return CharacterHealth(
      baseHealth: baseHealth,
      levels: [
        CharacterHealthLevel(level: 1, constitution: constitution, roll: roll),
      ],
    );
  }

  static bool levelHasRoll(int level) => level <= lastRolledLevel;

  int get level => levels.length;

  CharacterHealthLevel get startingLevel => levels.first;

  int get maxHealth =>
      levels.fold(baseHealth, (health, level) => health + level.gain);

  // Adds the next level. Pass a roll for levels up to 10 only.
  CharacterHealth addLevel({required int constitution, int? roll}) {
    return CharacterHealth(
      baseHealth: baseHealth,
      levels: [
        ...levels,
        CharacterHealthLevel(
          level: level + 1,
          constitution: constitution,
          roll: roll,
        ),
      ],
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CharacterHealth &&
        other.baseHealth == baseHealth &&
        _levelsEquality.equals(other.levels, levels);
  }

  @override
  int get hashCode => Object.hash(baseHealth, _levelsEquality.hash(levels));
}
