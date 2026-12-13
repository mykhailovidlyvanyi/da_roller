// test/services/character_spell_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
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
