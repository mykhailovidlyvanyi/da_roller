//test/models/character/character_language_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_language_source.dart';

void main() {
  group('CharacterLanguage', () {
    test('has no capabilities without sources', () {
      const language = CharacterLanguage(languageId: 'elven');

      expect(language.canSpeak, isFalse);
      expect(language.canRead, isFalse);
      expect(language.sources, isEmpty);
    });

    test('supports speaking without reading', () {
      const language = CharacterLanguage(
        languageId: 'elven',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.background,
            id: 'apostate',
            canSpeak: true,
          ),
        ],
      );

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isFalse);
    });

    test('supports reading without speaking', () {
      const language = CharacterLanguage(
        languageId: 'ancient_tevene',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.background,
            id: 'scholar',
            canRead: true,
          ),
        ],
      );

      expect(language.canSpeak, isFalse);
      expect(language.canRead, isTrue);
    });

    test('combines capabilities from multiple sources', () {
      const language = CharacterLanguage(
        languageId: 'elven',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.background,
            id: 'apostate',
            canSpeak: true,
          ),
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.talent,
            id: 'linguistics',
            canRead: true,
          ),
        ],
      );

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isTrue);
    });

    test('recalculates capabilities after removing a source', () {
      const language = CharacterLanguage(
        languageId: 'elven',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.background,
            id: 'apostate',
            canSpeak: true,
          ),
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.talent,
            id: 'linguistics',
            canRead: true,
          ),
        ],
      );

      final updatedLanguage = language.copyWith(
        sources: [language.sources.last],
      );

      expect(updatedLanguage.canSpeak, isFalse);
      expect(updatedLanguage.canRead, isTrue);
      expect(updatedLanguage.sources, hasLength(1));
    });
  });
}
