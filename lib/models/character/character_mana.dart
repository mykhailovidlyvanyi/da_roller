//lib/models/character/character_mana.dart

import 'package:collection/collection.dart';

// Mana gained at one level: Magic + 1d6.
//
// Every level adds Magic and a single 1d6 roll.
// Magic is the value it had when the level was gained.
class CharacterManaLevel {
  final int level;
  final int magic;

  // The 1d6 rolled for this level.
  final int roll;

  CharacterManaLevel({
    required this.level,
    required this.magic,
    required this.roll,
  }) {
    if (level < 1 || level > CharacterMana.maxLevel) {
      throw ArgumentError(
        'The level must be between 1 and ${CharacterMana.maxLevel}.',
      );
    }

    if (roll < 1 || roll > CharacterMana.diceSides) {
      throw ArgumentError(
        'The roll must be between 1 and ${CharacterMana.diceSides}.',
      );
    }
  }

  // Mana this level adds.
  int get gain => magic + roll;

  @override
  bool operator ==(Object other) {
    return other is CharacterManaLevel &&
        other.level == level &&
        other.magic == magic &&
        other.roll == roll;
  }

  @override
  int get hashCode => Object.hash(level, magic, roll);
}

// Every part of the character's maximum Mana, kept apart: the class base
// value and what each level added.
//
// The formula is a rule of the game: the class base value + Magic + 1d6 at
// level 1 and Magic + 1d6 at every next level. Only the base value comes
// from the class, and only classes with Mana (Mage) have one.
class CharacterMana {
  // The attribute every level adds.
  static const String attributeName = 'MAGIC';

  // The die rolled at every level.
  static const int diceCount = 1;
  static const int diceSides = 6;

  static const int maxLevel = 20;

  static const _levelsEquality = ListEquality<CharacterManaLevel>();

  // The class base value: 10 for Mage.
  final int baseMana;

  // One entry per gained level, in order, starting at level 1.
  final List<CharacterManaLevel> levels;

  CharacterMana({
    required this.baseMana,
    required List<CharacterManaLevel> levels,
  }) : levels = List.unmodifiable(levels) {
    if (levels.isEmpty) {
      throw ArgumentError('Mana needs level 1.');
    }

    for (var i = 0; i < levels.length; i++) {
      if (levels[i].level != i + 1) {
        throw ArgumentError('Mana levels must go in order from level 1.');
      }
    }
  }

  // Mana at level 1: the class base value, Magic and 1d6.
  factory CharacterMana.starting({
    required int baseMana,
    required int magic,
    required int roll,
  }) {
    return CharacterMana(
      baseMana: baseMana,
      levels: [CharacterManaLevel(level: 1, magic: magic, roll: roll)],
    );
  }

  int get level => levels.length;

  CharacterManaLevel get startingLevel => levels.first;

  int get maxMana => levels.fold(baseMana, (mana, level) => mana + level.gain);

  // Adds the next level.
  CharacterMana addLevel({required int magic, required int roll}) {
    return CharacterMana(
      baseMana: baseMana,
      levels: [
        ...levels,
        CharacterManaLevel(level: level + 1, magic: magic, roll: roll),
      ],
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CharacterMana &&
        other.baseMana == baseMana &&
        _levelsEquality.equals(other.levels, levels);
  }

  @override
  int get hashCode => Object.hash(baseMana, _levelsEquality.hash(levels));
}
