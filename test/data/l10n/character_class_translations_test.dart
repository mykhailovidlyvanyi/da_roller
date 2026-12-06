//test/data/l10n/character_class_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/l10n/character_class/character_class_description_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';

void main() {
  group('Character class texts', () {
    for (final language in ['en', 'uk']) {
      test('every class has a name and description in $language', () {
        for (final characterClass in characterClassData) {
          expect(
            characterClassNameTranslations[language]![characterClass.id],
            isNotNull,
            reason: '${characterClass.id} has no $language name',
          );
          expect(
            characterClassDescriptionTranslations[language]![characterClass.id],
            isNotNull,
            reason: '${characterClass.id} has no $language description',
          );
        }
      });
    }

    test('returns Ukrainian texts and falls back to English', () {
      expect(getCharacterClassName('rogue', 'uk'), 'Пройдисвіт');
      expect(getCharacterClassName('rogue', 'de'), 'Rogue');
      expect(
        getCharacterClassDescription('mage', 'uk'),
        startsWith('Магія є в усьому живому'),
      );
    });
  });
}
