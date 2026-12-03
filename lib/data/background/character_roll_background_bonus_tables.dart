//lib/data/background/character_roll_background_bonus_tables.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';

class CharacterRollBackgroundBonusTableEntry {
  final String raceId;
  final String backgroundId;
  final int minRoll;
  final int maxRoll;

  final CharacterRollBackgroundBonusType type;

  final String? attribute;
  final int? attributeBonus;
  final String? focusId;
  final String? language;
  final WeaponGroup? weaponGroup;

  const CharacterRollBackgroundBonusTableEntry({
    required this.raceId,
    required this.backgroundId,
    required this.minRoll,
    required this.maxRoll,
    required this.type,
    this.attribute,
    this.attributeBonus,
    this.focusId,
    this.language,
    this.weaponGroup,
  }) : assert(minRoll >= 2 && maxRoll <= 12 && minRoll <= maxRoll);

  CharacterRollBackgroundBonus createBonus(List<int> diceResults) {
    switch (type) {
      case CharacterRollBackgroundBonusType.attribute:
        return CharacterRollBackgroundBonus.attribute(
          attribute: attribute!,
          bonus: attributeBonus!,
          diceResults: diceResults,
        );

      case CharacterRollBackgroundBonusType.focus:
        return CharacterRollBackgroundBonus.focus(
          focusId: focusId!,
          diceResults: diceResults,
        );

      case CharacterRollBackgroundBonusType.language:
        return CharacterRollBackgroundBonus.language(
          language: language!,
          diceResults: diceResults,
        );

      case CharacterRollBackgroundBonusType.weaponProficiency:
        return CharacterRollBackgroundBonus.weaponProficiency(
          weaponGroup: weaponGroup!,
          diceResults: diceResults,
        );
    }
  }

  bool matches(int diceSum) {
    return diceSum >= minRoll && diceSum <= maxRoll;
  }
}

const List<CharacterRollBackgroundBonusTableEntry>
characterRollBackgroundBonusTables = [
  // Dwarf - Surface Dwarf
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 2,
    maxRoll: 2,
    type: CharacterRollBackgroundBonusType.attribute,
    attribute: 'STRENGTH',
    attributeBonus: 1,
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 3,
    maxRoll: 4,
    type: CharacterRollBackgroundBonusType.focus,
    focusId: 'strength_axes',
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 5,
    maxRoll: 5,
    type: CharacterRollBackgroundBonusType.focus,
    focusId: 'strength_driving',
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 6,
    maxRoll: 6,
    type: CharacterRollBackgroundBonusType.focus,
    focusId: 'communication_persuasion',
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 7,
    maxRoll: 8,
    type: CharacterRollBackgroundBonusType.attribute,
    attribute: 'COMMUNICATION',
    attributeBonus: 1,
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 9,
    maxRoll: 9,
    type: CharacterRollBackgroundBonusType.focus,
    focusId: 'cunning_engineering',
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 10,
    maxRoll: 11,
    type: CharacterRollBackgroundBonusType.focus,
    focusId: 'willpower_courage',
  ),
  CharacterRollBackgroundBonusTableEntry(
    raceId: 'dwarf',
    backgroundId: 'surface_dwarf',
    minRoll: 12,
    maxRoll: 12,
    type: CharacterRollBackgroundBonusType.attribute,
    attribute: 'WILLPOWER',
    attributeBonus: 1,
  ),
];

CharacterRollBackgroundBonusTableEntry? findCharacterRollBackgroundBonusEntry({
  required String raceId,
  required String backgroundId,
  required int diceSum,
}) {
  for (final entry in characterRollBackgroundBonusTables) {
    if (entry.raceId == raceId &&
        entry.backgroundId == backgroundId &&
        entry.matches(diceSum)) {
      return entry;
    }
  }

  return null;
}
