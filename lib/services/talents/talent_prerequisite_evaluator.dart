//lib/services/talents/talent_prerequisite_evaluator.dart

import 'package:da_roller/data/focuses.dart' as focus_data;
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus.dart';
import 'package:da_roller/models/talents/talent.dart';
import 'package:da_roller/models/talents/talent_prerequisite.dart';

class TalentPrerequisiteEvaluator {
  const TalentPrerequisiteEvaluator();

  bool isAvailable(Talent talent, Character character) {
    final classId = character.info.characterClassId;

    // Check whether the character's class is eligible.
    if (talent.classIds != null && !talent.classIds!.contains(classId)) {
      return false;
    }

    // Check prerequisites shared by all eligible classes.
    if (talent.prerequisites != null &&
        !meetsPrerequisite(talent.prerequisites!, character)) {
      return false;
    }

    // Check additional prerequisites for the character's class.
    final classPrerequisite = talent.classPrerequisites[classId];

    if (classPrerequisite != null &&
        !meetsPrerequisite(classPrerequisite, character)) {
      return false;
    }

    return true;
  }

  bool meetsPrerequisite(TalentPrerequisite prerequisite, Character character) {
    if (prerequisite is TalentPrerequisiteGroup) {
      switch (prerequisite.operator) {
        case TalentPrerequisiteOperator.and:
          return prerequisite.conditions.every(
            (condition) => meetsPrerequisite(condition, character),
          );

        case TalentPrerequisiteOperator.or:
          return prerequisite.conditions.any(
            (condition) => meetsPrerequisite(condition, character),
          );
      }
    }

    if (prerequisite is TalentPrerequisiteCondition) {
      return _meetsCondition(prerequisite, character);
    }

    return false;
  }

  bool _meetsCondition(
    TalentPrerequisiteCondition condition,
    Character character,
  ) {
    switch (condition.type) {
      case TalentConditionType.attribute:
        return _meetsAttributeCondition(condition, character);

      case TalentConditionType.focus:
        return _meetsFocusCondition(condition, character);

      case TalentConditionType.weaponGroup:
        return _meetsWeaponGroupCondition(condition, character);

      case TalentConditionType.race:
        return _meetsRaceCondition(condition, character);

      case TalentConditionType.characterProperty:
        return _meetsCharacterPropertyCondition(condition, character);
    }
  }

  bool _meetsAttributeCondition(
    TalentPrerequisiteCondition condition,
    Character character,
  ) {
    CharacterAttribute? attribute;

    for (final candidate in character.attributes) {
      if (candidate.name == condition.id) {
        attribute = candidate;
        break;
      }
    }

    if (attribute == null || condition.value is! int) {
      return false;
    }

    final requiredValue = condition.value as int;

    switch (condition.comparison) {
      case TalentComparison.equals:
        return attribute.value == requiredValue;

      case TalentComparison.greaterThanOrEqual:
        return attribute.value >= requiredValue;
    }
  }

  bool _meetsFocusCondition(
    TalentPrerequisiteCondition condition,
    Character character,
  ) {
    if (condition.comparison != TalentComparison.equals ||
        condition.value != true) {
      return false;
    }

    CharacterFocus? focus;

    for (final candidate in focus_data.focuses) {
      if (candidate.id == condition.id) {
        focus = candidate;
        break;
      }
    }

    if (focus == null) {
      return false;
    }

    final isAssigned = character.attributes.any(
      (attribute) => attribute.focuses.any(
        (assignment) => assignment.focusId == condition.id,
      ),
    );

    if (!isAssigned) {
      return false;
    }

    return focus.isAvailableFor(
      race: character.info.race,
      isGreyWarden: character.info.isGreyWarden,
      isTranquil: character.info.isTranquil,
    );
  }

  bool _meetsWeaponGroupCondition(
    TalentPrerequisiteCondition condition,
    Character character,
  ) {
    if (condition.comparison != TalentComparison.equals ||
        condition.value != true) {
      return false;
    }

    WeaponGroup? group;

    for (final candidate in WeaponGroup.values) {
      if (candidate.name == condition.id) {
        group = candidate;
        break;
      }
    }

    if (group == null) {
      return false;
    }

    return character.isProficientWith(group);
  }

  bool _meetsRaceCondition(
    TalentPrerequisiteCondition condition,
    Character character,
  ) {
    return condition.comparison == TalentComparison.equals &&
        condition.value == true &&
        character.info.race == condition.id;
  }

  bool _meetsCharacterPropertyCondition(
    TalentPrerequisiteCondition condition,
    Character character,
  ) {
    if (condition.comparison != TalentComparison.equals) {
      return false;
    }

    final bool? actualValue;

    switch (condition.id) {
      case 'isTranquil':
        actualValue = character.info.isTranquil;

      case 'isGreyWarden':
        actualValue = character.info.isGreyWarden;

      default:
        actualValue = null;
    }

    return actualValue != null && actualValue == condition.value;
  }
}
