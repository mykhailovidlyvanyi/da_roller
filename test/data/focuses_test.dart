//test/data/focuses_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character_focus.dart';

void main() {
  group('Focus catalog', () {
    test('contains exactly 80 focuses', () {
      expect(focuses, hasLength(80));
    });

    test('all focus IDs are unique', () {
      final ids = focuses.map((focus) => focus.id).toList();

      expect(ids.toSet(), hasLength(ids.length));
    });

    test('contains the expected number of focuses for each attribute', () {
      final expectedCounts = {
        'Communication': 11,
        'Constitution': 5,
        'Cunning': 20,
        'Dexterity': 15,
        'Magic': 6,
        'Perception': 7,
        'Strength': 12,
        'Willpower': 4,
      };

      for (final entry in expectedCounts.entries) {
        final attributeFocuses = focuses.where(
          (focus) => focus.attribute == entry.key,
        );

        expect(
          attributeFocuses,
          hasLength(entry.value),
          reason: '${entry.key} should have ${entry.value} focuses',
        );
      }
    });

    test('all focuses have non-empty IDs, names, and attributes', () {
      for (final focus in focuses) {
        expect(focus.id, isNotEmpty);
        expect(focus.name, isNotEmpty);
        expect(focus.attribute, isNotEmpty);
      }
    });

    test('all focuses belong to a known attribute', () {
      const expectedAttributes = {
        'Communication',
        'Constitution',
        'Cunning',
        'Dexterity',
        'Magic',
        'Perception',
        'Strength',
        'Willpower',
      };

      for (final focus in focuses) {
        expect(
          expectedAttributes,
          contains(focus.attribute),
          reason: '${focus.id} has an unexpected attribute',
        );
      }
    });
  });

  group('Focus availability', () {
    CharacterFocus getFocus(String id) {
      return focuses.firstWhere((focus) => focus.id == id);
    }

    test('Detect Darkspawn is available only to Grey Wardens', () {
      final focus = getFocus('perception_detect_darkspawn');

      expect(
        focus.isAvailableFor(
          race: 'human',
          isGreyWarden: true,
          isTranquil: false,
        ),
        isTrue,
      );

      expect(
        focus.isAvailableFor(
          race: 'human',
          isGreyWarden: false,
          isTranquil: false,
        ),
        isFalse,
      );

      expect(
        focus.isAvailableFor(
          race: 'dwarf',
          isGreyWarden: false,
          isTranquil: true,
        ),
        isFalse,
      );
    });

    test('Enchantment is available to Dwarves', () {
      final focus = getFocus('cunning_enchantment');

      expect(
        focus.isAvailableFor(
          race: 'dwarf',
          isGreyWarden: false,
          isTranquil: false,
        ),
        isTrue,
      );
    });

    test('Enchantment is available to Tranquil characters of any race', () {
      final focus = getFocus('cunning_enchantment');

      expect(
        focus.isAvailableFor(
          race: 'human',
          isGreyWarden: false,
          isTranquil: true,
        ),
        isTrue,
      );

      expect(
        focus.isAvailableFor(
          race: 'elf',
          isGreyWarden: false,
          isTranquil: true,
        ),
        isTrue,
      );
    });

    test('Enchantment is unavailable to non-Dwarf non-Tranquil characters', () {
      final focus = getFocus('cunning_enchantment');

      expect(
        focus.isAvailableFor(
          race: 'human',
          isGreyWarden: false,
          isTranquil: false,
        ),
        isFalse,
      );
    });

    test('unrestricted focuses are available to all characters', () {
      final focus = getFocus('communication_bargaining');

      expect(
        focus.isAvailableFor(
          race: 'human',
          isGreyWarden: false,
          isTranquil: false,
        ),
        isTrue,
      );

      expect(
        focus.isAvailableFor(race: 'elf', isGreyWarden: true, isTranquil: true),
        isTrue,
      );
    });
  });
}
