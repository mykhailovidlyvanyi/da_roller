//test/data/genders_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/genders.dart';
import 'package:da_roller/data/l10n/character_gender/character_gender_translations.dart';

void main() {
  group('genders', () {
    test('has male, female and non-binary', () {
      expect(genders.map((gender) => gender.id), [
        'male',
        'female',
        'non_binary',
      ]);
    });

    test('every gender has a name in every language', () {
      for (final translations in characterGenderTranslations.values) {
        for (final gender in genders) {
          expect(translations[gender.nameId], isNotNull, reason: gender.id);
        }
      }
    });

    test('falls back to English and then to the id', () {
      expect(getCharacterGenderName('non_binary', 'uk'), 'Небінарна');
      expect(getCharacterGenderName('non_binary', 'de'), 'Non-binary');
      expect(getCharacterGenderName('unknown', 'en'), 'unknown');
    });
  });
}
