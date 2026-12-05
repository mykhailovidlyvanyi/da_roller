//test/data/background/character_roll_background_bonus_tables_test.dart

import 'package:da_roller/data/background/character_roll_background_bonus_tables.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Character Roll Background Bonus Tables', () {
    CharacterRollBackgroundBonus? findBonus(int diceSum) {
      final entry = findCharacterRollBackgroundBonusEntry(
        raceId: 'dwarf',
        backgroundId: 'surface_dwarf',
        diceSum: diceSum,
      );

      if (entry == null) {
        return null;
      }

      return entry.createBonus([diceSum ~/ 2, diceSum - (diceSum ~/ 2)]);
    }

    test('contains eight entries for dwarf surface dwarf background', () {
      final entries = characterRollBackgroundBonusTables.where(
        (entry) =>
            entry.raceId == 'dwarf' && entry.backgroundId == 'surface_dwarf',
      );

      expect(entries.length, 8);
    });

    group('findCharacterRollBackgroundBonusEntry', () {
      final expectedResults = <int, Map<String, Object>>{
        2: {
          'type': CharacterRollBackgroundBonusType.attribute,
          'attribute': 'STRENGTH',
          'attributeBonus': 1,
        },
        3: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'strength_axes',
        },
        4: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'strength_axes',
        },
        5: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'strength_driving',
        },
        6: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'communication_persuasion',
        },
        7: {
          'type': CharacterRollBackgroundBonusType.attribute,
          'attribute': 'COMMUNICATION',
          'attributeBonus': 1,
        },
        8: {
          'type': CharacterRollBackgroundBonusType.attribute,
          'attribute': 'COMMUNICATION',
          'attributeBonus': 1,
        },
        9: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'cunning_engineering',
        },
        10: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'willpower_courage',
        },
        11: {
          'type': CharacterRollBackgroundBonusType.focus,
          'focusId': 'willpower_courage',
        },
        12: {
          'type': CharacterRollBackgroundBonusType.attribute,
          'attribute': 'WILLPOWER',
          'attributeBonus': 1,
        },
      };

      for (final expected in expectedResults.entries) {
        test('maps dice sum ${expected.key} to the correct bonus', () {
          final bonus = findBonus(expected.key);
          final values = expected.value;

          expect(bonus, isNotNull);
          expect(bonus!.type, values['type']);

          if (bonus.type == CharacterRollBackgroundBonusType.attribute) {
            expect(bonus.attribute, values['attribute']);
            expect(bonus.attributeBonus, values['attributeBonus']);
          } else if (bonus.type == CharacterRollBackgroundBonusType.focus) {
            expect(bonus.focusId, values['focusId']);
          }
        });
      }
    });

    test('preserves the exact dice results when creating a bonus', () {
      final entry = findCharacterRollBackgroundBonusEntry(
        raceId: 'dwarf',
        backgroundId: 'surface_dwarf',
        diceSum: 7,
      );

      expect(entry, isNotNull);

      final bonus = entry!.createBonus([3, 4]);

      expect(bonus.diceResults, [3, 4]);
      expect(bonus.diceSum, 7);
    });

    test('returns null for an unknown race', () {
      expect(
        findCharacterRollBackgroundBonusEntry(
          raceId: 'elf',
          backgroundId: 'surface_dwarf',
          diceSum: 7,
        ),
        isNull,
      );
    });

    test('returns null for an unknown background', () {
      expect(
        findCharacterRollBackgroundBonusEntry(
          raceId: 'dwarf',
          backgroundId: 'unknown_background',
          diceSum: 7,
        ),
        isNull,
      );
    });

    test('returns null for dice sums outside the table range', () {
      expect(findBonus(1), isNull);
      expect(findBonus(13), isNull);
    });

    test('tevinter altus roll 6 grants the Arcane Lore focus', () {
      final entry = findCharacterRollBackgroundBonusEntry(
        raceId: 'human',
        backgroundId: 'tevinter_altus',
        diceSum: 6,
      );

      expect(entry?.type, CharacterRollBackgroundBonusType.focus);
      expect(entry?.focusId, 'cunning_arcane_lore');
    });

    test('every focus entry references an existing focus', () {
      final knownFocusIds = focuses.map((focus) => focus.id).toSet();

      for (final entry in characterRollBackgroundBonusTables) {
        if (entry.type != CharacterRollBackgroundBonusType.focus) continue;

        expect(
          knownFocusIds,
          contains(entry.focusId),
          reason:
              '${entry.raceId}/${entry.backgroundId} '
              '${entry.minRoll}-${entry.maxRoll} uses an unknown focus ID',
        );
      }
    });
  });
}
