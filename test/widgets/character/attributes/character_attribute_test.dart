//test/widgets/character/attributes/character_attribute_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';

void main() {
  group('CharacterAttribute', () {
    test('should create attribute with default values', () {
      const attribute = CharacterAttribute(name: 'STRENGTH');

      expect(attribute.name, 'STRENGTH');
      expect(attribute.baseValue, null);
      expect(attribute.bonuses, isEmpty);
      expect(attribute.focuses, isEmpty);
      expect(attribute.value, 0);
    });

    test('should create attribute with custom values', () {
      final attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 3,
        bonuses: {'race': 2, 'background': 1},
        focuses: [CharacterFocusAssignment.custom('Melee combat')],
      );

      expect(attribute.name, 'STRENGTH');
      expect(attribute.baseValue, 3);
      expect(attribute.bonuses, {'race': 2, 'background': 1});
      expect(attribute.value, 6);
      expect(attribute.focuses, hasLength(1));
      expect(attribute.focuses.single.customName, 'Melee combat');
    });

    test('should calculate total value without bonuses', () {
      const attribute = CharacterAttribute(name: 'STRENGTH', baseValue: 3);

      expect(attribute.value, 3);
    });

    test('should calculate total value with bonuses', () {
      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 3,
        bonuses: {'race': 2, 'background': 1, 'class': 0, 'level': 1},
      );

      expect(attribute.value, 7);
    });

    test('copyWith should update baseValue', () {
      final attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 2,
        bonuses: {'race': 1},
        focuses: [CharacterFocusAssignment.custom('Melee combat')],
      );

      final updated = attribute.copyWith(baseValue: 4);

      expect(updated.baseValue, 4);
      expect(updated.value, 5);
      expect(updated.bonuses, {'race': 1});
      expect(updated.name, 'STRENGTH');
      expect(updated.focuses.single.customName, 'Melee combat');
    });

    test('copyWith should update bonuses', () {
      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 2,
        bonuses: {'race': 1},
      );

      final updated = attribute.copyWith(bonuses: {'race': 2, 'class': 1});

      expect(updated.bonuses, {'race': 2, 'class': 1});
      expect(updated.value, 5);

      expect(attribute.bonuses, {'race': 1});
      expect(attribute.value, 3);
    });

    test('copyWith should update focuses', () {
      const attribute = CharacterAttribute(name: 'STRENGTH', baseValue: 2);

      final updated = attribute.copyWith(
        focuses: [
          CharacterFocusAssignment(
            focusId: 'strength_archery',
            source: CharacterFocusSource(
              type: CharacterFocusSourceType.background,
              id: 'soldier',
            ),
          ),
        ],
      );

      expect(updated.focuses, hasLength(1));
      expect(updated.focuses.single.focusId, 'strength_archery');
      expect(
        updated.focuses.single.source.type,
        CharacterFocusSourceType.background,
      );
      expect(updated.name, 'STRENGTH');
      expect(updated.baseValue, 2);
      expect(updated.value, 2);
    });

    test('copyWith should not modify original attribute', () {
      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 2,
        bonuses: {'race': 1},
      );

      final updated = attribute.copyWith(baseValue: 5);

      expect(attribute.baseValue, 2);
      expect(attribute.value, 3);

      expect(updated.baseValue, 5);
      expect(updated.value, 6);
    });
  });
}
