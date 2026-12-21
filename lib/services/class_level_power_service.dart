//lib/services/class_level_power_service.dart

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/talents/talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/character_spell_service.dart';
import 'package:da_roller/services/talents/talent_prerequisite_evaluator.dart';

// Class powers gained at level up: what each one lets the player choose
// and how the choice changes the character.
//
// A power with a choice (talent, focus, weapon group, stunt type, spell) takes
// one option. When no option is left, the power gives nothing and needs
// no choice. Other powers are only shown.
//
// Every method is pure: it receives a Character and returns an updated copy.
class ClassLevelPowerService {
  ClassLevelPowerService._();

  static const _evaluator = TalentPrerequisiteEvaluator();

  // Powers of the character class at the level. Empty without a known
  // class.
  static List<ClassPower> powersAt(Character character, int level) {
    final classId = character.info.characterClassId;

    for (final characterClass in characterClassData) {
      if (characterClass.id == classId) return characterClass.powersAt(level);
    }

    return const [];
  }

  // Powers gained up to the character level that only the sheet shows:
  // powers without a choice that give no talent, and stunt type powers
  // with the type chosen. Talents, focuses, weapon groups and spells
  // gained from powers show in their own blocks, and specializations give
  // nothing yet. Empty without a level.
  static List<ClassPower> sheetPowers(Character character) {
    final level = character.level ?? 0;

    return [
      for (var powerLevel = 1; powerLevel <= level; powerLevel++)
        ...powersAt(character, powerLevel).where(_isSheetPower),
    ];
  }

  static bool _isSheetPower(ClassPower power) {
    return switch (power.type) {
      ClassPowerType.combat ||
      ClassPowerType.magic ||
      ClassPowerType.resource ||
      ClassPowerType.stunt ||
      ClassPowerType.stuntType => true,
      ClassPowerType.armor => power.talentId == null,
      _ => false,
    };
  }

  static bool hasChoice(ClassPower power) {
    return switch (power.type) {
      ClassPowerType.focus ||
      ClassPowerType.weaponGroup ||
      ClassPowerType.stuntType ||
      ClassPowerType.spell => true,
      ClassPowerType.talent =>
        power.talentId == null && power.selectionCount > 0,
      _ => false,
    };
  }

  // Options the power may take for the character.
  static List<String> options(Character character, ClassPower power) {
    return switch (power.type) {
      ClassPowerType.focus => _focusOptions(character, power),
      ClassPowerType.weaponGroup => _weaponGroupOptions(character),
      ClassPowerType.stuntType => power.selectionOptions,
      ClassPowerType.spell => CharacterSpellService.learnableSpellIds(
        character,
      ),
      ClassPowerType.talent when hasChoice(power) => _talentOptions(
        character,
        power,
      ),
      _ => const [],
    };
  }

  // Talents the power would offer if the character met their requirements.
  static List<String> unavailableTalents(
    Character character,
    ClassPower power,
  ) {
    if (power.type != ClassPowerType.talent || !hasChoice(power)) {
      return const [];
    }

    return _openTalents(character, power)
        .where((talent) => !_evaluator.isAvailable(talent, character))
        .map((talent) => talent.id)
        .toList();
  }

  static bool canChoose(Character character, ClassPower power, String option) {
    return options(character, power).contains(option);
  }

  // True when the choice suits the power: an option of it, or no choice
  // when the power has nothing to choose.
  static bool isChoiceValid(
    Character character,
    ClassPower power,
    String? choice,
  ) {
    if (!hasChoice(power)) return choice == null;

    return choice == null
        ? options(character, power).isEmpty
        : canChoose(character, power, choice);
  }

