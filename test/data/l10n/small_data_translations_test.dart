//test/data/l10n/small_data_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/l10n/caste/caste_name_translations.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_creation_step/character_creation_step_name_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/talents/talent_level.dart';

void main() {
  const languages = ['en', 'uk'];

  group('Caste names', () {
    for (final language in languages) {
      test('every background caste has a $language name', () {
        for (final background in backgrounds) {
          for (final caste in background.backgroundBonusCasteChooseOne) {
            expect(
              casteNameTranslations[language]![caste],
              isNotNull,
              reason: '$caste has no $language name',
            );
          }
        }
      });
    }

    test('returns the Ukrainian name', () {
      expect(getCasteName('miner', 'uk'), 'Шахтарі');
    });
  });

  group('Creation step names', () {
    for (final language in languages) {
      test('every step has a $language name', () {
        for (final step in CharacterCreationStep.values) {
          expect(
            characterCreationStepNameTranslations[language]![step.nameId],
            isNotNull,
            reason: '${step.id} has no $language name',
          );
        }
      });
    }

    test('returns the Ukrainian name', () {
      expect(
        getCharacterCreationStepName(CharacterCreationStep.background, 'uk'),
        'Походження',
      );
    });
  });

  group('Talent names', () {
    for (final language in languages) {
      test('every talent and class power option has a $language name', () {
        final nameIds = {
          for (final talent in talentData) talent.nameId,
          for (final characterClass in characterClassData)
            for (final power in characterClass.powers)
              if (power.type == ClassPowerType.talent)
                for (final option in power.selectionOptions)
                  'talent.$option.name',
        };

        for (final nameId in nameIds) {
          expect(
            talentNameTranslations[language]![nameId],
            isNotNull,
            reason: '$nameId has no $language name',
          );
        }
      });

      test('every talent level has a $language name', () {
        for (final level in TalentLevel.values) {
          expect(talentLevelNameTranslations[language]![level], isNotNull);
        }
      });
    }

    test('returns Ukrainian names and falls back to English', () {
      expect(getTalentName('talent.scouting.name', 'uk'), 'Розвідка');
      expect(getTalentName('talent.scouting.name', 'de'), 'Scouting');
      expect(getTalentLevelName(TalentLevel.novice, 'uk'), 'Новачок');
      expect(getTalentLevelName(TalentLevel.master, 'de'), 'Master');
    });
  });

  group('Attribute names', () {
    for (final language in languages) {
      test('every attribute used in the data has a $language name', () {
        final attributes = {
          for (final focus in focuses) focus.attribute,
          for (final characterClass in characterClassData) ...[
            ...characterClass.primaryAttributes,
            ...characterClass.secondaryAttributes,
          ],
        };

        for (final attribute in attributes) {
          expect(
            attributeNameTranslations[language]![attribute.toLowerCase()],
            isNotNull,
            reason: '$attribute has no $language name',
          );
          expect(
            attributeShortNameTranslations[language]![attribute.toLowerCase()],
            isNotNull,
            reason: '$attribute has no $language short name',
          );
        }
      });
    }

    test('ignores the case of the attribute id', () {
      expect(getAttributeName('STRENGTH', 'uk'), 'Сила');
      expect(getAttributeName('Willpower', 'uk'), 'Сила волі');
      expect(getAttributeName('STRENGTH', 'en'), 'Strength');
      expect(getAttributeName('CUNNING', 'de'), 'Cunning');
    });

    test('short names are unique in each language', () {
      for (final names in attributeShortNameTranslations.values) {
        expect(names.values.toSet(), hasLength(names.length));
      }
    });

    test('gives short attribute names', () {
      expect(getAttributeShortName('DEXTERITY', 'en'), 'Dex');
      expect(getAttributeShortName('STRENGTH', 'uk'), 'Сил');
      expect(getAttributeShortName('Perception', 'de'), 'Per');
    });

    test('translates attribute bonuses', () {
      expect(getAttributeBonusText('Constitution +1', 'uk'), 'Статура +1');
      expect(getAttributeBonusText('Strength +1', 'en'), 'Strength +1');
    });
  });
}
