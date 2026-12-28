// test/services/spell_roll_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/services/spell_roll_service.dart';

List<CharacterAttribute> _attributes({
  int magic = 3,
  int willpower = 1,
  List<String> magicFocuses = const [],
}) {
  return [
    CharacterAttribute(
      name: 'MAGIC',
      baseValue: magic,
      focuses: [
        for (final id in magicFocuses) CharacterFocusAssignment.manual(id),
      ],
    ),
    CharacterAttribute(name: 'WILLPOWER', baseValue: willpower),
  ];
}

void main() {
  group('SpellRollService', () {
    final lightning = findSpellById('lightning')!;

    test('the casting roll adds Magic and the focus of the school', () {
      final roll = SpellRollService.createCastingRoll(
        spell: lightning,
        attributes: _attributes(magicFocuses: ['magic_primal']),
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
      );

      expect(roll.type, DiceRollType.spellcasting);
      expect(roll.targetNumber, 16);
      expect(roll.diceCount, 3);
      expect(roll.modifier, 3);
      expect(roll.extraModifier, 2);
    });

    test('a focus of another school adds nothing', () {
      final attributes = _attributes(magicFocuses: ['magic_creation']);

      expect(SpellRollService.focusBonus(lightning, attributes), 0);
      expect(SpellRollService.spellpower(lightning, attributes), 13);
    });

    test('names the spell as the subject of its rolls', () {
      final casting = SpellRollService.createCastingRoll(
        spell: lightning,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
      );
      final damage = SpellRollService.createEffectRoll(
        spell: lightning,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;
      final healing = SpellRollService.createEffectRoll(
        spell: findSpellById('heal')!,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;

      expect((casting.subject as SpellcastingRollSubject).spellId, 'lightning');
      expect(damage.subject, isA<SpellEffectRollSubject>());
      expect((damage.subject as SpellEffectRollSubject).isHealing, isFalse);
      expect((healing.subject as SpellEffectRollSubject).isHealing, isTrue);
    });

    test('spellpower is 10 + Magic + the focus of the school', () {
      expect(
        SpellRollService.spellpower(
          lightning,
          _attributes(magicFocuses: ['magic_primal']),
        ),
        15,
      );
    });

    test('the damage roll adds the attribute of the spell', () {
      final roll = SpellRollService.createEffectRoll(
        spell: lightning,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;

      expect(roll.type, DiceRollType.damage);
      expect(roll.diceCount, 2);
      expect(roll.modifier, 3);
      expect(roll.extraModifier, isNull);
    });

    test('Arcane Bolt adds the Dragon Die of the cast, but not to the 1d6 of '
        'a target who resists it', () {
      final bolt = findSpellById('arcane_bolt')!;
      DiceRoll damage({SpellRoll? roll}) => SpellRollService.createEffectRoll(
        spell: bolt,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
        roll: roll,
        castDragonDie: 5,
        dragonDieLabel: 'Dragon Die',
      )!;

      expect(damage().diceCount, 2);
      expect(damage().extraModifier, 5);
      expect(damage().extraModifierLabel, 'Dragon Die');

      final resisted = (bolt.test!.onSuccess as ReducedDamage).roll;
      expect(damage(roll: resisted).diceCount, 1);
      expect(damage(roll: resisted).extraModifier, isNull);
    });

    test('a spell that does not add the Dragon Die keeps its bonus', () {
      final roll = SpellRollService.createEffectRoll(
        spell: lightning,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
        castDragonDie: 6,
      )!;

      expect(roll.extraModifier, isNull);
    });

    test('a share of a roll takes its first dice with all the modifiers', () {
      final roll = SpellRollService.createEffectRoll(
        spell: findSpellById('chain_lightning')!,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;
      final result = DiceRollResult(roll: roll, diceResults: const [4, 5, 6]);

      expect(SpellRollService.damageOfFirstDice(result, 3), 15 + 3);
      expect(SpellRollService.damageOfFirstDice(result, 2), 9 + 3);
      expect(SpellRollService.damageOfFirstDice(result, 1), 4 + 3);
    });

    test('a spirit mark adds Willpower, not Magic', () {
      final roll = SpellRollService.createEffectRoll(
        spell: findSpellById('spirit_mark')!,
        step: 0,
        attributes: _attributes(willpower: 4),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;

      expect(roll.modifier, 4);
    });

    test('a flat bonus goes apart from the attribute', () {
      final roll = SpellRollService.createEffectRoll(
        spell: findSpellById('flame_blast')!,
        step: 0,
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;

      expect(roll.modifier, 0);
      expect(roll.extraModifier, 1);
    });

    test('a spell without a roll has no effect roll', () {
      expect(
        SpellRollService.createEffectRoll(
          spell: findSpellById('rock_armor')!,
          step: 0,
          attributes: _attributes(),
          attributeLabel: 'Attribute',
          bonusLabel: 'Bonus',
        ),
        isNull,
      );
    });

    group('the share of one roll', () {
      // What a target takes of [dice], with [resisted] for one who passed.
      int damage(String spellId, List<int> dice, {bool hasPassed = false}) {
        final spell = findSpellById(spellId)!;
        final attributes = _attributes();
        final result = DiceRollResult(
          roll: SpellRollService.createEffectRoll(
            spell: spell,
            step: 0,
            attributes: attributes,
            attributeLabel: 'Attribute',
            bonusLabel: 'Bonus',
          )!,
          diceResults: dice,
        );
        final share = SpellRollService.shareOf(
          result,
          spellRoll: spell.rollAt(0)!,
          attributes: attributes,
          resisted: hasPassed ? spell.test!.onSuccess : null,
        );
        return share == null
            ? 0
            : SpellRollService.damageOfShare(result, share);
      }

      test('of Flame Blast is 2d6 + 1, or the first die + 1', () {
        expect(damage('flame_blast', [4, 6]), 11);
        expect(damage('flame_blast', [4, 6], hasPassed: true), 5);
      });

      test('of Shock is 1d6 + Magic, or the same die alone', () {
        expect(damage('shock', [4]), 7);
        expect(damage('shock', [4], hasPassed: true), 4);
      });

      test('is nothing for one who passed the test of Fist of the Maker', () {
        expect(damage('fist_of_the_maker', [4]), greaterThan(0));
        expect(damage('fist_of_the_maker', [4], hasPassed: true), 0);
      });
    });
  });
}
