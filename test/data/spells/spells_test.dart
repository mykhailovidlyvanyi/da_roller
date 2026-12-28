//test/data/spells/spells_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/models/talents/talent_level.dart';

void main() {
  const languages = ['en', 'uk'];

  group('Spells', () {
    test('ids are unique', () {
      final ids = spells.map((spell) => spell.id).toSet();

      expect(ids.length, spells.length);
    });

    test('tests use known focus ids', () {
      final focusIds = focuses.map((focus) => focus.id).toSet();

      for (final spell in spells) {
        final test = spell.test;
        if (test == null) continue;

        expect(test.focusIds, isNotEmpty, reason: spell.id);
        for (final focusId in [
          ...test.focusIds,
          if (test.difficulty case OpposedSpellTest(:final casterFocusIds))
            ...casterFocusIds,
        ]) {
          expect(focusIds, contains(focusId), reason: spell.id);
        }
      }
    });

    test('a resisted spell deals no more dice of the same damage', () {
      for (final spell in spells) {
        final onSuccess = spell.test?.onSuccess;
        if (onSuccess is! ReducedDamage) continue;

        final roll = spell.roll!;
        expect(onSuccess.roll.kind, roll.kind, reason: spell.id);
        expect(
          onSuccess.roll.isPenetrating,
          roll.isPenetrating,
          reason: spell.id,
        );
        expect(
          onSuccess.roll.diceCount,
          lessThanOrEqualTo(roll.diceCount),
          reason: spell.id,
        );
      }
    });

    test('spells tell what a target who resists them takes', () {
      final lightning = findSpellById('lightning')!.test!;
      expect(lightning.isAskedOnCast, isTrue);
      expect((lightning.onSuccess as ReducedDamage).roll.attribute, 'MAGIC');
      expect(
        findSpellById('fist_of_the_maker')!.test!.onSuccess,
        isA<NoDamage>(),
      );
      expect(findSpellById('fireball')!.test!.onSuccess, isA<SameDamage>());
      expect(
        findSpellById('walking_bomb')!.test!.timing,
        SpellTestTiming.startOfTargetTurn,
      );
      expect(
        findSpellById('levitate')!.test!.difficulty,
        isA<OpposedSpellTest>(),
      );
    });

    test('Chain Lightning arcs to secondary targets, and a resisting target '
        'takes one die less', () {
      final chain = findSpellById('chain_lightning')!;

      expect(chain.test!.onSuccess, isA<OneDieLess>());
      expect(chain.secondaryTargets!.meters, 10);
      expect(chain.secondaryTargets!.roll.diceCount, 2);
      expect(chain.secondaryTargets!.roll.attribute, 'MAGIC');
      expect(chain.secondaryTargets!.roll.isPenetrating, isTrue);
      expect(chain.scaling!.unit, SpellScalingUnit.target);
      expect(chain.scaling!.stepCost, 3);
      expect(chain.maxStep, 5);
    });

    test('only a spell with damage changes it for a resisting target', () {
      for (final spell in spells) {
        final onSuccess = spell.test?.onSuccess;
        if (onSuccess == null || onSuccess is SameDamage) continue;

        expect(spell.roll, isNotNull, reason: spell.id);
      }
    });

    test('talent prerequisites use known talent ids', () {
      final talentIds = talentData.map((talent) => talent.id).toSet();

      for (final spell in spells) {
        for (final prerequisite in spell.prerequisites) {
          if (prerequisite is SpellPrerequisiteTalent) {
            expect(
              talentIds,
              contains(prerequisite.talentId),
              reason: spell.id,
            );
          }
        }
      }
    });

    test('spell prerequisites are spells in the catalog', () {
      final spellIds = spells.map((spell) => spell.id).toSet();

      for (final spell in spells) {
        for (final prerequisite
            in spell.prerequisites.whereType<SpellPrerequisiteSpell>()) {
          expect(spellIds, contains(prerequisite.spellId), reason: spell.id);
        }
      }
    });

    test('a spell never requires itself', () {
      for (final spell in spells) {
        final spellIds = spell.prerequisites
            .whereType<SpellPrerequisiteSpell>()
            .map((prerequisite) => prerequisite.spellId);

        expect(spellIds, isNot(contains(spell.id)), reason: spell.id);
      }
    });

    test('lasting mark needs a specialization, a talent and a spell', () {
      final prerequisites = findSpellById('lasting_mark')!.prerequisites;

      expect(prerequisites, hasLength(3));
      expect(prerequisites[0], isA<SpellPrerequisiteSpecialization>());
      expect(prerequisites[1], isA<SpellPrerequisiteTalent>());
      expect(prerequisites[2], isA<SpellPrerequisiteSpell>());
    });

    test('shapeshifter forms need a growing specialization level', () {
      final levels =
          ['small_animal_form', 'large_animal_form', 'vicious_beast_form'].map((
            id,
          ) {
            final prerequisite = findSpellById(id)!.prerequisites.single;
            return (prerequisite as SpellPrerequisiteSpecialization).level;
          });

      expect(levels, [
        TalentLevel.novice,
        TalentLevel.expert,
        TalentLevel.master,
      ]);
    });

    test('a specialization with no level in the rulebook needs novice', () {
      final prerequisite =
          findSpellById('aura_of_might')!.prerequisites.single
              as SpellPrerequisiteSpecialization;

      expect(prerequisite.specializationId, 'arcane_warrior');
      expect(prerequisite.level, TalentLevel.novice);
    });

    test('a mana cost range goes up from the lowest cost', () {
      for (final spell in spells) {
        final maxManaCost = spell.maxManaCost;
        if (maxManaCost != null) {
          expect(maxManaCost, greaterThan(spell.manaCost), reason: spell.id);
          expect(spell.isScalable, isFalse, reason: spell.id);
        }
      }
    });

    test('finds a spell by id', () {
      expect(findSpellById('fireball')?.school, SpellSchool.primal);
      expect(findSpellById('unknown'), isNull);
    });

    for (final language in languages) {
      test('every spell has a $language name and description', () {
        final translations = spellTranslations[language]!;

        for (final spell in spells) {
          expect(
            translations[spell.nameId],
            isNotNull,
            reason: '${spell.id} has no $language name',
          );
          expect(
            translations[spell.descriptionId],
            isNotNull,
            reason: '${spell.id} has no $language description',
          );
        }
      });

      test('every prerequisite has a $language name', () {
        final translations = spellTranslations[language]!;

        for (final spell in spells) {
          for (final prerequisite in spell.prerequisites) {
            final nameId = switch (prerequisite) {
              SpellPrerequisiteSpell(:final spellId) => 'spell.$spellId.name',
              SpellPrerequisiteSpecialization() => prerequisite.nameId,
              SpellPrerequisiteTalent() => null,
            };
            if (nameId == null) continue;

            expect(translations[nameId], isNotNull, reason: spell.id);
          }
        }
      });

      test('every school, type and casting time has a $language name', () {
        final translations = spellTranslations[language]!;
        final nameIds = [
          ...SpellSchool.values.map((school) => school.nameId),
          ...SpellType.values.map((type) => type.nameId),
          ...SpellCastingTime.values.map((time) => time.nameId),
        ];

        for (final nameId in nameIds) {
          expect(translations[nameId], isNotNull, reason: nameId);
        }
      });

      test('$language spell texts use a plain dash', () {
        for (final text in spellTranslations[language]!.values) {
          expect(text, isNot(contains('–')));
          expect(text, isNot(contains('—')));
        }
      });
    }

    test('falls back to English and then to the id', () {
      expect(getSpellText('spell.fireball.name', 'de'), 'Fireball');
      expect(getSpellText('spell.unknown.name', 'uk'), 'spell.unknown.name');
    });
  });

  group('Spell', () {
    test('builds translation ids from its id', () {
      final spell = findSpellById('heal')!;

      expect(spell.nameId, 'spell.heal.name');
      expect(spell.descriptionId, 'spell.heal.description');
      expect(spell.castingTime.nameId, 'spell_casting_time.major_action');
    });

    test('shows the mana cost as the rulebook does', () {
      expect(findSpellById('fireball')!.manaCostLabel, '11');
      expect(findSpellById('rock_armor')!.manaCostLabel, '3-8');
      expect(findSpellById('frost_weapons')!.manaCostLabel, '6+');
    });

    test('dispelling spells have no target test', () {
      expect(findSpellById('dispel_magic')!.hasTest, isFalse);
      expect(findSpellById('anti_magic_burst')!.hasTest, isFalse);
    });

    test('summon beast has no target test', () {
      expect(findSpellById('summon_beast')!.hasTest, isFalse);
    });

    test('has a test only when it lists a focus', () {
      expect(findSpellById('shock')!.hasTest, isTrue);
      expect(findSpellById('heal')!.hasTest, isFalse);
    });

    test('a roll never needs more than the three dice of the panel', () {
      for (final spell in spells) {
        final maxStep = spell.maxStep;
        final hasMoreDice = (spell.scaling?.dicePerStep ?? 0) > 0;

        // Dice that grow without a limit could outgrow the panel.
        if (hasMoreDice) expect(maxStep, isNotNull, reason: spell.id);

        final roll = spell.rollAt(maxStep ?? 0);

        if (roll != null) {
          expect(roll.diceCount, inInclusiveRange(1, 3), reason: spell.id);
        }
      }
    });

    test('the rulebook cost range matches the power steps', () {
      for (final spell in spells) {
        final maxManaCost = spell.maxManaCost;

        if (maxManaCost != null) {
          expect(
            spell.manaCostAt(spell.maxStep!),
            maxManaCost,
            reason: spell.id,
          );
        }

        // A cost such as 6+ always has power steps.
        if (spell.isScalable) {
          expect(spell.scaling, isNotNull, reason: spell.id);
        }
      }
    });

    test('rock armor lasts one more hour for each mana point', () {
      final rockArmor = findSpellById('rock_armor')!;

      expect(rockArmor.manaCostAt(0), 3);
      expect(rockArmor.amountAt(0), 1);
      expect(rockArmor.manaCostAt(5), 8);
      expect(rockArmor.amountAt(5), 6);
      expect(rockArmor.maxStep, 5);
    });

    test('heal rolls one more die for each mana point', () {
      final heal = findSpellById('heal')!;

      expect(heal.rollAt(0)!.diceCount, 1);
      expect(heal.rollAt(2)!.diceCount, 3);
      expect(heal.rollAt(2)!.kind, SpellRollKind.healing);
    });

    test('a spell cast one way only has the single step 0', () {
      final lightning = findSpellById('lightning')!;

      expect(lightning.maxStep, 0);
      expect(lightning.manaCostAt(0), 6);
      expect(lightning.rollAt(0)!.isPenetrating, isTrue);
      expect(lightning.amountAt(0), isNull);
    });
  });

  group('Reach of spells', () {
    Spell spell(String id) => spells.firstWhere((spell) => spell.id == id);

    test('goes further with every zone and forbids nothing', () {
      for (final spell in spells) {
        var last = 0;
        for (final zone in spell.reach) {
          expect(zone.kind, isNot(ReachKind.forbidden), reason: spell.id);
          expect(zone.meters, greaterThan(last), reason: spell.id);
          last = zone.meters;
        }
      }
    });

    test('of an area is where it is centred, then the edge of the area', () {
      expect(spell('fireball').reach, const [
        ReachZone(ReachKind.attack, 50),
        ReachZone(ReachKind.farAttack, 54),
      ]);
      expect(spell('spellbloom').reach, const [
        ReachZone(ReachKind.support, 50),
        ReachZone(ReachKind.farSupport, 54),
      ]);
    });

    test('of a spell that spreads from its target goes on past it', () {
      expect(spell('chain_lightning').reach, const [
        ReachZone(ReachKind.attack, 30),
        ReachZone(ReachKind.farAttack, 40),
      ]);
    });

    test('of a helpful spell is blue, of a touch next to the caster', () {
      expect(spell('heroic_defense').reach, const [
        ReachZone(ReachKind.support, 30),
      ]);
      expect(spell('heal').reach, const [ReachZone(ReachKind.support, 2)]);
    });

    test('of Stone Step is where the caster goes', () {
      expect(spell('stone_step').reach, const [ReachZone(ReachKind.move, 24)]);
    });

    test('of Levitate is the whole map, as the caster must only see the '
        'target', () {
      final reach = spell('levitate').reach;

      expect(
        ReachZone.kindAt(
          reach,
          hero: const HexCell(0, 0),
          turnStart: const HexCell(0, 0),
          cell: const HexCell(BattleMap.columns - 1, BattleMap.rows - 1),
        ),
        ReachKind.attack,
      );
    });

    test('is none for a spell on the caster only', () {
      expect(spell('arcane_shield').reach, isEmpty);
    });
  });

  test('a spell whose area is picked on the map can be placed within its '
      'reach', () {
    for (final spell in spells.where((spell) => spell.isPickedOnMap)) {
      if (spell.area is CircleAroundCaster) continue;

      expect(
        spell.reach.any(
          (zone) =>
              zone.kind == ReachKind.attack || zone.kind == ReachKind.support,
        ),
        isTrue,
        reason: spell.id,
      );
    }
  });
}
