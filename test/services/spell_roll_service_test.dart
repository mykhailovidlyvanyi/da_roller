// test/services/spell_roll_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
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

    group('highestStep', () {
      test('keeps the limit of the rulebook', () {
        expect(
          SpellRollService.highestStep(
            findSpellById('rock_armor')!,
            availableMana: 100,
            armorStrain: 0,
          ),
          5,
        );
      });

      test('without a limit, goes as far as the Mana pays', () {
        // Frost Weapons: 6 MP and 3 MP per extra minute. 15 - 2 strain
        // pays for 6 + 3 + 3.
        expect(
          SpellRollService.highestStep(
            findSpellById('frost_weapons')!,
            availableMana: 15,
            armorStrain: 2,
          ),
          2,
        );
      });

      test('is 0 when the Mana does not pay for the base cost', () {
        expect(
          SpellRollService.highestStep(
            findSpellById('frost_weapons')!,
            availableMana: 3,
            armorStrain: 0,
          ),
          0,
        );
      });
    });
  });
}
