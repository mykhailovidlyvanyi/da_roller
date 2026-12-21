//test/services/class_level_power_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/class_level_power_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

import '../helpers/weapon_proficiencies.dart';

void main() {
  Character warrior({
    String classId = 'warrior',
    int strength = 1,
    int dexterity = 1,
    List<CharacterTalent> talents = const [],
    List<WeaponGroup> weaponProficiencies = const [],
    List<CharacterFocusAssignment> cunningFocuses = const [],
  }) {
    return Character(
      info: CharacterInfo(characterClassId: classId),
      level: 1,
      attributes:
          [
            'COMMUNICATION',
            'CONSTITUTION',
            'CUNNING',
            'DEXTERITY',
            'MAGIC',
            'PERCEPTION',
            'STRENGTH',
            'WILLPOWER',
          ].map((name) {
            return CharacterAttribute(
              name: name,
              baseValue: switch (name) {
                'STRENGTH' => strength,
                'DEXTERITY' => dexterity,
                _ => 1,
              },
              focuses: name == 'CUNNING' ? cunningFocuses : const [],
            );
          }).toList(),
      talents: talents,
      weaponProficiencies: proficienciesOf(weaponProficiencies),
    );
  }

  Character rogue({int dexterity = 1}) {
    return warrior(classId: 'rogue', dexterity: dexterity);
  }

  ClassPower power(String id, {String classId = 'warrior'}) {
    return characterClassData
        .firstWhere((characterClass) => characterClass.id == classId)
        .powers
        .firstWhere((power) => power.id == id);
  }

  CharacterTalent talent(String id, TalentLevel level) {
    return CharacterTalent(
      talentId: id,
      level: level,
      source: const CharacterTalentSource(
        type: CharacterTalentSourceType.classPower,
        id: 'warrior_initial_talents',
      ),
    );
  }

  List<ClassPowerType> typesAt(int level, {Character? character}) {
    return ClassLevelPowerService.powersAt(
      character ?? warrior(),
      level,
    ).map((power) => power.type).toList();
  }

  group('warrior powers', () {
    test('follow the level table', () {
      expect(typesAt(2), [ClassPowerType.focus]);
      expect(typesAt(3), [ClassPowerType.talent]);
      expect(typesAt(4), [ClassPowerType.stunt, ClassPowerType.weaponGroup]);
      expect(typesAt(6), [ClassPowerType.specialization]);
      expect(typesAt(7), [ClassPowerType.stunt, ClassPowerType.talent]);
      expect(typesAt(8), [
        ClassPowerType.weaponGroup,
        ClassPowerType.specialization,
      ]);
      expect(typesAt(12), [ClassPowerType.combat]);
      expect(typesAt(20), [ClassPowerType.stuntType]);
    });

    test('give a new talent at every odd level from 3 to 19', () {
      final talentLevels = [
        for (var level = 2; level <= 20; level++)
          if (typesAt(level).contains(ClassPowerType.talent)) level,
      ];

      expect(talentLevels, [3, 5, 7, 9, 11, 13, 15, 17, 19]);
    });

    test('raise the specialization rank every 2 levels', () {
      final ranks = {
        for (var level = 2; level <= 20; level++)
          for (final power in ClassLevelPowerService.powersAt(warrior(), level))
            if (power.type == ClassPowerType.specialization) level: power.rank,
      };

      expect(ranks, {
        6: TalentLevel.novice,
        8: TalentLevel.expert,
        10: TalentLevel.master,
        14: TalentLevel.novice,
        16: TalentLevel.expert,
        18: TalentLevel.master,
      });
    });

    test('creation gets the level 1 talents only', () {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: const [],
        characterClassId: 'warrior',
        classSelection: CharacterClassSelection(
          powerSelections: {
            'warrior_initial_talents': ['archery_style', 'two_handed_style'],
            'warrior_level_3_talent': ['animal_training'],
          },
        ),
      );

      expect(talents.map((talent) => talent.talentId).toSet(), {
        'archery_style',
        'two_handed_style',
        'armor_training',
      });
    });
  });

  group('rogue powers', () {
    List<ClassPowerType> rogueTypesAt(int level) {
      return typesAt(level, character: rogue());
    }

    test('follow the level table', () {
      expect(rogueTypesAt(2), [ClassPowerType.stunt]);
      expect(rogueTypesAt(4), [ClassPowerType.combat]);
      expect(rogueTypesAt(6), [
        ClassPowerType.stunt,
        ClassPowerType.specialization,
      ]);
      expect(rogueTypesAt(7), [ClassPowerType.combat, ClassPowerType.talent]);
      expect(rogueTypesAt(12), [ClassPowerType.combat]);
      expect(rogueTypesAt(13), [ClassPowerType.talent, ClassPowerType.stunt]);
      expect(rogueTypesAt(15), [ClassPowerType.talent, ClassPowerType.stunt]);
      expect(rogueTypesAt(20), [ClassPowerType.stuntType]);
    });

    test('give a new talent at every odd level from 3 to 19', () {
      final talentLevels = [
        for (var level = 2; level <= 20; level++)
          if (rogueTypesAt(level).contains(ClassPowerType.talent)) level,
      ];

      expect(talentLevels, [3, 5, 7, 9, 11, 13, 15, 17, 19]);
    });

    test('raise the specialization rank every 2 levels', () {
      final ranks = {
        for (var level = 2; level <= 20; level++)
          for (final power in ClassLevelPowerService.powersAt(rogue(), level))
            if (power.type == ClassPowerType.specialization) level: power.rank,
      };

      expect(ranks, {
        6: TalentLevel.novice,
        8: TalentLevel.expert,
        10: TalentLevel.master,
        14: TalentLevel.novice,
        16: TalentLevel.expert,
        18: TalentLevel.master,
      });
    });

    test('a new talent offers the talents of the rogue', () {
      final options = ClassLevelPowerService.options(
        rogue(dexterity: 3),
        power('rogue_level_3_talent', classId: 'rogue'),
      );

      expect(options, containsAll(['scouting', 'thievery', 'contacts']));
      // Warrior talent.
      expect(options, isNot(contains('armor_training')));
      // Mage talent.
      expect(options, isNot(contains('creation_magic')));
    });

    test('Epic Rogue keeps the stunt type in the class selection', () {
      final result = ClassLevelPowerService.apply(
        rogue(),
        power('rogue_epic_rogue', classId: 'rogue'),
        'roleplaying',
      );

      expect(result.classSelection.selectionsFor('rogue_epic_rogue'), [
        'roleplaying',
      ]);
    });
  });

  group('mage powers', () {
    final mage = warrior(classId: 'mage');

    List<ClassPowerType> mageTypesAt(int level) {
      return typesAt(level, character: mage);
    }

    test('follow the level table', () {
      expect(mageTypesAt(2), [ClassPowerType.spell]);
      expect(mageTypesAt(3), [ClassPowerType.talent]);
      expect(mageTypesAt(4), [ClassPowerType.stunt, ClassPowerType.spell]);
      expect(mageTypesAt(6), [ClassPowerType.specialization]);
      expect(mageTypesAt(7), [ClassPowerType.combat, ClassPowerType.talent]);
      expect(mageTypesAt(9), [ClassPowerType.combat, ClassPowerType.talent]);
      expect(mageTypesAt(11), [ClassPowerType.spell, ClassPowerType.talent]);
      expect(mageTypesAt(12), [ClassPowerType.stunt]);
      expect(mageTypesAt(20), [ClassPowerType.stuntType]);
    });

    test('a new spell offers the spells the mage can learn', () {
      final power = ClassLevelPowerService.powersAt(mage, 2).single;
      final knowsHeal = mage.copyWith(spellIds: ['heal']);

      expect(ClassLevelPowerService.hasChoice(power), isTrue);
      expect(
        ClassLevelPowerService.options(knowsHeal, power),
        allOf(
          contains('rejuvenate'),
          contains('shock'),
          isNot(contains('heal')),
        ),
      );
    });

    test('a new spell adds the spell to the grimoire', () {
      final power = ClassLevelPowerService.powersAt(mage, 2).single;
      final result = ClassLevelPowerService.apply(
        mage.copyWith(spellIds: ['heal']),
        power,
        'rejuvenate',
      );

      expect(result.spellIds, ['heal', 'rejuvenate']);
    });

    test('give a new spell at the levels of the table', () {
      final spellLevels = [
        for (var level = 2; level <= 20; level++)
          if (mageTypesAt(level).contains(ClassPowerType.spell)) level,
      ];

      expect(spellLevels, [2, 4, 8, 10, 11, 13, 15, 17, 19]);
    });

    test('give a new talent at every odd level from 3 to 19', () {
      final talentLevels = [
        for (var level = 2; level <= 20; level++)
          if (mageTypesAt(level).contains(ClassPowerType.talent)) level,
      ];

      expect(talentLevels, [3, 5, 7, 9, 11, 13, 15, 17, 19]);
    });

    test('raise the specialization rank every 2 levels', () {
      final ranks = {
        for (var level = 2; level <= 20; level++)
          for (final power in ClassLevelPowerService.powersAt(mage, level))
            if (power.type == ClassPowerType.specialization) level: power.rank,
      };

      expect(ranks, {
        6: TalentLevel.novice,
        8: TalentLevel.expert,
        10: TalentLevel.master,
        14: TalentLevel.novice,
        16: TalentLevel.expert,
        18: TalentLevel.master,
      });
    });

    test('a new talent offers the talents of the mage', () {
      final options = ClassLevelPowerService.options(
        warrior(classId: 'mage'),
        power('mage_level_3_talent', classId: 'mage'),
      );

      expect(options, contains('linguistics'));
      // Warrior talent.
      expect(options, isNot(contains('armor_training')));
    });

    test('Epic Mage may choose spell stunts', () {
      final epicMage = power('mage_epic_mage', classId: 'mage');

      expect(ClassLevelPowerService.options(mage, epicMage), [
        'combat',
        'exploration',
        'roleplaying',
        'spell',
      ]);

      final result = ClassLevelPowerService.apply(mage, epicMage, 'spell');

      expect(result.classSelection.selectionsFor('mage_epic_mage'), ['spell']);
    });
  });

  group('talent', () {
    test('offers talents of the class the character qualifies for', () {
      final options = ClassLevelPowerService.options(
        warrior(strength: 2),
        power('warrior_level_3_talent'),
      );

      expect(options, contains('armor_training'));
      expect(options, contains('weapon_and_shield_style'));
      // Mage talent.
      expect(options, isNot(contains('creation_magic')));
      // Needs Strength 3.
      expect(options, isNot(contains('two_handed_style')));
    });

    test('lists the talents of the class with unmet requirements apart', () {
      final character = warrior(strength: 2);
      final talentPower = power('warrior_level_3_talent');
      final unavailable = ClassLevelPowerService.unavailableTalents(
        character,
        talentPower,
      );

      // Needs Strength 3.
      expect(unavailable, contains('two_handed_style'));
      expect(unavailable, isNot(contains('armor_training')));
      // Mage talent.
      expect(unavailable, isNot(contains('creation_magic')));
    });

    test('raises a talent the character has to the next rank', () {
      final character = warrior(
        talents: [talent('armor_training', TalentLevel.novice)],
      );

      final result = ClassLevelPowerService.apply(
        character,
        power('warrior_level_3_talent'),
        'armor_training',
      );

      expect(result.talents.last.talentId, 'armor_training');
      expect(result.talents.last.level, TalentLevel.expert);
      expect(
        result.talents.last.source.type,
        CharacterTalentSourceType.levelUp,
      );
      expect(result.talents.last.source.id, 'warrior_level_3_talent');
    });

    test('leaves out a mastered talent', () {
      final character = warrior(
        talents: [
          talent('armor_training', TalentLevel.novice),
          talent('armor_training', TalentLevel.expert),
          talent('armor_training', TalentLevel.master),
        ],
      );

      expect(
        ClassLevelPowerService.canChoose(
          character,
          power('warrior_level_3_talent'),
          'armor_training',
        ),
        isFalse,
      );
    });
  });

  group('focus', () {
    test('adds the focus with the power as its class source', () {
      final result = ClassLevelPowerService.apply(
        warrior(),
        power('warrior_level_2_focus'),
        'dexterity_riding',
      );

      final dexterity = result.attributes.firstWhere(
        (attribute) => attribute.name == 'DEXTERITY',
      );

      expect(dexterity.focuses.single.focusId, 'dexterity_riding');
      expect(dexterity.focuses.single.source.id, 'warrior_level_2_focus');
    });

    test('leaves out a focus the character has', () {
      final character = warrior(
        cunningFocuses: [
          CharacterFocusAssignment.manual('cunning_military_lore'),
        ],
      );

      expect(
        ClassLevelPowerService.options(
          character,
          power('warrior_level_2_focus'),
        ),
        ['dexterity_riding', 'strength_climbing'],
      );
    });
  });

  group('weapon group', () {
    test('offers the groups the character does not know', () {
      final options = ClassLevelPowerService.options(
        warrior(weaponProficiencies: [WeaponGroup.brawling, WeaponGroup.axes]),
        power('warrior_level_4_weapon_group'),
      );

      expect(options, isNot(contains('brawling')));
      expect(options, isNot(contains('axes')));
      expect(options, contains('heavyBlades'));
    });

    test('adds the chosen group', () {
      final result = ClassLevelPowerService.apply(
        warrior(),
        power('warrior_level_4_weapon_group'),
        'spears',
      );

      expect(result.isProficientWith(WeaponGroup.spears), isTrue);
    });

    test('needs no choice once every group is known', () {
      final character = warrior(weaponProficiencies: WeaponGroup.values);
      final groupPower = power('warrior_level_4_weapon_group');

      expect(
        ClassLevelPowerService.isChoiceValid(character, groupPower, null),
        isTrue,
      );
    });
  });

  test('Epic Warrior keeps the stunt type in the class selection', () {
    final result = ClassLevelPowerService.apply(
      warrior(),
      power('warrior_epic_warrior'),
      'exploration',
    );

    expect(result.classSelection.selectionsFor('warrior_epic_warrior'), [
      'exploration',
    ]);
  });

  test('a power without a choice takes none', () {
    final specialization = power('warrior_level_6_specialization');

    expect(
      ClassLevelPowerService.isChoiceValid(warrior(), specialization, null),
      isTrue,
    );
    expect(
      ClassLevelPowerService.apply(warrior(), specialization, null).talents,
      isEmpty,
    );
  });

  test('a power with options needs a choice', () {
    expect(
      ClassLevelPowerService.isChoiceValid(
        warrior(),
        power('warrior_level_3_talent'),
        null,
      ),
      isFalse,
    );
  });

  group('sheetPowers', () {
    List<String> sheetPowerIds(Character character) {
      return ClassLevelPowerService.sheetPowers(character)
          .map((power) => power.id)
          .toList();
    }

    test('lists the powers without a choice up to the level', () {
      expect(sheetPowerIds(warrior().copyWith(level: 9)), [
        'warrior_dual_strike_bonus',
        'warrior_threaten_bonus',
        'warrior_expert_strike',
      ]);
    });

    test('leaves out powers that give a talent or a choice', () {
      final ids = sheetPowerIds(rogue().copyWith(level: 2));

      expect(ids, ['backstab', 'rogue_armor', 'rogue_pierce_armor_bonus']);
    });

    test('lists the stunt type power of level 20', () {
      expect(
        sheetPowerIds(warrior().copyWith(level: 20)).last,
        'warrior_epic_warrior',
      );
    });

    test('lists the level 1 powers of a mage', () {
      expect(sheetPowerIds(warrior(classId: 'mage')), [
        'arcane_lance',
        'mana_points',
        'magic_training',
      ]);
    });

    test('is empty without a level', () {
      expect(
        sheetPowerIds(
          Character(info: const CharacterInfo(characterClassId: 'rogue')),
        ),
        isEmpty,
      );
    });
  });
}
