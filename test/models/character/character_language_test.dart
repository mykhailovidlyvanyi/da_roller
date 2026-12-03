//test/models/character/character_language_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_language_source.dart';

void main() {
  group('CharacterLanguage', () {
    test('determines Elven capabilities regardless of sources', () {
      const language = CharacterLanguage(languageId: 'elven');

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isFalse);
      expect(language.sources, isEmpty);
    });

    test('determines Ancient Tevene capabilities regardless of sources', () {
      const language = CharacterLanguage(languageId: 'ancient_tevene');

      expect(language.canSpeak, isFalse);
      expect(language.canRead, isTrue);
    });

    test('allows speaking and reading other languages', () {
      const language = CharacterLanguage(languageId: 'dwarven');

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isTrue);
    });

    test('capabilities do not depend on language sources', () {
      const language = CharacterLanguage(
        languageId: 'elven',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.background,
            id: 'apostate',
          ),
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.talent,
            id: 'linguistics',
          ),
        ],
      );

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isFalse);
      expect(language.sources, hasLength(2));
    });

    test('preserves capabilities after removing a source', () {
      const language = CharacterLanguage(
        languageId: 'elven',
        sources: [
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.background,
            id: 'apostate',
          ),
          CharacterLanguageSource(
            type: CharacterLanguageSourceType.talent,
            id: 'linguistics',
          ),
        ],
      );

      final updatedLanguage = language.copyWith(
        sources: [language.sources.last],
      );

      expect(updatedLanguage.canSpeak, isTrue);
      expect(updatedLanguage.canRead, isFalse);
      expect(updatedLanguage.sources, hasLength(1));
    });
  });
}
