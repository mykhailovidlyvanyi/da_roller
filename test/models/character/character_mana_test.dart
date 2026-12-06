// test/models/character/character_mana_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_mana.dart';

void main() {
  group('CharacterMana', () {
    test('starting Mana keeps the base value, Magic and roll', () {
      final mana = CharacterMana.starting(baseMana: 10, magic: 3, roll: 4);

      expect(mana.baseMana, 10);
      expect(mana.level, 1);
      expect(mana.startingLevel.magic, 3);
      expect(mana.startingLevel.roll, 4);
      expect(mana.maxMana, 17);
    });

    test('every level adds Magic and 1d6', () {
      var mana = CharacterMana.starting(baseMana: 10, magic: 3, roll: 4);

      while (mana.level < CharacterMana.maxLevel) {
        mana = mana.addLevel(magic: 3, roll: 2);
      }

      // 10 + (3 + 4) at level 1 + (3 + 2) at levels 2-20.
      expect(mana.maxMana, 10 + 7 + 19 * 5);
    });

    test('keeps Magic of each level apart', () {
      final mana = CharacterMana.starting(
        baseMana: 10,
        magic: 2,
        roll: 1,
      ).addLevel(magic: 4, roll: 6);

      expect(mana.levels.map((level) => level.magic), [2, 4]);
      expect(mana.levels.map((level) => level.roll), [1, 6]);
      expect(mana.maxMana, 10 + 3 + 10);
    });

    test('rejects rolls outside 1d6', () {
      expect(
        () => CharacterMana.starting(baseMana: 10, magic: 0, roll: 0),
        throwsArgumentError,
      );
      expect(
        () => CharacterMana.starting(baseMana: 10, magic: 0, roll: 7),
        throwsArgumentError,
      );
    });

    test('rejects levels past 20', () {
      var mana = CharacterMana.starting(baseMana: 10, magic: 0, roll: 1);

      while (mana.level < CharacterMana.maxLevel) {
        mana = mana.addLevel(magic: 0, roll: 1);
      }

      expect(() => mana.addLevel(magic: 0, roll: 1), throwsArgumentError);
    });

    test('rejects levels out of order', () {
      expect(
        () => CharacterMana(
          baseMana: 10,
          levels: [CharacterManaLevel(level: 2, magic: 0, roll: 1)],
        ),
        throwsArgumentError,
      );
    });

    test('compares by value', () {
      expect(
        CharacterMana.starting(baseMana: 10, magic: 3, roll: 4),
        CharacterMana.starting(baseMana: 10, magic: 3, roll: 4),
      );
    });
  });
}
