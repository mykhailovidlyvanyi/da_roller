//test/models/character/character_class_selection_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_class_selection.dart';

void main() {
  group('CharacterClassSelection', () {
    test('uses empty collections by default', () {
      final selection = CharacterClassSelection();

      expect(selection.additionalWeaponGroups, isEmpty);
      expect(selection.powerSelections, isEmpty);
    });

    test('returns an empty list for an unknown power name', () {
      final selection = CharacterClassSelection();

      expect(selection.selectionsFor('Unknown Power'), isEmpty);
    });

    test('copies input collections', () {
      final weaponGroups = [WeaponGroup.bows];
      final powerSelections = <String, List<String>>{
        'Rogue Initial Talent': ['Scouting'],
      };

      final selection = CharacterClassSelection(
        additionalWeaponGroups: weaponGroups,
        powerSelections: powerSelections,
      );

      weaponGroups.add(WeaponGroup.axes);
      powerSelections['Rogue Initial Talent']!.add('Contacts');
      powerSelections['Mage Initial Talent'] = ['Knowledge'];

      expect(selection.additionalWeaponGroups, [WeaponGroup.bows]);
      expect(selection.selectionsFor('Rogue Initial Talent'), ['Scouting']);
      expect(selection.selectionsFor('Mage Initial Talent'), isEmpty);
    });

    test('does not allow modifying its collections', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'Rogue Initial Talent': ['Scouting'],
        },
      );

      expect(
        () => selection.additionalWeaponGroups.add(WeaponGroup.axes),
        throwsUnsupportedError,
      );

      expect(
        () => selection.powerSelections['Mage Initial Talent'] = ['Knowledge'],
        throwsUnsupportedError,
      );

      expect(
        () => selection.selectionsFor('Rogue Initial Talent').add('Contacts'),
        throwsUnsupportedError,
      );
    });

    test('copyWith updates weapon groups and preserves power selections', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'Warrior Initial Talents': ['Style of Archery', 'Dual Weapon Style'],
        },
      );

      final updated = selection.copyWith(
        additionalWeaponGroups: [
          WeaponGroup.bludgeoningWeapons,
          WeaponGroup.polearms,
          WeaponGroup.staves,
        ],
      );

      expect(updated.additionalWeaponGroups, [
        WeaponGroup.bludgeoningWeapons,
        WeaponGroup.polearms,
        WeaponGroup.staves,
      ]);

      expect(updated.selectionsFor('Warrior Initial Talents'), [
        'Style of Archery',
        'Dual Weapon Style',
      ]);
    });

    test('copyWith updates power selections and preserves weapon groups', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'Rogue Initial Talent': ['Scouting'],
        },
      );

      final updated = selection.copyWith(
        powerSelections: {
          'Rogue Initial Talent': ['Contacts'],
        },
      );

      expect(updated.additionalWeaponGroups, [WeaponGroup.bows]);
      expect(updated.selectionsFor('Rogue Initial Talent'), ['Contacts']);
    });

    test('can clear selections using empty collections', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'Rogue Initial Talent': ['Scouting'],
        },
      );

      final updated = selection.copyWith(
        additionalWeaponGroups: [],
        powerSelections: {},
      );

      expect(updated.additionalWeaponGroups, isEmpty);
      expect(updated.powerSelections, isEmpty);
    });
  });
}
