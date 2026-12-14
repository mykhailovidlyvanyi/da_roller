//test/services/talents/talent_prerequisite_evaluator_test.dart

import 'package:flutter_test/flutter_test.dart';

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

  group('TalentPrerequisiteEvaluator', () {
    group('isAvailable', () {
      test('requires an eligible class', () {
        final talent = _talent(classIds: ['rogue']);

        final rogue = _character(classId: 'rogue');
        final warrior = _character(classId: 'warrior');

        expect(evaluator.isAvailable(talent, rogue), isTrue);
        expect(evaluator.isAvailable(talent, warrior), isFalse);
      });

      test('requires both eligible class and prerequisites', () {
        final talent = _talent(
          classIds: ['rogue'],
          prerequisites: _attribute('DEXTERITY', 2),
        );

        final eligible = _character(
          classId: 'rogue',
          attributes: [_attributeValue('DEXTERITY', 2)],
        );

        final wrongClass = _character(
          classId: 'warrior',
          attributes: [_attributeValue('DEXTERITY', 3)],
        );

        final insufficientAttribute = _character(
          classId: 'rogue',
          attributes: [_attributeValue('DEXTERITY', 1)],
        );

        expect(evaluator.isAvailable(talent, eligible), isTrue);
        expect(evaluator.isAvailable(talent, wrongClass), isFalse);
        expect(evaluator.isAvailable(talent, insufficientAttribute), isFalse);
      });

      test('allows all classes when classIds is null', () {
        final talent = _talent();

        expect(
          evaluator.isAvailable(talent, _character(classId: 'rogue')),
          isTrue,
        );
        expect(
          evaluator.isAvailable(talent, _character(classId: 'warrior')),
          isTrue,
        );
      });

      test('checks class-specific prerequisites', () {
        final talent = _talent(
          classIds: ['warrior', 'rogue'],
          classPrerequisites: {
            'warrior': _attribute('STRENGTH', 3),
            'rogue': _attribute('DEXTERITY', 3),
          },
        );

        final warrior = _character(
          classId: 'warrior',
          attributes: [_attributeValue('STRENGTH', 3)],
        );

        final rogue = _character(
          classId: 'rogue',
          attributes: [_attributeValue('DEXTERITY', 3)],
        );

        final insufficientWarrior = _character(
          classId: 'warrior',
          attributes: [_attributeValue('STRENGTH', 2)],
        );

        expect(evaluator.isAvailable(talent, warrior), isTrue);
        expect(evaluator.isAvailable(talent, rogue), isTrue);
        expect(evaluator.isAvailable(talent, insufficientWarrior), isFalse);
      });

      test('requires shared and class-specific prerequisites', () {
        final talent = _talent(
          classIds: ['rogue'],
          prerequisites: _attribute('DEXTERITY', 2),
          classPrerequisites: {'rogue': _attribute('CUNNING', 3)},
        );

        final eligible = _character(
          classId: 'rogue',
          attributes: [
            _attributeValue('DEXTERITY', 2),
            _attributeValue('CUNNING', 3),
          ],
        );

        final missingClassRequirement = _character(
          classId: 'rogue',
          attributes: [
            _attributeValue('DEXTERITY', 2),
            _attributeValue('CUNNING', 2),
          ],
        );

        expect(evaluator.isAvailable(talent, eligible), isTrue);
        expect(evaluator.isAvailable(talent, missingClassRequirement), isFalse);
      });
    });

    group('attribute prerequisites', () {
      test('checks minimum attribute value including bonuses', () {
        final prerequisite = _attribute('DEXTERITY', 3);

        final character = _character(
          attributes: [
            const CharacterAttribute(
              name: 'DEXTERITY',
              baseValue: 2,
              bonuses: {'background': 1},
            ),
          ],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, character), isTrue);
      });

      test('fails when attribute is missing or insufficient', () {
        final prerequisite = _attribute('DEXTERITY', 2);

        final character = _character(
          attributes: [_attributeValue('STRENGTH', 3)],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, character), isFalse);
      });
    });

    group('focus prerequisites', () {
      test('requires an assigned focus', () {
        final prerequisite = _focus('cunning_healing');

        final character = _character(
          attributes: [_attributeValue('CUNNING', 3)],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, character), isFalse);
      });

      test('accepts an assigned available focus', () {
        final prerequisite = _focus('cunning_healing');

        final character = _character(
          attributes: [_attributeWithFocus('CUNNING', 'cunning_healing')],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, character), isTrue);
      });

      test('checks focus race and Tranquil restrictions', () {
        final prerequisite = _focus('cunning_enchantment');

        final dwarf = _character(
          race: 'dwarf',
          attributes: [_attributeWithFocus('CUNNING', 'cunning_enchantment')],
        );

        final tranquilHuman = _character(
          race: 'human',
          isTranquil: true,
          attributes: [_attributeWithFocus('CUNNING', 'cunning_enchantment')],
        );

        final ordinaryHuman = _character(
          race: 'human',
          attributes: [_attributeWithFocus('CUNNING', 'cunning_enchantment')],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, dwarf), isTrue);
        expect(
          evaluator.meetsPrerequisite(prerequisite, tranquilHuman),
          isTrue,
        );
        expect(
          evaluator.meetsPrerequisite(prerequisite, ordinaryHuman),
          isFalse,
        );
      });
    });

    group('weapon group prerequisites', () {
      test('requires weapon proficiency', () {
        final prerequisite = _weaponGroup(WeaponGroup.bows);

        final proficient = _character(weaponProficiencies: [WeaponGroup.bows]);

        final notProficient = _character();

        expect(evaluator.meetsPrerequisite(prerequisite, proficient), isTrue);
        expect(
          evaluator.meetsPrerequisite(prerequisite, notProficient),
          isFalse,
        );
      });
    });

    group('race and character property prerequisites', () {
      test('checks race', () {
        final prerequisite = _race('dwarf');

        expect(
          evaluator.meetsPrerequisite(prerequisite, _character(race: 'dwarf')),
          isTrue,
        );

        expect(
          evaluator.meetsPrerequisite(prerequisite, _character(race: 'human')),
          isFalse,
        );
      });

      test('checks Tranquil property', () {
        final prerequisite = _tranquil();

        expect(
          evaluator.meetsPrerequisite(
            prerequisite,
            _character(isTranquil: true),
          ),
          isTrue,
        );

        expect(
          evaluator.meetsPrerequisite(
            prerequisite,
            _character(isTranquil: false),
          ),
          isFalse,
        );
      });
    });

    group('AND / OR groups', () {
      test('AND requires every condition', () {
        final prerequisite = _and([
          _attribute('DEXTERITY', 2),
          _attribute('CUNNING', 3),
        ]);

        final eligible = _character(
          attributes: [
            _attributeValue('DEXTERITY', 2),
            _attributeValue('CUNNING', 3),
          ],
        );

        final ineligible = _character(
          attributes: [
            _attributeValue('DEXTERITY', 2),
            _attributeValue('CUNNING', 2),
          ],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, eligible), isTrue);
        expect(evaluator.meetsPrerequisite(prerequisite, ineligible), isFalse);
      });

      test('OR requires at least one condition', () {
        final prerequisite = _or([_race('dwarf'), _tranquil()]);

        expect(
          evaluator.meetsPrerequisite(prerequisite, _character(race: 'dwarf')),
          isTrue,
        );

        expect(
          evaluator.meetsPrerequisite(
            prerequisite,
            _character(isTranquil: true),
          ),
          isTrue,
        );

        expect(
          evaluator.meetsPrerequisite(prerequisite, _character(race: 'human')),
          isFalse,
        );
      });

      test('supports nested AND and OR groups', () {
        final prerequisite = _and([
          _attribute('CUNNING', 3),
          _or([_race('dwarf'), _tranquil()]),
        ]);

        final eligible = _character(
          race: 'human',
          isTranquil: true,
          attributes: [_attributeValue('CUNNING', 3)],
        );

        final insufficientAttribute = _character(
          race: 'dwarf',
          attributes: [_attributeValue('CUNNING', 2)],
        );

        expect(evaluator.meetsPrerequisite(prerequisite, eligible), isTrue);
        expect(
          evaluator.meetsPrerequisite(prerequisite, insufficientAttribute),
          isFalse,
        );
      });
    });
  });
}

