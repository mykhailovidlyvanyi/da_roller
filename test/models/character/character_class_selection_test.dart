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

    test('returns an empty list for an unknown power id', () {
      final selection = CharacterClassSelection();

      expect(selection.selectionsFor('Unknown Power'), isEmpty);
    });

    test('copies input collections', () {
      final weaponGroups = [WeaponGroup.bows];
      final powerSelections = <String, List<String>>{
        'rogue_initial_talent': ['Scouting'],
      };

      final selection = CharacterClassSelection(
        additionalWeaponGroups: weaponGroups,
        powerSelections: powerSelections,
      );

      weaponGroups.add(WeaponGroup.axes);
      powerSelections['rogue_initial_talent']!.add('Contacts');
      powerSelections['mage_initial_talent'] = ['Knowledge'];

      expect(selection.additionalWeaponGroups, [WeaponGroup.bows]);
      expect(selection.selectionsFor('rogue_initial_talent'), ['Scouting']);
      expect(selection.selectionsFor('mage_initial_talent'), isEmpty);
    });

    test('does not allow modifying its collections', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'rogue_initial_talent': ['Scouting'],
        },
      );

      expect(
        () => selection.additionalWeaponGroups.add(WeaponGroup.axes),
        throwsUnsupportedError,
      );

      expect(
        () => selection.powerSelections['mage_initial_talent'] = ['Knowledge'],
        throwsUnsupportedError,
      );

      expect(
        () => selection.selectionsFor('rogue_initial_talent').add('Contacts'),
        throwsUnsupportedError,
      );
    });

    test('copyWith updates weapon groups and preserves power selections', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'warrior_initial_talents': ['Style of Archery', 'Dual Weapon Style'],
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

      expect(updated.selectionsFor('warrior_initial_talents'), [
        'Style of Archery',
        'Dual Weapon Style',
      ]);
    });

    test('copyWith updates power selections and preserves weapon groups', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'rogue_initial_talent': ['Scouting'],
        },
      );

      final updated = selection.copyWith(
        powerSelections: {
          'rogue_initial_talent': ['Contacts'],
        },
      );

      expect(updated.additionalWeaponGroups, [WeaponGroup.bows]);
      expect(updated.selectionsFor('rogue_initial_talent'), ['Contacts']);
    });

    test('can clear selections using empty collections', () {
      final selection = CharacterClassSelection(
        additionalWeaponGroups: [WeaponGroup.bows],
        powerSelections: {
          'rogue_initial_talent': ['Scouting'],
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