  // Applies the power with the choice. A power without a choice changes
  // nothing.
  static Character apply(
    Character character,
    ClassPower power,
    String? choice,
  ) {
    if (!isChoiceValid(character, power, choice)) {
      throw ArgumentError('${power.id} cannot take $choice.');
    }

    if (choice == null) return character;

    return switch (power.type) {
      ClassPowerType.focus => _addFocus(character, power, choice),
      ClassPowerType.weaponGroup => character.addWeaponProficiency(
        WeaponGroup.values.byName(choice),
        CharacterWeaponProficiencySource(
          type: CharacterWeaponProficiencySourceType.classPower,
          id: power.id,
        ),
      ),
      ClassPowerType.talent => _addTalent(character, power, choice),
      ClassPowerType.spell => character.copyWith(
        spellIds: [...character.spellIds, choice],
      ),
      ClassPowerType.stuntType => character.copyWith(
        classSelection: character.classSelection.copyWith(
          powerSelections: {
            ...character.classSelection.powerSelections,
            power.id: [choice],
          },
        ),
      ),
      _ => character,
    };
  }

  // The rank a talent gains next: Novice for a new talent, null once it
  // is mastered.
  static TalentLevel? nextTalentLevel(Character character, String talentId) {
    TalentLevel? current;

    for (final talent in character.talents) {
      if (talent.talentId != talentId) continue;
      if (current == null || talent.level.index > current.index) {
        current = talent.level;
      }
    }

    if (current == null) return TalentLevel.novice;
    if (current == TalentLevel.master) return null;

    return TalentLevel.values[current.index + 1];
  }

  // The catalog attribute of the focus in the uppercase of
  // CharacterAttribute.name, or null for an unknown focus.
  static String? focusAttribute(String focusId) {
    for (final focus in focuses) {
      if (focus.id == focusId) return focus.attribute.toUpperCase();
    }

    return null;
  }

  static List<String> _focusOptions(Character character, ClassPower power) {
    final info = character.info;
    final ownedIds = {
      for (final attribute in character.attributes)
        for (final focus in attribute.focuses) focus.focusId,
    };

    return power.selectionOptions.where((focusId) {
      if (ownedIds.contains(focusId)) return false;

      for (final focus in focuses) {
        if (focus.id != focusId) continue;

        return focus.isAvailableFor(
          race: info.race,
          isGreyWarden: info.isGreyWarden,
          isTranquil: info.isTranquil,
        );
      }

      return false;
    }).toList();
  }

  static List<String> _weaponGroupOptions(Character character) {
    return WeaponGroup.values
        .where((group) => !character.isProficientWith(group))
        .map((group) => group.name)
        .toList();
  }

  static List<String> _talentOptions(Character character, ClassPower power) {
    return _openTalents(character, power)
        .where((talent) => _evaluator.isAvailable(talent, character))
        .map((talent) => talent.id)
        .toList();
  }

  // Talents of the class the character has not mastered yet, or the power's
  // own options when it lists any, with or without their requirements met.
  static Iterable<Talent> _openTalents(Character character, ClassPower power) {
    final classId = character.info.characterClassId;

    return talentData
        .where((talent) {
          if (power.selectionOptions.isNotEmpty) {
            return power.selectionOptions.contains(talent.id);
          }

          return talent.classIds?.contains(classId) ?? true;
        })
        .where((talent) => nextTalentLevel(character, talent.id) != null);
  }

  static Character _addFocus(
    Character character,
    ClassPower power,
    String focusId,
  ) {
    final attributeName = focusAttribute(focusId);

    return character.copyWith(
      attributes: character.attributes.map((attribute) {
        if (attribute.name != attributeName) return attribute;

        return attribute.copyWith(
          focuses: [
            ...attribute.focuses,
            CharacterFocusAssignment(
              focusId: focusId,
              source: CharacterFocusSource(
                type: CharacterFocusSourceType.characterClass,
                id: power.id,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  static Character _addTalent(
    Character character,
    ClassPower power,
    String talentId,
  ) {
    return character.copyWith(
      talents: [
        ...character.talents,
        CharacterTalent(
          talentId: talentId,
          level: nextTalentLevel(character, talentId)!,
          source: CharacterTalentSource(
            type: CharacterTalentSourceType.levelUp,
            id: power.id,
          ),
        ),
      ],
    );
  }
}