Talent _talent({
  List<String>? classIds,
  TalentPrerequisite? prerequisites,
  Map<String, TalentPrerequisite> classPrerequisites = const {},
}) {
  return Talent(
    id: 'test_talent',
    nameId: 'talent.test_talent.name',
    classIds: classIds,
    prerequisites: prerequisites,
    classPrerequisites: classPrerequisites,
  );
}

Character _character({
  String classId = 'warrior',
  String race = 'human',
  bool isGreyWarden = false,
  bool isTranquil = false,
  List<CharacterAttribute> attributes = const [],
  List<WeaponGroup> weaponProficiencies = const [],
}) {
  return Character(
    info: CharacterInfo(
      characterClassId: classId,
      race: race,
      isGreyWarden: isGreyWarden,
      isTranquil: isTranquil,
    ),
    attributes: attributes,
    weaponProficiencies: proficienciesOf(weaponProficiencies),
  );
}

CharacterAttribute _attributeValue(String name, int value) {
  return CharacterAttribute(name: name, baseValue: value);
}

CharacterAttribute _attributeWithFocus(String name, String focusId) {
  return CharacterAttribute(
    name: name,
    baseValue: 3,
    focuses: [
      CharacterFocusAssignment(
        focusId: focusId,
        source: const CharacterFocusSource(
          type: CharacterFocusSourceType.characterClass,
          id: 'test',
        ),
      ),
    ],
  );
}

TalentPrerequisite _attribute(String id, int value) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.attribute,
    id: id,
    comparison: TalentComparison.greaterThanOrEqual,
    value: value,
  );
}

TalentPrerequisite _focus(String id) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.focus,
    id: id,
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _weaponGroup(WeaponGroup group) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.weaponGroup,
    id: group.name,
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _race(String id) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.race,
    id: id,
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _tranquil() {
  return const TalentPrerequisiteCondition(
    type: TalentConditionType.characterProperty,
    id: 'isTranquil',
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _and(List<TalentPrerequisite> conditions) {
  return TalentPrerequisiteGroup(
    operator: TalentPrerequisiteOperator.and,
    conditions: conditions,
  );
}

TalentPrerequisite _or(List<TalentPrerequisite> conditions) {
  return TalentPrerequisiteGroup(
    operator: TalentPrerequisiteOperator.or,
    conditions: conditions,
  );
}
