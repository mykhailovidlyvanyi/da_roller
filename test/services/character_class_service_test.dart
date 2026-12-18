// test/services/character_class_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/services/character_class_service.dart';

Character _character({String backgroundId = '', String classId = ''}) {
  return Character(
    info: CharacterInfo(
      race: 'human',
      gender: 'male',
      backgroundId: backgroundId,
      characterClassId: classId,
    ),
  );
}

void main() {
  group('CharacterClassService', () {
    group('availableClasses', () {
      test('returns all classes without a background', () {
        expect(
          CharacterClassService.availableClassesFor(_character()),
          characterClasses,
        );
      });

      test('returns classes allowed by the background', () {
        expect(
          CharacterClassService.availableClassesFor(
            _character(backgroundId: 'fereldan_freeman'),
          ),
          ['warrior', 'rogue'],
        );
      });

      test('ignores a background unavailable for the race', () {
        expect(
          CharacterClassService.availableClasses(
            race: 'human',
            gender: 'male',
            backgroundId: 'city_elf',
          ),
          characterClasses,
        );
      });
    });

    group('isSelectionComplete', () {
      test('is false without a class or with an unknown class', () {
        expect(
          CharacterClassService.isSelectionComplete(_character()),
          isFalse,
        );
        expect(
          CharacterClassService.isSelectionComplete(
            _character(classId: 'bard'),
          ),
          isFalse,
        );
      });

      test('is false while required class selections are missing', () {
        final warrior = CharacterClassService.findById('warrior')!;

        // Warrior has to pick additional weapon groups.
        expect(warrior.additionalWeaponGroupSelection, isNotNull);
        expect(
          CharacterClassService.isSelectionComplete(
            _character(classId: 'warrior'),
          ),
          isFalse,
        );
      });
    });

    group('isStepComplete', () {
      test('is false when the class is not allowed by the background', () {
        expect(
          CharacterClassService.isStepComplete(
            _character(backgroundId: 'fereldan_freeman', classId: 'mage'),
          ),
          isFalse,
        );
      });

      test('requires the starting Health roll', () {
        final rogue = _character(classId: 'rogue').copyWith(
          attributes: _attributes({'DEXTERITY': 2}),
          classSelection: CharacterClassSelection(
            powerSelections: {
              'rogue_initial_talent': ['scouting'],
            },
          ),
        );

        expect(CharacterClassService.isStepComplete(rogue), isFalse);
        expect(
          CharacterClassService.isStepComplete(
            CharacterClassService.withStartingHealthRoll(rogue, 3),
          ),
          isTrue,
        );
      });

      test('requires the starting Mana roll for Mage only', () {
        final mage = CharacterClassService.withStartingHealthRoll(
          _character(classId: 'mage').copyWith(
            attributes: _attributes({'CUNNING': 2}),
            classSelection: CharacterClassSelection(
              powerSelections: {
                'mage_initial_talent': ['knowledge'],
              },
            ),
          ),
          3,
        );

        expect(CharacterClassService.hasMana(mage), isTrue);
        expect(CharacterClassService.isStepComplete(mage), isFalse);
        expect(
          CharacterClassService.isStepComplete(
            CharacterClassService.withStartingManaRoll(mage, 2),
          ),
          isTrue,
        );
        expect(
          CharacterClassService.hasMana(_character(classId: 'rogue')),
          isFalse,
        );
      });
    });

    group('requiredOptionCount', () {
      int required(String classId, Map<String, int> attributes) {
        final character = _character(classId: classId)
            .copyWith(attributes: _attributes(attributes));
        final power = CharacterClassService.findById(classId)!
            .powersAt(1)
            .firstWhere((power) => power.selectionOptions.isNotEmpty);

        return CharacterClassService.requiredOptionCount(character, power);
      }

      test('a warrior always takes two, as weapon groups open enough', () {
        expect(required('warrior', {}), 2);
      });

      test('a rogue takes none when no requirements are met', () {
        expect(required('rogue', {}), 0);
        expect(required('rogue', {'COMMUNICATION': 1}), 1);
      });

      test('a mage can always take Linguistics', () {
        expect(required('mage', {}), 1);
      });
    });

    group('isSelectionComplete with requirements', () {
      test('is false for a talent whose requirements are not met', () {
        Character thief(int dexterity) => _character(classId: 'rogue').copyWith(
          attributes: _attributes({'DEXTERITY': dexterity}),
          classSelection: CharacterClassSelection(
            powerSelections: {
              'rogue_initial_talent': ['thievery'],
            },
          ),
        );

        expect(CharacterClassService.isSelectionComplete(thief(2)), isFalse);
        expect(CharacterClassService.isSelectionComplete(thief(3)), isTrue);
      });
    });

    group('starting Health', () {
      Character withConstitution(String classId, {String backgroundId = ''}) {
        final character = _character(
          classId: classId,
          backgroundId: backgroundId,
        );

        return character.copyWith(
          attributes: [
            for (final attribute in character.attributes)
              attribute.name == 'CONSTITUTION'
                  ? const CharacterAttribute(
                      name: 'CONSTITUTION',
                      baseValue: 2,
                      bonuses: {'background': 1},
                    )
                  : attribute,
          ],
        );
      }

      test('modifier is the class base value plus Constitution', () {
        expect(
          CharacterClassService.startingHealthModifier(
            withConstitution('warrior'),
          ),
          33,
        );
        expect(
          CharacterClassService.startingHealthModifier(
            withConstitution('rogue'),
          ),
          28,
        );
        expect(
          CharacterClassService.startingHealthModifier(
            withConstitution('mage'),
          ),
          23,
        );
      });

      test('keeps the base value, Constitution and roll of level 1', () {
        final rolled = CharacterClassService.withStartingHealthRoll(
          withConstitution('rogue'),
          4,
        );

        expect(
          rolled.health,
          CharacterHealth.starting(baseHealth: 25, constitution: 3, roll: 4),
        );
        expect(rolled.combat.maxHealth, 32);
        expect(rolled.combat.currentHealth, 32);
      });

      test('does not roll without an available class', () {
        final character = withConstitution(
          'mage',
          backgroundId: 'fereldan_freeman',
        );

        expect(CharacterClassService.startingHealthModifier(character), isNull);
        expect(
          CharacterClassService.withStartingHealthRoll(character, 4).health,
          isNull,
        );
      });

      test('discarding resets Health to default', () {
        final rolled = CharacterClassService.withStartingHealthRoll(
          withConstitution('warrior'),
          6,
        );

        expect(rolled.combat.maxHealth, 39);

        final cleared = CharacterClassService.withoutStartingHealth(rolled);

        expect(cleared.health, isNull);
        expect(cleared.combat.maxHealth, 30);
        expect(cleared.combat.currentHealth, 30);
      });
    });

    group('starting Mana', () {
      Character withMagic(String classId, {String backgroundId = ''}) {
        final character = _character(
          classId: classId,
          backgroundId: backgroundId,
        );

        return character.copyWith(
          attributes: [
            for (final attribute in character.attributes)
              attribute.name == 'MAGIC'
                  ? const CharacterAttribute(
                      name: 'MAGIC',
                      baseValue: 3,
                      bonuses: {'background': 1},
                    )
                  : attribute,
          ],
        );
      }

      test('modifier is the class base value plus Magic', () {
        expect(
          CharacterClassService.startingManaModifier(withMagic('mage')),
          14,
        );
      });

      test('classes without Mana have no modifier and no roll', () {
        for (final classId in ['warrior', 'rogue']) {
          final character = withMagic(classId);

          expect(CharacterClassService.startingManaModifier(character), isNull);
          expect(
            CharacterClassService.withStartingManaRoll(character, 4).mana,
            isNull,
          );
        }
      });

      test('keeps the base value, Magic and roll of level 1', () {
        final rolled = CharacterClassService.withStartingManaRoll(
          withMagic('mage'),
          5,
        );

        expect(
          rolled.mana,
          CharacterMana.starting(baseMana: 10, magic: 4, roll: 5),
        );
        expect(rolled.combat.maxMana, 19);
        expect(rolled.combat.currentMana, 19);
      });

      test('does not roll without an available class', () {
        final character = withMagic('mage', backgroundId: 'fereldan_freeman');

        expect(CharacterClassService.startingManaModifier(character), isNull);
        expect(
          CharacterClassService.withStartingManaRoll(character, 4).mana,
          isNull,
        );
      });

      test('discarding resets Mana to default and keeps Health', () {
        final rolled = CharacterClassService.withStartingManaRoll(
          CharacterClassService.withStartingHealthRoll(withMagic('mage'), 6),
          5,
        );

        final cleared = CharacterClassService.withoutStartingMana(rolled);

        expect(cleared.mana, isNull);
        expect(cleared.combat.maxMana, isNull);
        expect(cleared.combat.currentMana, isNull);
        expect(cleared.health, rolled.health);
        expect(cleared.combat.maxHealth, rolled.combat.maxHealth);
      });

      test('discarding resources resets Health and Mana', () {
        final rolled = CharacterClassService.withStartingManaRoll(
          CharacterClassService.withStartingHealthRoll(withMagic('mage'), 6),
          5,
        );

        final cleared = CharacterClassService.withoutStartingResources(rolled);

        expect(cleared.health, isNull);
        expect(cleared.mana, isNull);
        expect(cleared.combat.maxHealth, 30);
        expect(cleared.combat.maxMana, isNull);
      });
    });

    test('starting Health and Mana rolls keep the character mounted', () {
      final mage = _character(classId: 'mage');
      mage.combat.isMounted = true;

      final withHealth = CharacterClassService.withStartingHealthRoll(mage, 3);
      final withMana = CharacterClassService.withStartingManaRoll(
        withHealth,
        2,
      );

      expect(withHealth.combat.isMounted, isTrue);
      expect(withMana.combat.isMounted, isTrue);
    });

    group('creationWeaponProficiencies', () {
      test('gives the groups of the class with the class as source', () {
        final proficiencies = CharacterClassService.creationWeaponProficiencies(
          _character(classId: 'warrior'),
        );

        expect(
          proficiencies,
          contains(
            const CharacterWeaponProficiency(
              group: WeaponGroup.brawling,
              source: CharacterWeaponProficiencySource(
                type: CharacterWeaponProficiencySourceType.characterClass,
                id: 'warrior',
              ),
            ),
          ),
        );
      });

      test('ignores a class not allowed by the background', () {
        expect(
          CharacterClassService.creationWeaponProficiencies(
            _character(backgroundId: 'fereldan_freeman', classId: 'mage'),
          ),
          isEmpty,
        );
      });

      test('gives the groups of background rolls with the roll as source', () {
        final character = _character().copyWith(
          rollBackgroundBonuses: [
            CharacterRollBackgroundBonus.weaponProficiency(
              weaponGroup: WeaponGroup.bows,
              diceResults: [1, 1],
            ),
          ],
        );

        expect(CharacterClassService.creationWeaponProficiencies(character), [
          const CharacterWeaponProficiency(
            group: WeaponGroup.bows,
            source: CharacterWeaponProficiencySource(
              type: CharacterWeaponProficiencySourceType.backgroundRoll,
              id: 'background_roll_1',
            ),
          ),
        ]);
      });
    });

    test('updating the proficiencies keeps the groups of level up', () {
      const levelUpAxes = CharacterWeaponProficiency(
        group: WeaponGroup.axes,
        source: CharacterWeaponProficiencySource(
          type: CharacterWeaponProficiencySourceType.classPower,
          id: 'warrior_level_4_weapon_group',
        ),
      );
      final character = _character(classId: 'warrior')
          .copyWith(weaponProficiencies: [levelUpAxes]);

      final updated = CharacterClassService.withUpdatedWeaponProficiencies(
        character,
      );

      expect(updated.weaponProficiencies, contains(levelUpAxes));
      expect(updated.weaponGroups, contains(WeaponGroup.brawling));
    });
  });
}

// The attributes of a new character with the given values, the others 0.
List<CharacterAttribute> _attributes(Map<String, int> values) => [
  for (final attribute in Character().attributes)
    attribute.copyWith(baseValue: values[attribute.name] ?? 0),
];
