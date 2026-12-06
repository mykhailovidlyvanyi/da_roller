//test/data/l10n/background_description_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/l10n/character_background/background_description_translations.dart';
import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';

void main() {
  group('Background texts', () {
    for (final language in ['en', 'uk']) {
      test('every background has a name and description in $language', () {
        for (final background in backgrounds) {
          expect(
            backgroundNameTranslations[language]![background.id]?.trim(),
            isNotEmpty,
            reason: '${background.id} has no $language name',
          );
          expect(
            backgroundDescriptionTranslations[language]![background.id]?.trim(),
            isNotEmpty,
            reason: '${background.id} has no $language description',
          );
        }
      });
    }

    test('returns the Ukrainian description', () {
      expect(
        getBackgroundDescription('surface_dwarf', 'uk'),
        startsWith('У давнину гноми правили'),
      );
    });

    test('falls back to English and then to an empty text', () {
      expect(
        getBackgroundDescription('surface_dwarf', 'de'),
        getBackgroundDescription('surface_dwarf', 'en'),
      );
      expect(getBackgroundDescription('unknown', 'en'), isEmpty);
    });
  });
}
