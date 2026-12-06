//test/data/l10n/background_name_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';

void main() {
  group('getBackgroundName', () {
    test('returns the English name', () {
      expect(getBackgroundName('surface_dwarf', 'en'), 'Surface Dwarf');
    });

    test('falls back to English and then to the id', () {
      expect(getBackgroundName('surface_dwarf', 'de'), 'Surface Dwarf');
      expect(getBackgroundName('unknown', 'en'), 'unknown');
    });

    test('returns the Ukrainian name', () {
      expect(getBackgroundName('surface_dwarf', 'uk'), 'Наземний гном');
      expect(
        getBackgroundName('fereldan_freeman', 'uk', gender: 'non_binary'),
        'Вільна людина Ферелдену',
      );
    });

    test('uses the name for the gender when there is one', () {
      expect(
        getBackgroundName('fereldan_freeman', 'en', gender: 'male'),
        'Fereldan Freeman',
      );
      expect(
        getBackgroundName('fereldan_freeman', 'en', gender: 'female'),
        'Fereldan Freewoman',
      );
      expect(
        getBackgroundName('fereldan_freeman', 'en', gender: 'non_binary'),
        'Fereldan Freeborn',
      );
    });

    test('uses the shared name without a gender or a gender form', () {
      expect(
        getBackgroundName('fereldan_freeman', 'en'),
        'Fereldan Freeman (Freewoman)',
      );
      expect(
        getBackgroundName('surface_dwarf', 'en', gender: 'female'),
        'Surface Dwarf',
      );
    });
  });
}
