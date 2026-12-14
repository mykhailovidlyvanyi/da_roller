// test/services/character_spell_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_prerequisite.dart';
import 'package:da_roller/models/spells/spell_tree_entry.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/character_spell_service.dart';

Character _mage({
  List<String> spellIds = const [],
  List<CharacterTalent> talents = const [],
}) {
  return Character(
    info: const CharacterInfo(characterClassId: 'mage'),
    spellIds: spellIds,
    talents: talents,
  );
}

List<String> _availableIds(Character character) {
  return CharacterSpellService.availableSpells(character)
      .map((spell) => spell.id)
      .toList();
}

List<SpellTreeEntry> _tree(Character character) {
  return CharacterSpellService.spellTree(
    character,
    compare: (a, b) => a.id.compareTo(b.id),
  );
}

SpellTreeEntry _entry(List<SpellTreeEntry> tree, String spellId) {
  return tree.singleWhere((entry) => entry.spell.id == spellId);
}

void main() {
  group('CharacterSpellService', () {
    test('a level 1 mage starts with three spells', () {
      expect(CharacterSpellService.startingSpellCount, 3);
    });

    group('availableSpells', () {
      test('offers spells without prerequisites to a new mage', () {
        final ids = _availableIds(_mage());

        expect(ids, containsAll(['heal', 'shock', 'arcane_bolt']));
        expect(ids, isNot(contains('rejuvenate')));
      });

      test('offers a spell once its prerequisite spell is known', () {
        expect(
          _availableIds(_mage(spellIds: ['heal'])),
          contains('rejuvenate'),
        );
      });

      test('offers a spell once the talent has the needed rank', () {
        CharacterTalent primalMagic(TalentLevel level) => CharacterTalent(
          talentId: 'primal_magic',
          level: level,
          source: const CharacterTalentSource(
            type: CharacterTalentSourceType.other,
            id: 'test',
          ),
        );

        expect(_availableIds(_mage()), isNot(contains('shelter')));
        expect(
          _availableIds(_mage(talents: [primalMagic(TalentLevel.novice)])),
          contains('shelter'),
        );
      });

      test('offers no spells to other classes', () {
        final warrior = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        expect(CharacterSpellService.availableSpells(warrior), isEmpty);
      });
    });

    group('spellTree', () {
      test('puts every spell right under the spell it needs', () {
        final ids = _tree(_mage()).map((entry) => entry.spell.id).toList();
        final heal = ids.indexOf('heal');

        expect(ids.sublist(heal, heal + 3), [
          'heal',
          'rejuvenate',
          'mass_rejuvenation',
        ]);
      });

      test('each spell sits one level deeper than the spell it needs', () {
        final tree = _tree(_mage());

        expect(_entry(tree, 'heal').depth, 0);
        expect(_entry(tree, 'rejuvenate').depth, 1);
        expect(_entry(tree, 'mass_rejuvenation').depth, 2);
      });

      test(
        'shows the spells the mage cannot learn yet with what they need',
        () {
          final rejuvenate = _entry(_tree(_mage()), 'rejuvenate');

          expect(rejuvenate.isAvailable, isFalse);
          expect(rejuvenate.missingPrerequisites, [
            isA<SpellPrerequisiteSpell>().having(
              (prerequisite) => prerequisite.spellId,
              'spellId',
              'heal',
            ),
          ]);
        },
      );

      test('keeps its order when a spell is added to the grimoire', () {
        List<String> ids(Character character) =>
            _tree(character).map((entry) => entry.spell.id).toList();

        final tree = _tree(_mage(spellIds: ['heal']));

        expect(ids(_mage(spellIds: ['heal'])), ids(_mage()));
        expect(_entry(tree, 'rejuvenate').isAvailable, isTrue);
      });

      test('lists the spells the mage can learn before the locked ones', () {
        final tree = _tree(_mage());
        final roots = tree.where((entry) => entry.depth == 0).toList();
        final firstLocked = roots.indexWhere((entry) => !entry.isAvailable);

        expect(roots.first.isAvailable, isTrue);
        expect(
          roots.skip(firstLocked).every((entry) => !entry.isAvailable),
          isTrue,
        );
        expect(_entry(tree, 'shelter').isAvailable, isFalse);
      });

      test('shows every spell but the ones that need a specialization', () {
        // A spell needs a specialization itself or through a spell it needs.
        bool needsSpecialization(Spell spell) =>
            spell.prerequisites.any((prerequisite) {
              return switch (prerequisite) {
                SpellPrerequisiteSpecialization() => true,
                SpellPrerequisiteSpell(:final spellId) => needsSpecialization(
                  CharacterSpellService.findById(spellId)!,
                ),
                SpellPrerequisiteTalent() => false,
              };
            });

        final ids = _tree(_mage()).map((entry) => entry.spell.id).toList();

        expect(
          ids,
          unorderedEquals(
            spells
                .where((spell) => !needsSpecialization(spell))
                .map((spell) => spell.id),
          ),
        );
      });

      test('is empty for other classes', () {
        final warrior = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        expect(_tree(warrior), isEmpty);
      });
    });

    group('treeOf', () {
      List<SpellTreeEntry> treeOf(List<String> spellIds) {
        return CharacterSpellService.treeOf([
          for (final id in spellIds) CharacterSpellService.findById(id)!,
        ], compare: (a, b) => a.id.compareTo(b.id));
      }

      test('puts a spell under the spell it needs when that one is given', () {
        final tree = treeOf(['rejuvenate', 'shock', 'heal']);

        expect(tree.map((entry) => entry.spell.id), [
          'heal',
          'rejuvenate',
          'shock',
        ]);
        expect(_entry(tree, 'rejuvenate').depth, 1);
      });

      test('puts a spell at the top when the spell it needs is not given', () {
        final tree = treeOf(['rejuvenate', 'spirit_mark']);

        expect(_entry(tree, 'rejuvenate').depth, 0);
        expect(_entry(tree, 'spirit_mark').isAvailable, isTrue);
      });
    });

    group('addSpell', () {
      test('adds an available spell to the grimoire', () {
        final mage = CharacterSpellService.addSpell(_mage(), 'heal');

        expect(mage?.spellIds, ['heal']);
      });

      test('rejects a spell whose prerequisite is not known', () {
        expect(CharacterSpellService.addSpell(_mage(), 'rejuvenate'), isNull);
      });

      test('rejects a spell already in the grimoire', () {
        expect(
          CharacterSpellService.addSpell(_mage(spellIds: ['heal']), 'heal'),
          isNull,
        );
      });

      test('rejects a fourth spell', () {
        final mage = _mage(spellIds: ['heal', 'shock', 'arcane_bolt']);

        expect(CharacterSpellService.addSpell(mage, 'flame_blast'), isNull);
      });
    });

    group('removeSpell', () {
      test('removes the spell from the grimoire', () {
        final mage = CharacterSpellService.removeSpell(
          _mage(spellIds: ['heal', 'shock']),
          'heal',
        );

        expect(mage.spellIds, ['shock']);
      });

      test('also removes the spells that needed it', () {
        final mage = CharacterSpellService.removeSpell(
          _mage(spellIds: ['heal', 'rejuvenate', 'mass_rejuvenation']),
          'heal',
        );

        expect(mage.spellIds, isEmpty);
      });
    });

    test('the step is complete with three spells', () {
      expect(
        CharacterSpellService.isStepComplete(_mage(spellIds: ['heal'])),
        isFalse,
      );
      expect(
        CharacterSpellService.isStepComplete(
          _mage(spellIds: ['heal', 'shock', 'arcane_bolt']),
        ),
        isTrue,
      );
    });
  });
}
