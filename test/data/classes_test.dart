//test/data/classes_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_description_translations.dart';

import 'package:da_roller/models/character/character_class.dart';

void main() {
  CharacterClass findClass(String classId) {
    return characterClassData.firstWhere(
      (characterClass) => characterClass.id == classId,
    );
  }

  group('Character class definitions', () {
    test('contains Warrior, Rogue, and Mage IDs', () {
      expect(characterClasses, ['warrior', 'rogue', 'mage']);
      expect(characterClassData.map((characterClass) => characterClass.id), [
        'warrior',
        'rogue',
        'mage',
      ]);
    });

    test('every class has three primary and five secondary attributes', () {
      for (final characterClass in characterClassData) {
        expect(
          characterClass.primaryAttributes,
          hasLength(3),
          reason: '${characterClass.id} should have 3 primary attributes',
        );

        expect(
          characterClass.secondaryAttributes,
          hasLength(5),
          reason: '${characterClass.id} should have 5 secondary attributes',
        );

        expect(
          characterClass.primaryAttributes.toSet().intersection(
            characterClass.secondaryAttributes.toSet(),
          ),
          isEmpty,
          reason: '${characterClass.id} has duplicate attribute assignments',
        );
      }
    });

    test('every class has a translated name and description', () {
      for (final characterClass in characterClassData) {
        expect(getCharacterClassName(characterClass.id, 'en'), isNotEmpty);
        expect(
          getCharacterClassDescription(characterClass.id, 'en'),
          isNotEmpty,
        );
      }
    });

    test('every class has valid starting health', () {
      for (final characterClass in characterClassData) {
        expect(characterClass.startingHealth.baseValue, greaterThan(0));
        expect(characterClass.startingHealth.diceCount, 1);
        expect(characterClass.startingHealth.diceSides, 6);
      }
    });

    test('Warrior has the correct starting resources and weapon groups', () {
      final warrior = findClass('warrior');

      expect(warrior.startingHealth.baseValue, 30);
      expect(warrior.startingHealth.attributeName, isNull);
      expect(warrior.startingMana, isNull);

      expect(warrior.weaponGroups, [WeaponGroup.brawling]);

      final selection = warrior.additionalWeaponGroupSelection!;

      expect(selection.selectionCount, 3);
      expect(selection.options, hasLength(9));
      expect(selection.options, contains(WeaponGroup.bows));
      expect(selection.options, contains(WeaponGroup.axes));
      expect(selection.options, isNot(contains(WeaponGroup.brawling)));
    });

    test('Rogue has the correct starting health and weapon groups', () {
      final rogue = findClass('rogue');

      expect(rogue.startingHealth.baseValue, 25);
      expect(rogue.startingHealth.attributeName, 'CONSTITUTION');
      expect(rogue.startingMana, isNull);
      expect(rogue.additionalWeaponGroupSelection, isNull);

      expect(rogue.weaponGroups, [
        WeaponGroup.bows,
        WeaponGroup.brawling,
        WeaponGroup.lightBlades,
        WeaponGroup.staves,
      ]);
    });

    test('Mage has the correct starting health, mana, and weapon groups', () {
      final mage = findClass('mage');

      expect(mage.startingHealth.baseValue, 20);
      expect(mage.startingHealth.attributeName, 'CONSTITUTION');

      expect(mage.startingMana, isNotNull);
      expect(mage.startingMana!.baseValue, 10);
      expect(mage.startingMana!.attributeName, 'MAGIC');
      expect(mage.startingMana!.diceCount, 1);

      expect(mage.additionalWeaponGroupSelection, isNull);
      expect(mage.weaponGroups, [WeaponGroup.brawling, WeaponGroup.staves]);
    });

    test('Warrior has two initial talent selections', () {
      final warrior = findClass('warrior');

      final power = warrior.powers.firstWhere(
        (power) => power.name == 'Warrior Initial Talents',
      );

      expect(power.selectionCount, 2);
      expect(power.selectionOptions, hasLength(6));
      expect(power.rank, 'Novice');
    });

    test('Rogue has one initial talent selection', () {
      final rogue = findClass('rogue');

      final power = rogue.powers.firstWhere(
        (power) => power.name == 'Rogue Initial Talent',
      );

      expect(power.selectionCount, 1);
      expect(power.selectionOptions, ['Scouting', 'Contacts', 'Thievery']);
      expect(power.rank, 'Novice');
    });

    test('Mage has one initial talent selection', () {
      final mage = findClass('mage');

      final power = mage.powers.firstWhere(
        (power) => power.name == 'Mage Initial Talent',
      );

      expect(power.selectionCount, 1);
      expect(power.selectionOptions, ['Chirurgy', 'Knowledge', 'Linguistics']);
      expect(power.rank, 'Novice');
    });

    test('all selectable power names are unique', () {
      final selectablePowerNames = characterClassData
          .expand((characterClass) => characterClass.powers)
          .where((power) => power.selectionOptions.isNotEmpty)
          .map((power) => power.name)
          .toList();

      expect(selectablePowerNames.toSet().length, selectablePowerNames.length);
    });
  });
}
