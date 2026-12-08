//test/services/character_level_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/services/character_level_service.dart';

void main() {
  List<CharacterAttribute> attributes({int constitution = 2, int magic = 3}) {
    return [
      'COMMUNICATION',
      'CONSTITUTION',
      'CUNNING',
      'DEXTERITY',
      'MAGIC',
      'PERCEPTION',
      'STRENGTH',
      'WILLPOWER',
    ].map((name) {
      final value = switch (name) {
        'CONSTITUTION' => constitution,
        'MAGIC' => magic,
        _ => 1,
      };

      return CharacterAttribute(name: name, baseValue: value);
    }).toList();
  }

  Character warrior({int? level = 1}) {
    return Character(
      info: const CharacterInfo(characterClassId: 'warrior'),
      level: level,
      attributes: attributes(),
      health: CharacterHealth.starting(
        baseHealth: 30,
        constitution: 2,
        roll: 4,
      ),
      combat: CharacterCombat(maxHealth: 36, currentHealth: 20),
    );
  }

  Character mage() {
    return Character(
      info: const CharacterInfo(characterClassId: 'mage'),
      level: 1,
      attributes: attributes(),
      health: CharacterHealth.starting(
        baseHealth: 20,
        constitution: 2,
        roll: 3,
      ),
      mana: CharacterMana.starting(baseMana: 10, magic: 3, roll: 5),
      combat: CharacterCombat(
        maxHealth: 25,
        currentHealth: 25,
        maxMana: 18,
        currentMana: 10,
      ),
    );
  }

  group('canLevelUp', () {
    test('allows a level up below level 20 only', () {
      expect(CharacterLevelService.canLevelUp(warrior(level: 19)), isTrue);
      expect(CharacterLevelService.canLevelUp(warrior(level: 20)), isFalse);
    });

    test('refuses a character being created', () {
      expect(CharacterLevelService.canLevelUp(warrior(level: null)), isFalse);
    });
  });

  group('advanceAttributes', () {
    test('even levels take a primary attribute of the class', () {
      expect(CharacterLevelService.advanceAttributes(warrior(), 2), [
        'CONSTITUTION',
        'STRENGTH',
        'DEXTERITY',
      ]);
    });

    test('odd levels take a secondary attribute of the class', () {
      expect(
        CharacterLevelService.advanceAttributes(warrior(), 3),
        contains('CUNNING'),
      );
      expect(
        CharacterLevelService.advanceAttributes(warrior(), 3),
        isNot(contains('STRENGTH')),
      );
    });

    test('any attribute without a class', () {
      expect(
        CharacterLevelService.advanceAttributes(Character(), 2),
        hasLength(8),
      );
    });
  });

  group('isComplete', () {
    test('needs the attribute and the Health roll up to level 10', () {
      final character = warrior();

      expect(
        CharacterLevelService.isComplete(
          character,
          level: 2,
          attributeName: 'STRENGTH',
          healthRoll: null,
          manaRoll: null,
        ),
        isFalse,
      );
      expect(
        CharacterLevelService.isComplete(
          character,
          level: 2,
          attributeName: 'STRENGTH',
          healthRoll: 3,
          manaRoll: null,
        ),
        isTrue,
      );
    });

    test('refuses an attribute of the wrong kind', () {
      expect(
        CharacterLevelService.isComplete(
          warrior(),
          level: 2,
          attributeName: 'CUNNING',
          healthRoll: 3,
          manaRoll: null,
        ),
        isFalse,
      );
    });

    test('needs no Health roll after level 10', () {
      expect(
        CharacterLevelService.isComplete(
          warrior(level: 10),
          level: 11,
          attributeName: 'CUNNING',
          healthRoll: null,
          manaRoll: null,
        ),
        isTrue,
      );
    });

    test('needs the Mana roll for a class with Mana', () {
      expect(
        CharacterLevelService.isComplete(
          mage(),
          level: 2,
          attributeName: 'MAGIC',
          healthRoll: 4,
          manaRoll: null,
        ),
        isFalse,
      );
    });
  });

  group('levelUp', () {
    test('raises the level, adds the advance and the Health', () {
      final result = CharacterLevelService.levelUp(
        warrior(),
        attributeName: 'STRENGTH',
        healthRoll: 5,
      );

      expect(result.level, 2);

      final strength = result.attributes.firstWhere(
        (attribute) => attribute.name == 'STRENGTH',
      );
      expect(strength.value, 2);
      expect(strength.bonuses, {'level_2': 1});

      // Constitution 2 + roll 5.
      expect(result.combat.maxHealth, 43);
      expect(result.combat.currentHealth, 27);
      expect(result.health!.level, 2);
      expect(result.health!.levels.last.roll, 5);
      expect(result.health!.maxHealth, result.combat.maxHealth);
    });

    test('uses Constitution from before the advance', () {
      final result = CharacterLevelService.levelUp(
        warrior(),
        attributeName: 'CONSTITUTION',
        healthRoll: 1,
      );

      expect(result.health!.levels.last.constitution, 2);
      expect(result.combat.maxHealth, 39);
    });

    test('adds Constitution only after level 10', () {
      final result = CharacterLevelService.levelUp(
        warrior(level: 10),
        attributeName: 'CUNNING',
      );

      expect(result.level, 11);
      expect(result.combat.maxHealth, 38);
    });

    test('keeps the Health history when it does not match the sheet level', () {
      final character = warrior(level: 5);

      final result = CharacterLevelService.levelUp(
        character,
        attributeName: 'STRENGTH',
        healthRoll: 2,
      );

      expect(result.health, character.health);
      expect(result.combat.maxHealth, 40);
    });

    test('adds Mana for a class with Mana', () {
      final result = CharacterLevelService.levelUp(
        mage(),
        attributeName: 'MAGIC',
        healthRoll: 4,
        manaRoll: 6,
      );

      // Magic 3 + roll 6, before the advance to Magic.
      expect(result.combat.maxMana, 27);
      expect(result.combat.currentMana, 19);
      expect(result.mana!.level, 2);
      expect(result.mana!.levels.last.magic, 3);
    });

    test('refuses an incomplete level', () {
      expect(
        () =>
            CharacterLevelService.levelUp(warrior(), attributeName: 'STRENGTH'),
        throwsArgumentError,
      );
    });

    test('refuses a character being created', () {
      expect(
        () => CharacterLevelService.levelUp(
          warrior(level: null),
          attributeName: 'STRENGTH',
          healthRoll: 3,
        ),
        throwsStateError,
      );
    });

    test('refuses a level past 20', () {
      expect(
        () => CharacterLevelService.levelUp(
          warrior(level: 20),
          attributeName: 'STRENGTH',
        ),
        throwsStateError,
      );
    });
  });

  group('spendAdvance', () {
    Character withStrength(int value, {int progress = 0}) {
      final character = warrior();

      return character.copyWith(
        attributes: character.attributes.map((attribute) {
          return attribute.name == 'STRENGTH'
              ? attribute.copyWith(baseValue: value, advanceProgress: progress)
              : attribute;
        }).toList(),
      );
    }

    CharacterAttribute strength(Character character) {
      return character.attributes.firstWhere(
        (attribute) => attribute.name == 'STRENGTH',
      );
    }

    test('costs 1, 2 and 3 advances by the new rating', () {
      expect(
        CharacterLevelService.advanceCost(withStrength(-2), 'STRENGTH'),
        1,
      );
      expect(CharacterLevelService.advanceCost(withStrength(4), 'STRENGTH'), 1);
      expect(CharacterLevelService.advanceCost(withStrength(5), 'STRENGTH'), 2);
      expect(CharacterLevelService.advanceCost(withStrength(7), 'STRENGTH'), 2);
      expect(CharacterLevelService.advanceCost(withStrength(8), 'STRENGTH'), 3);
      expect(
        CharacterLevelService.advanceCost(withStrength(11), 'STRENGTH'),
        3,
      );
      expect(
        CharacterLevelService.advanceCost(withStrength(12), 'STRENGTH'),
        isNull,
      );
    });

    test('adds progress until it reaches the cost', () {
      final result = CharacterLevelService.spendAdvance(
        withStrength(6),
        2,
        'STRENGTH',
      );

      expect(strength(result).value, 6);
      expect(strength(result).advanceProgress, 1);
      expect(strength(result).bonuses, isEmpty);
    });

    test('raises the attribute and starts the progress again', () {
      final result = CharacterLevelService.spendAdvance(
        withStrength(6, progress: 1),
        4,
        'STRENGTH',
      );

      expect(strength(result).value, 7);
      expect(strength(result).advanceProgress, 0);
      expect(strength(result).bonuses, {'level_4': 1});
    });

    test('refuses an attribute at the top of the table', () {
      expect(
        () =>
            CharacterLevelService.spendAdvance(withStrength(12), 2, 'STRENGTH'),
        throwsArgumentError,
      );
    });
  });

  test('allows a level without the advance when nothing can take it', () {
    final character = warrior();
    final attributes = character.attributes.map((attribute) {
      return attribute.copyWith(baseValue: 12);
    }).toList();

    final result = CharacterLevelService.levelUp(
      character.copyWith(attributes: attributes),
      attributeName: null,
      healthRoll: 3,
    );

    expect(result.level, 2);
  });

  test('reads the level of an advance bonus key', () {
    expect(CharacterLevelService.advanceLevel('level_12'), 12);
    expect(CharacterLevelService.advanceLevel('background'), isNull);
  });
}
