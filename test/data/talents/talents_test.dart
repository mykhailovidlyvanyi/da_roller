//test/data/talents/talents_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/talents/talent.dart';
import 'package:da_roller/models/talents/talent_prerequisite.dart';
import 'package:da_roller/services/talents/talent_prerequisite_evaluator.dart';

import '../../helpers/weapon_proficiencies.dart';

void main() {
  const evaluator = TalentPrerequisiteEvaluator();

  const expectedClassIds = {
    'scouting': ['rogue'],
    'surgery': ['warrior', 'rogue', 'mage'],
    'command': ['warrior', 'mage'],
    'knowledge': ['warrior', 'rogue', 'mage'],
    'contacts': ['warrior', 'rogue', 'mage'],
    'rune_crafting': ['warrior', 'rogue', 'mage'],
    'two_handed_style': ['warrior'],
    'dual_weapon_style': ['warrior', 'rogue'],
    'polearm_style': ['warrior'],
    'weapon_and_shield_style': ['warrior'],
    'single_weapon_style': ['warrior', 'rogue'],
    'archery_style': ['warrior', 'rogue'],
    'thrown_weapon_style': ['warrior', 'rogue'],
    'mounted_combat_style': ['warrior'],
    'unarmed_style': ['warrior', 'rogue', 'mage'],
    'trap_making': ['warrior', 'rogue', 'mage'],
    'poison_making': ['warrior', 'rogue', 'mage'],
    'carousing': ['warrior', 'rogue', 'mage'],
    'thievery': ['rogue'],
    'riding': ['warrior', 'rogue', 'mage'],
    'intrigue': ['warrior', 'rogue', 'mage'],
    'linguistics': ['warrior', 'rogue', 'mage'],
    'creation_magic': ['mage'],
    'entropy_magic': ['mage'],
    'spirit_magic': ['mage'],
    'primal_magic': ['mage'],
    'music': ['warrior', 'rogue', 'mage'],
    'observation': ['warrior', 'rogue', 'mage'],
    'oratory': ['warrior', 'rogue', 'mage'],
    'quick_reflexes': ['warrior', 'rogue', 'mage'],
    'armor_training': ['warrior'],
    'animal_training': ['warrior', 'rogue', 'mage'],
  };

  const talentsWithoutPrerequisites = {
    'linguistics',
    'armor_training',
    'animal_training',
  };

  group('Talent catalogue', () {
    test('contains exactly 32 talents with unique IDs', () {
      final ids = talentData.map((talent) => talent.id).toList();

      expect(ids, hasLength(32));
      expect(ids.toSet(), hasLength(32));
      expect(ids.toSet(), expectedClassIds.keys.toSet());
    });

    test('defines the expected classes for every talent', () {
      for (final talent in talentData) {
        expect(
          talent.classIds,
          unorderedEquals(expectedClassIds[talent.id]!),
          reason: 'Unexpected class eligibility for ${talent.id}',
        );
      }
    });

    test('only the expected talents have no prerequisites', () {
      for (final talent in talentData) {
        expect(
          talent.prerequisites == null,
          talentsWithoutPrerequisites.contains(talent.id),
          reason: 'Unexpected prerequisite configuration for ${talent.id}',
        );
      }
    });

    for (final talent in talentData) {
      group(talent.id, () {
        test('is available when all prerequisites are met', () {
          final character = _characterFor(talent);

          expect(
            evaluator.isAvailable(talent, character),
            isTrue,
            reason: 'Expected ${talent.id} to be available',
          );
        });

        test('is unavailable when prerequisites are not met', () {
          if (talent.prerequisites == null) {
            return;
          }

          final character = _character(classId: talent.classIds!.first);

          expect(
            evaluator.isAvailable(talent, character),
            isFalse,
            reason: 'Expected ${talent.id} to be unavailable',
          );
        });

        test('is unavailable to an ineligible class', () {
          if (talent.classIds!.length == 3) {
            return;
          }

          final ineligibleClass = _otherClass(talent.classIds!);
          final character = _character(classId: ineligibleClass);

          expect(
            evaluator.isAvailable(talent, character),
            isFalse,
            reason: '${talent.id} should not be available to $ineligibleClass',
          );
        });
      });
    }
  });
}

String _otherClass(List<String> eligibleClasses) {
  const allClasses = ['warrior', 'rogue', 'mage'];

  return allClasses.firstWhere((classId) => !eligibleClasses.contains(classId));
}

Character _characterFor(Talent talent) {
  final attributes = <String, int>{};
  final focusAssignments = <String, List<CharacterFocusAssignment>>{};
  final weaponProficiencies = <WeaponGroup>{};

  var race = 'human';
  var isTranquil = false;
  var isGreyWarden = false;

  void applyCondition(TalentPrerequisite prerequisite) {
    if (prerequisite is TalentPrerequisiteGroup) {
      if (prerequisite.conditions.isEmpty) {
        return;
      }

      final conditions = prerequisite.operator == TalentPrerequisiteOperator.and
          ? prerequisite.conditions
          : [prerequisite.conditions.first];

      for (final condition in conditions) {
        applyCondition(condition);
      }

      return;
    }

    if (prerequisite is! TalentPrerequisiteCondition) {
      return;
    }

    switch (prerequisite.type) {
      case TalentConditionType.attribute:
        final value = prerequisite.value;
        if (value is int) {
          attributes[prerequisite.id] = value;
        }

      case TalentConditionType.focus:
        focusAssignments
            .putIfAbsent('CUNNING', () => [])
            .add(
              CharacterFocusAssignment(
                focusId: prerequisite.id,
                source: const CharacterFocusSource(
                  type: CharacterFocusSourceType.characterClass,
                  id: 'test',
                ),
              ),
            );

      case TalentConditionType.weaponGroup:
        for (final group in WeaponGroup.values) {
          if (group.name == prerequisite.id) {
            weaponProficiencies.add(group);
            break;
          }
        }

      case TalentConditionType.race:
        if (prerequisite.value == true) {
          race = prerequisite.id;
        }

      case TalentConditionType.characterProperty:
        if (prerequisite.id == 'isTranquil') {
          isTranquil = prerequisite.value == true;
        }

        if (prerequisite.id == 'isGreyWarden') {
          isGreyWarden = prerequisite.value == true;
        }
    }
  }

  final prerequisite = talent.prerequisites;

  if (prerequisite != null) {
    applyCondition(prerequisite);
  }

  final attributeNames = {...attributes.keys, ...focusAssignments.keys};

  final characterAttributes = attributeNames.map((name) {
    return CharacterAttribute(
      name: name,
      baseValue: attributes[name] ?? 0,
      focuses: focusAssignments[name] ?? [],
    );
  }).toList();

  return _character(
    classId: talent.classIds!.first,
    race: race,
    isTranquil: isTranquil,
    isGreyWarden: isGreyWarden,
    attributes: characterAttributes,
    weaponProficiencies: weaponProficiencies.toList(),
  );
}

Character _character({
  String classId = 'warrior',
  String race = 'human',
  bool isTranquil = false,
  bool isGreyWarden = false,
  List<CharacterAttribute> attributes = const [],
  List<WeaponGroup> weaponProficiencies = const [],
}) {
  return Character(
    info: CharacterInfo(
      characterClassId: classId,
      race: race,
      isTranquil: isTranquil,
      isGreyWarden: isGreyWarden,
    ),
    attributes: attributes,
    weaponProficiencies: proficienciesOf(weaponProficiencies),
  );
}
