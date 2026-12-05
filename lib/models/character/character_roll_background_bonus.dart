//lib/models/character/character_roll_background_bonus.dart

import 'package:da_roller/data/weapon_groups.dart';

enum CharacterRollBackgroundBonusType {
  attribute,
  focus,
  language,
  weaponProficiency,
}

class CharacterRollBackgroundBonus {
  final CharacterRollBackgroundBonusType type;

  final String? attribute;
  final int? attributeBonus;

  final String? focusId;
  final String? language;
  final WeaponGroup? weaponGroup;

  // Focus granted instead of the weapon group when the character's class
  // already grants that group.
  final String? fallbackFocusId;

  final List<int> diceResults;

  CharacterRollBackgroundBonus._({
    required this.type,
    this.attribute,
    this.attributeBonus,
    this.focusId,
    this.language,
    this.weaponGroup,
    this.fallbackFocusId,
    required List<int> diceResults,
  }) : diceResults = List.unmodifiable(diceResults) {
    if (diceResults.length != 2 ||
        diceResults.any((result) => result < 1 || result > 6)) {
      throw ArgumentError(
        'Background bonus requires exactly two dice results between 1 and 6.',
      );
    }
  }

  factory CharacterRollBackgroundBonus.attribute({
    required String attribute,
    required int bonus,
    required List<int> diceResults,
  }) {
    return CharacterRollBackgroundBonus._(
      type: CharacterRollBackgroundBonusType.attribute,
      attribute: attribute,
      attributeBonus: bonus,
      diceResults: diceResults,
    );
  }

  factory CharacterRollBackgroundBonus.focus({
    required String focusId,
    required List<int> diceResults,
  }) {
    return CharacterRollBackgroundBonus._(
      type: CharacterRollBackgroundBonusType.focus,
      focusId: focusId,
      diceResults: diceResults,
    );
  }

  factory CharacterRollBackgroundBonus.language({
    required String language,
    required List<int> diceResults,
  }) {
    return CharacterRollBackgroundBonus._(
      type: CharacterRollBackgroundBonusType.language,
      language: language,
      diceResults: diceResults,
    );
  }

  factory CharacterRollBackgroundBonus.weaponProficiency({
    required WeaponGroup weaponGroup,
    String? fallbackFocusId,
    required List<int> diceResults,
  }) {
    return CharacterRollBackgroundBonus._(
      type: CharacterRollBackgroundBonusType.weaponProficiency,
      weaponGroup: weaponGroup,
      fallbackFocusId: fallbackFocusId,
      diceResults: diceResults,
    );
  }

  int get diceSum => diceResults.fold(0, (sum, result) => sum + result);

  bool hasSameBonusAs(CharacterRollBackgroundBonus other) {
    if (type != other.type) return false;

    switch (type) {
      case CharacterRollBackgroundBonusType.attribute:
        return attribute?.toLowerCase() == other.attribute?.toLowerCase() &&
            attributeBonus == other.attributeBonus;

      case CharacterRollBackgroundBonusType.focus:
        return focusId == other.focusId;

      case CharacterRollBackgroundBonusType.language:
        return language?.trim().toLowerCase() ==
            other.language?.trim().toLowerCase();

      case CharacterRollBackgroundBonusType.weaponProficiency:
        return weaponGroup == other.weaponGroup;
    }
  }
}
