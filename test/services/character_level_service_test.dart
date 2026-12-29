//test/services/character_level_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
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

  // Class power choices the warrior needs at the level.
  Map<String, String> warriorChoices(int level) {
    return switch (level) {
      2 => {'warrior_level_2_focus': 'dexterity_riding'},
      11 => {'warrior_level_11_talent': 'armor_training'},
      _ => const {},
    };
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
          focusId: 'strength_climbing',
          powerChoices: warriorChoices(2),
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
          focusId: 'strength_climbing',
          powerChoices: warriorChoices(2),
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
          focusId: 'strength_climbing',
          powerChoices: warriorChoices(2),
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
          focusId: 'cunning_military_lore',
          powerChoices: warriorChoices(11),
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
          focusId: 'magic_creation',
          healthRoll: 4,
          manaRoll: null,
        ),
        isFalse,
      );
    });
  });

  test('a level leaves what the fight has done meanwhile', () {
    final start = warrior();
    final raised = start.copyWith(
      level: 2,
      combat: start.combat.copyWith(maxHealth: 41, currentHealth: 25),
    );
    // Taken back while the screen was open.
    final now = start.copyWith(
      combat: start.combat.copyWith(currentHealth: 30)..isProne = true,
      equipment: start.equipment.copyWith(isBowInHands: true),
    );
    final result = CharacterLevelService.withLevelsOf(
      now,
      raised,
      start: start,
    );

    expect(result.level, 2);
    expect((result.combat.currentHealth, result.combat.maxHealth), (35, 41));
    expect(result.combat.maxMana, isNull);
    expect(result.combat.isProne, isTrue);
    expect(result.equipment.isBowInHands, isTrue);
  });

  group('levelUp', () {
    test('raises the level, adds the advance and the Health', () {
      final result = CharacterLevelService.levelUp(
        warrior(),
        attributeName: 'STRENGTH',
        focusId: 'strength_climbing',
        powerChoices: warriorChoices(2),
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

    test('keeps the character mounted', () {
      final character = warrior();
      character.combat.isMounted = true;

      final result = CharacterLevelService.levelUp(
        character,
        attributeName: 'STRENGTH',
        focusId: 'strength_climbing',
        powerChoices: warriorChoices(2),
        healthRoll: 5,
      );

      expect(result.combat.isMounted, isTrue);
    });

    test('keeps what was changed by hand in the combat block', () {
      final character = warrior();
      character.combat.setCustomValue(CombatStat.defence, 2);

      final result = CharacterLevelService.levelUp(
        character,
        attributeName: 'STRENGTH',
        focusId: 'strength_climbing',
        powerChoices: warriorChoices(2),
        healthRoll: 4,
      );

      expect(result.combat.customValues, {CombatStat.defence: 2});
    });

    test('uses Constitution from before the advance', () {
      final result = CharacterLevelService.levelUp(
        warrior(),
        attributeName: 'CONSTITUTION',
        focusId: 'strength_climbing',
        powerChoices: warriorChoices(2),
        healthRoll: 1,
      );

      expect(result.health!.levels.last.constitution, 2);
      expect(result.combat.maxHealth, 39);
    });

    test('adds Constitution only after level 10', () {
      final result = CharacterLevelService.levelUp(
        warrior(level: 10),
        attributeName: 'CUNNING',
        focusId: 'cunning_military_lore',
        powerChoices: warriorChoices(11),
      );

      expect(result.level, 11);
      expect(result.combat.maxHealth, 38);
    });

    test('keeps the Health history when it does not match the sheet level', () {
      final character = warrior(level: 5);

      final result = CharacterLevelService.levelUp(
        character,
        attributeName: 'STRENGTH',
        focusId: 'strength_climbing',
        healthRoll: 2,
      );

      expect(result.health, character.health);
      expect(result.combat.maxHealth, 40);
    });

    test('adds Mana for a class with Mana', () {
      final result = CharacterLevelService.levelUp(
        mage(),
        attributeName: 'MAGIC',
        focusId: 'magic_creation',
        powerChoices: const {'mage_level_2_spell': 'heal'},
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
        () => CharacterLevelService.levelUp(
          warrior(),
          attributeName: 'STRENGTH',
          focusId: 'strength_climbing',
          powerChoices: warriorChoices(2),
        ),
        throwsArgumentError,
      );
    });

    test('refuses a character being created', () {
      expect(
        () => CharacterLevelService.levelUp(
          warrior(level: null),
          attributeName: 'STRENGTH',
          focusId: 'strength_climbing',
          powerChoices: warriorChoices(2),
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
          focusId: 'strength_climbing',
          powerChoices: warriorChoices(2),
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

    test('keeps what is left over, and raises by no more than 1', () {
      final once = CharacterLevelService.spendAdvance(
        withStrength(4, progress: 1),
        2,
        'STRENGTH',
      );
      expect(strength(once).value, 5);
      expect(strength(once).advanceProgress, 1);

      final twice = CharacterLevelService.spendAdvance(once, 4, 'STRENGTH');
      expect(strength(twice).value, 6);
      expect(strength(twice).advanceProgress, 0);

      final many = CharacterLevelService.spendAdvance(
        withStrength(2, progress: 4),
        2,
        'STRENGTH',
      );
      expect(strength(many).value, 3);
      expect(strength(many).advanceProgress, 4);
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
      focusId: 'strength_climbing',
      powerChoices: warriorChoices(2),
      healthRoll: 3,
    );

    expect(result.level, 2);
  });

  group('focus', () {
    Character withFocuses(
      Character character,
      Map<String, List<CharacterFocusAssignment>> focuses,
    ) {
      return character.copyWith(
        attributes: character.attributes.map((attribute) {
          final added = focuses[attribute.name];

          return added == null
              ? attribute
              : attribute.copyWith(focuses: [...attribute.focuses, ...added]);
        }).toList(),
      );
    }

    List<CharacterFocusAssignment> focusesOf(Character character, String name) {
      return character.attributes
          .firstWhere((attribute) => attribute.name == name)
          .focuses;
    }

    Set<String> attributesOf(List<LevelUpFocusOption> options) {
      return options.map((option) => option.attributeName).toSet();
    }

    test('even levels offer focuses of primary attributes', () {
      final options = CharacterLevelService.focusOptions(warrior(), 2);

      expect(attributesOf(options), {'CONSTITUTION', 'STRENGTH', 'DEXTERITY'});
      expect(options.any((option) => option.isImprovement), isFalse);
    });

    test('odd levels offer focuses of secondary attributes', () {
      final options = CharacterLevelService.focusOptions(warrior(), 3);

      expect(attributesOf(options), {
        'CUNNING',
        'COMMUNICATION',
        'MAGIC',
        'PERCEPTION',
        'WILLPOWER',
      });
    });

    test('leaves out the focuses the character has', () {
      final character = withFocuses(warrior(), {
        'STRENGTH': [CharacterFocusAssignment.manual('strength_axes')],
      });

      expect(
        CharacterLevelService.canTakeFocus(character, 2, 'strength_axes'),
        isFalse,
      );
      expect(
        CharacterLevelService.canTakeFocus(character, 2, 'strength_climbing'),
        isTrue,
      );
    });

    test('leaves out focuses of other races', () {
      final options = CharacterLevelService.focusOptions(warrior(), 3);

      expect(
        options.map((option) => option.focusId),
        isNot(contains('cunning_enchantment')),
      );
      expect(
        options.map((option) => option.focusId),
        isNot(contains('perception_detect_darkspawn')),
      );
    });

    test('offers no improvement before level 11', () {
      final character = withFocuses(warrior(level: 8), {
        'CUNNING': [CharacterFocusAssignment.manual('cunning_military_lore')],
      });

      expect(
        CharacterLevelService.canTakeFocus(
          character,
          9,
          'cunning_military_lore',
        ),
        isFalse,
      );
    });

    test('from level 11 improves a focus of the attributes of the level', () {
      final character = withFocuses(warrior(level: 10), {
        'CUNNING': [CharacterFocusAssignment.manual('cunning_military_lore')],
        'STRENGTH': [CharacterFocusAssignment.manual('strength_axes')],
      });

      final options = CharacterLevelService.focusOptions(character, 11);
      final improvements = options.where((option) => option.isImprovement);

      expect(improvements.map((option) => option.focusId), [
        'cunning_military_lore',
      ]);
      expect(
        CharacterLevelService.canTakeFocus(character, 11, 'strength_axes'),
        isFalse,
      );
      expect(
        CharacterLevelService.canTakeFocus(character, 12, 'strength_axes'),
        isTrue,
      );
    });

    test('does not improve a focus twice', () {
      final character = withFocuses(warrior(level: 10), {
        'CUNNING': [
          const CharacterFocusAssignment(
            focusId: 'cunning_military_lore',
            source: CharacterFocusSource(
              type: CharacterFocusSourceType.custom,
              id: 'manual',
            ),
            isImproved: true,
          ),
        ],
      });

      expect(
        CharacterLevelService.canTakeFocus(
          character,
          11,
          'cunning_military_lore',
        ),
        isFalse,
      );
    });

    test('levelUp adds the new focus with the level as its source', () {
      final result = CharacterLevelService.levelUp(
        warrior(),
        attributeName: 'STRENGTH',
        focusId: 'strength_climbing',
        powerChoices: warriorChoices(2),
        healthRoll: 3,
      );

      expect(focusesOf(result, 'STRENGTH'), [
        CharacterFocusAssignment(
          focusId: 'strength_climbing',
          source: CharacterLevelService.focusSource(2),
        ),
      ]);
      expect(focusesOf(result, 'STRENGTH').single.bonus, 2);
    });

    test('levelUp improves the focus to +3', () {
      final character = withFocuses(warrior(level: 10), {
        'CUNNING': [CharacterFocusAssignment.manual('cunning_military_lore')],
      });

      final result = CharacterLevelService.levelUp(
        character,
        attributeName: 'CUNNING',
        focusId: 'cunning_military_lore',
        powerChoices: warriorChoices(11),
      );

      expect(focusesOf(result, 'CUNNING'), hasLength(1));
      expect(focusesOf(result, 'CUNNING').single.bonus, 3);
    });

    test('isComplete needs the focus while the level has one to give', () {
      expect(
        CharacterLevelService.isComplete(
          warrior(),
          level: 2,
          attributeName: 'STRENGTH',
          focusId: null,
          powerChoices: warriorChoices(2),
          healthRoll: 3,
          manaRoll: null,
        ),
        isFalse,
      );
      expect(
        CharacterLevelService.isComplete(
          warrior(),
          level: 2,
          attributeName: 'STRENGTH',
          focusId: 'cunning_military_lore',
          powerChoices: warriorChoices(2),
          healthRoll: 3,
          manaRoll: null,
        ),
        isFalse,
      );
    });

    test('isComplete allows no focus when the level has none to give', () {
      final primaryFocuses = CharacterLevelService.focusOptions(warrior(), 2);
      final character = withFocuses(warrior(), {
        for (final name in ['CONSTITUTION', 'STRENGTH', 'DEXTERITY'])
          name: primaryFocuses
              .where((option) => option.attributeName == name)
              .map((option) => CharacterFocusAssignment.manual(option.focusId))
              .toList(),
      });

      expect(
        CharacterLevelService.isComplete(
          character,
          level: 2,
          attributeName: 'STRENGTH',
          focusId: null,
          powerChoices: {'warrior_level_2_focus': 'cunning_military_lore'},
          healthRoll: 3,
          manaRoll: null,
        ),
        isTrue,
      );
    });
  });

  group('class powers', () {
    test('the class focus cannot repeat the level focus', () {
      expect(
        CharacterLevelService.isComplete(
          warrior(),
          level: 2,
          attributeName: 'STRENGTH',
          focusId: 'strength_climbing',
          powerChoices: {'warrior_level_2_focus': 'strength_climbing'},
          healthRoll: 3,
          manaRoll: null,
        ),
        isFalse,
      );
    });

    test('refuses a choice of a power of another level', () {
      expect(
        CharacterLevelService.isComplete(
          warrior(),
          level: 2,
          attributeName: 'STRENGTH',
          focusId: 'strength_climbing',
          powerChoices: {
            ...warriorChoices(2),
            'warrior_level_3_talent': 'armor_training',
          },
          healthRoll: 3,
          manaRoll: null,
        ),
        isFalse,
      );
    });

    test('levelUp applies the choices of the class powers', () {
      final result = CharacterLevelService.levelUp(
        warrior(level: 2),
        attributeName: 'CUNNING',
        focusId: 'cunning_heraldry',
        powerChoices: {'warrior_level_3_talent': 'armor_training'},
        healthRoll: 2,
      );

      expect(result.talents.single.talentId, 'armor_training');
    });

    test('a level with a specialization needs no choice for it', () {
      expect(
        CharacterLevelService.isComplete(
          warrior(level: 5),
          level: 6,
          attributeName: 'STRENGTH',
          focusId: 'strength_climbing',
          healthRoll: 3,
          manaRoll: null,
        ),
        isTrue,
      );
    });

    test('preview skips a choice that does not suit the level', () {
      final result = CharacterLevelService.preview(
        warrior(),
        level: 2,
        focusId: 'strength_climbing',
        powerChoices: {'warrior_level_2_focus': 'strength_climbing'},
      );

      final strength = result.attributes.firstWhere(
        (attribute) => attribute.name == 'STRENGTH',
      );
      expect(strength.focuses, hasLength(1));
    });
  });

  test('reads the level of an advance bonus key', () {
    expect(CharacterLevelService.advanceLevel('level_12'), 12);
    expect(CharacterLevelService.advanceLevel('background'), isNull);
  });
}
