//test/data/talents/talent_description_translations_test.dart

import 'package:da_roller/data/l10n/talent/talent_description_translations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const talentIds = [
    'scouting',
    'surgery',
    'command',
    'knowledge',
    'contacts',
    'rune_crafting',
    'two_handed_style',
    'dual_weapon_style',
    'polearm_style',
    'weapon_and_shield_style',
    'single_weapon_style',
    'archery_style',
    'thrown_weapon_style',
    'mounted_combat_style',
    'unarmed_style',
    'trap_making',
    'poison_making',
    'carousing',
    'thievery',
    'riding',
    'intrigue',
    'linguistics',
    'creation_magic',
    'entropy_magic',
    'spirit_magic',
    'primal_magic',
    'music',
    'observation',
    'oratory',
    'quick_reflexes',
    'armor_training',
    'animal_training',
  ];

  const languageCodes = ['en', 'pt', 'uk'];
  const descriptionTypes = ['description', 'novice', 'expert', 'master'];

  group('Talent description translations', () {
    for (final languageCode in languageCodes) {
      test('all talent descriptions exist in $languageCode', () {
        final translations = talentDescriptionTranslations[languageCode];

        if (translations == null) {
          fail('Missing translations for language: $languageCode');
        }

        for (final talentId in talentIds) {
          for (final descriptionType in descriptionTypes) {
            final key = 'talent.$talentId.$descriptionType';

            expect(
              translations.containsKey(key),
              isTrue,
              reason: 'Missing translation: $languageCode / $key',
            );

            expect(
              translations[key],
              isNotEmpty,
              reason: 'Empty translation: $languageCode / $key',
            );
          }
        }

        const mountedCombatNote = 'talent.mounted_combat_style.note';

        expect(
          translations.containsKey(mountedCombatNote),
          isTrue,
          reason: 'Missing translation: $languageCode / $mountedCombatNote',
        );

        expect(
          translations[mountedCombatNote],
          isNotEmpty,
          reason: 'Empty translation: $languageCode / $mountedCombatNote',
        );
      });
    }

    test('contains exactly 32 talent IDs', () {
      expect(talentIds.length, 32);
      expect(talentIds.toSet().length, 32);
    });
  });
}
