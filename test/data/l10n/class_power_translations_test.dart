//test/data/l10n/class_power_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';

void main() {
  group('Class power texts', () {
    for (final language in ['en', 'uk']) {
      test('every class power has a name and description in $language', () {
        for (final characterClass in characterClassData) {
          for (final power in characterClass.powers) {
            expect(
              classPowerNameTranslations[language]![power.id],
              isNotNull,
              reason: '${power.id} has no $language name',
            );
            expect(
              classPowerDescriptionTranslations[language]![power.id],
              isNotNull,
              reason: '${power.id} has no $language description',
            );
          }
        }
      });
    }

    test('returns Ukrainian texts and falls back to English', () {
      expect(getClassPowerName('backstab', 'uk'), 'Удар у спину');
      expect(getClassPowerName('backstab', 'de'), 'Backstab');
      expect(
        getClassPowerDescription('mana_points', 'uk'),
        startsWith('На початку у вас 10 + Магія + 1d6'),
      );
    });
  });
}
