// test/models/character/character_health_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_health.dart';

void main() {
  group('CharacterHealth', () {
    CharacterHealth healthAtLevel(int level) {
      var health = CharacterHealth.starting(
        baseHealth: 25,
        constitution: 2,
        roll: 4,
      );

      while (health.level < level) {
        final next = health.level + 1;

        health = health.addLevel(
          constitution: 2,
          roll: CharacterHealth.levelHasRoll(next) ? 3 : null,
        );
      }

      return health;
    }

    test('starting Health keeps the base value, Constitution and roll', () {
      final health = CharacterHealth.starting(
        baseHealth: 25,
        constitution: 3,
        roll: 4,
      );

      expect(health.baseHealth, 25);
      expect(health.level, 1);
      expect(health.startingLevel.constitution, 3);
      expect(health.startingLevel.roll, 4);
      expect(health.maxHealth, 32);
    });

    test('levels up to 10 add Constitution and 1d6', () {
      final health = healthAtLevel(10);

      // 25 + (2 + 4) at level 1 + (2 + 3) at levels 2-10.
      expect(health.maxHealth, 25 + 6 + 9 * 5);
      expect(health.levels.every((level) => level.roll != null), isTrue);
    });

    test('levels 11-20 add Constitution only', () {
      final health = healthAtLevel(20);

      expect(
        health.levels.skip(10).every((level) => level.roll == null),
        isTrue,
      );
      expect(health.maxHealth, 25 + 6 + 9 * 5 + 10 * 2);
    });

    test('keeps Constitution of each level apart', () {
      final health = healthAtLevel(1)
          .addLevel(constitution: 3, roll: 5)
          .addLevel(constitution: 4, roll: 1);

      expect(health.levels.map((level) => level.constitution), [2, 3, 4]);
      expect(health.levels.map((level) => level.roll), [4, 5, 1]);
    });

    test('a negative Constitution lowers the gain', () {
      final health = CharacterHealth.starting(
        baseHealth: 20,
        constitution: -2,
        roll: 1,
      );

      expect(health.startingLevel.gain, -1);
      expect(health.maxHealth, 19);
    });

    test('needs a roll up to level 10 and none after it', () {
      expect(
        () => healthAtLevel(9).addLevel(constitution: 2),
        throwsArgumentError,
      );
      expect(
        () => healthAtLevel(10).addLevel(constitution: 2, roll: 3),
        throwsArgumentError,
      );
    });

    test('rejects a roll outside 1d6', () {
      expect(
        () =>
            CharacterHealth.starting(baseHealth: 25, constitution: 0, roll: 0),
        throwsArgumentError,
      );
      expect(
        () =>
            CharacterHealth.starting(baseHealth: 25, constitution: 0, roll: 7),
        throwsArgumentError,
      );
    });

    test('stops at level 20', () {
      expect(
        () => healthAtLevel(20).addLevel(constitution: 2),
        throwsArgumentError,
      );
    });

    test('levels go in order from level 1', () {
      expect(
        () => CharacterHealth(baseHealth: 25, levels: const []),
        throwsArgumentError,
      );
      expect(
        () => CharacterHealth(
          baseHealth: 25,
          levels: [CharacterHealthLevel(level: 2, constitution: 1, roll: 3)],
        ),
        throwsArgumentError,
      );
    });
  });
}
