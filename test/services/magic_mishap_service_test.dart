// test/services/magic_mishap_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/spells/magic_mishap.dart';
import 'package:da_roller/services/magic_mishap_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';

List<CharacterAttribute> _attributes({
  int magic = 3,
  int willpower = 2,
  List<String> willpowerFocuses = const [],
}) {
  return [
    CharacterAttribute(name: 'MAGIC', baseValue: magic),
    CharacterAttribute(
      name: 'WILLPOWER',
      baseValue: willpower,
      focuses: [
        for (final id in willpowerFocuses) CharacterFocusAssignment.manual(id),
      ],
    ),
  ];
}

DiceRollResult _cast(String spellId, List<int> dice, {int step = 0}) {
  final spell = findSpellById(spellId)!;

  return DiceRollResult(
    roll: SpellRollService.createCastingRoll(
      spell: spell,
      attributes: _attributes(magic: 0),
      attributeLabel: 'Attribute',
      focusLabel: 'Focus',
      step: step,
    ),
    diceResults: dice,
  );
}

void main() {
  group('MagicMishapService.fromCastingRoll', () {
    test('a failed cast with 1 on the dragon die of a spell with a '
        'prerequisite is a mishap', () {
      // Grease needs TN 15.
      final mishap = MagicMishapService.fromCastingRoll(
        _cast('grease', [3, 4, 1]),
      );

      expect(mishap?.spell.id, 'grease');
      expect(mishap?.manaCost, 7);
    });

    test('keeps the power step of the cast', () {
      // Mana Clash: 10 Mana and 2 more a step.
      final mishap = MagicMishapService.fromCastingRoll(
        _cast('mana_clash', [2, 2, 1], step: 2),
      );

      expect(mishap?.step, 2);
      expect(mishap?.manaCost, 14);
      expect(mishap?.penalty, 28);
    });

    test('a talent that makes the school cheaper lowers the cost', () {
      final cast = _cast('mana_clash', [2, 2, 1], step: 2);
      final mishap = MagicMishapService.fromCastingRoll(
        cast,
        cheaperSchools: {findSpellById('mana_clash')!.school},
      );

      expect(mishap?.manaCost, 13);
      expect(mishap?.penalty, 26);
    });

    test('is no mishap with another dragon die', () {
      expect(
        MagicMishapService.fromCastingRoll(_cast('grease', [3, 4, 2])),
        isNull,
      );
    });

    test('is no mishap when the cast succeeds', () {
      // 6 + 6 + 1 + 3 Magic = 16 against TN 15.
      final spell = findSpellById('grease')!;
      final result = DiceRollResult(
        roll: SpellRollService.createCastingRoll(
          spell: spell,
          attributes: _attributes(),
          attributeLabel: 'Attribute',
          focusLabel: 'Focus',
        ),
        diceResults: const [6, 6, 1],
      );

      expect(MagicMishapService.fromCastingRoll(result), isNull);
    });

    test('a spell without a prerequisite never causes one', () {
      expect(
        MagicMishapService.fromCastingRoll(_cast('walking_bomb', [2, 3, 1])),
        isNull,
      );
    });

    test('other rolls are no mishap', () {
      final result = DiceRollResult(
        roll: const DiceRoll(
          type: DiceRollType.attribute,
          diceCount: 3,
          targetNumber: 15,
          subject: AttributeRollSubject('MAGIC'),
        ),
        diceResults: const [2, 3, 1],
      );

      expect(MagicMishapService.fromCastingRoll(result), isNull);
    });
  });

  group('MagicMishapEffect', () {
    test('the dragon die picks the row of the table', () {
      expect(MagicMishapEffect.fromDragonDie(1), MagicMishapEffect.manaDrain);
      expect(MagicMishapEffect.fromDragonDie(2), MagicMishapEffect.manaBurn);
      expect(MagicMishapEffect.fromDragonDie(3), MagicMishapEffect.backlash);
      expect(MagicMishapEffect.fromDragonDie(4), MagicMishapEffect.wrongTarget);
      expect(MagicMishapEffect.fromDragonDie(5), MagicMishapEffect.lostInFade);
      expect(MagicMishapEffect.fromDragonDie(6), MagicMishapEffect.torment);
      expect(() => MagicMishapEffect.fromDragonDie(7), throwsArgumentError);
    });
  });

  group('MagicMishapService rolls', () {
    final grease = MagicMishap(spell: findSpellById('grease')!);

    test('the Self-Discipline test adds Willpower and the focus against the '
        'target number of the spell', () {
      final roll = MagicMishapService.selfDisciplineTest(
        mishap: grease,
        attributes: _attributes(
          willpowerFocuses: ['willpower_self_discipline'],
        ),
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
      );

      expect(roll.type, DiceRollType.attribute);
      expect(roll.diceCount, 3);
      expect(roll.targetNumber, 15);
      expect(roll.modifier, 2);
      expect(roll.extraModifier, 2);

      final subject = roll.subject as MagicMishapRollSubject;
      expect(subject.spellId, 'grease');
      expect(subject.kind, MagicMishapRollKind.selfDiscipline);
    });

    test('the Torment tests are against TN 13 with their focus', () {
      final faith = MagicMishapService.tormentTest(
        mishap: grease,
        faith: true,
        attributes: _attributes(willpowerFocuses: ['willpower_faith']),
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
      );
      final discipline = MagicMishapService.tormentTest(
        mishap: grease,
        faith: false,
        attributes: _attributes(willpowerFocuses: ['willpower_faith']),
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
      );

      expect(faith.targetNumber, 13);
      expect(faith.extraModifier, 2);
      expect(
        (faith.subject as MagicMishapRollSubject).kind,
        MagicMishapRollKind.tormentFaith,
      );
      expect(discipline.extraModifier, 0);
      expect(
        (discipline.subject as MagicMishapRollSubject).kind,
        MagicMishapRollKind.tormentSelfDiscipline,
      );
    });

    test('rolls 1d6 rounds and 2d6 minutes', () {
      final rounds = MagicMishapService.backlashRoundsRoll(grease);
      final minutes = MagicMishapService.tranceMinutesRoll(grease);

      expect(rounds.diceCount, 1);
      expect(
        (rounds.subject as MagicMishapRollSubject).kind,
        MagicMishapRollKind.backlashRounds,
      );
      expect(minutes.diceCount, 2);
      expect(
        (minutes.subject as MagicMishapRollSubject).kind,
        MagicMishapRollKind.tranceMinutes,
      );
    });

    test('the wrong target gets the effect at the power step of the cast', () {
      final roll = MagicMishapService.wrongTargetRoll(
        mishap: MagicMishap(spell: findSpellById('mana_clash')!, step: 2),
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;

      // 1d6 + Magic, +1 a step.
      expect(roll.diceCount, 1);
      expect(roll.modifier, 3);
      expect(roll.extraModifier, 2);
      expect(
        (roll.subject as MagicMishapRollSubject).kind,
        MagicMishapRollKind.wrongTargetDamage,
      );

      final healing = MagicMishapService.wrongTargetRoll(
        mishap: MagicMishap(spell: findSpellById('group_heal')!),
        attributes: _attributes(),
        attributeLabel: 'Attribute',
        bonusLabel: 'Bonus',
      )!;
      expect(
        (healing.subject as MagicMishapRollSubject).kind,
        MagicMishapRollKind.wrongTargetHealing,
      );
    });

    test('a spell without damage or healing has no wrong target roll', () {
      expect(
        MagicMishapService.wrongTargetRoll(
          mishap: MagicMishap(spell: findSpellById('haste')!),
          attributes: _attributes(),
          attributeLabel: 'Attribute',
          bonusLabel: 'Bonus',
        ),
        isNull,
      );
    });
  });

  test('Torment has a Willpower test for every two minutes of the '
      'trance', () {
    expect(MagicMishapService.tormentTestCount(2), 1);
    expect(MagicMishapService.tormentTestCount(7), 3);
    expect(MagicMishapService.tormentTestCount(12), 6);
  });

  group('MagicMishapService costs', () {
    final grease = MagicMishap(spell: findSpellById('grease')!);

    test('the fall is avoided only with the Mana for the cost', () {
      expect(
        MagicMishapService.canAvoidFall(
          grease,
          CharacterCombat(maxMana: 20, currentMana: 7),
        ),
        isTrue,
      );
      expect(
        MagicMishapService.canAvoidFall(
          grease,
          CharacterCombat(maxMana: 20, currentMana: 4, bonusMana: 2),
        ),
        isFalse,
      );
    });

    test('Mana Drain takes twice the cost, never more than the mage has', () {
      expect(
        MagicMishapService.manaDrain(
          grease,
          CharacterCombat(maxMana: 30, currentMana: 20),
        ),
        14,
      );
      expect(
        MagicMishapService.manaDrain(
          grease,
          CharacterCombat(maxMana: 30, currentMana: 5, bonusMana: 3),
        ),
        8,
      );
    });

    test('Mana Burn takes twice the cost in Health, never more than the '
        'mage has', () {
      expect(
        MagicMishapService.manaBurn(
          grease,
          CharacterCombat(maxHealth: 30, currentHealth: 30),
        ),
        14,
      );
      expect(
        MagicMishapService.manaBurn(
          grease,
          CharacterCombat(maxHealth: 30, currentHealth: 6, bonusHealth: 4),
        ),
        10,
      );
    });
  });
}
