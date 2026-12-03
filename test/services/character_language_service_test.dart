//test/services/character_language_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/services/character_language_service.dart';
import 'package:da_roller/models/character/background_language_benefit.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';

void main() {
  group('CharacterLanguageService', () {
    test('adds a new language with its source', () {
      final character = Character();

      final updatedCharacter = CharacterLanguageService.addLanguage(
        character,
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'apostate',
        ),
      );

      expect(updatedCharacter.languages, hasLength(1));
      expect(updatedCharacter.languages.first.languageId, 'elven');
      expect(updatedCharacter.languages.first.canSpeak, isTrue);
      expect(updatedCharacter.languages.first.canRead, isFalse);
      expect(updatedCharacter.languages.first.sources, hasLength(1));

      expect(character.languages, isEmpty);
    });

    test('adds another source to an existing language', () {
      final character = CharacterLanguageService.addLanguage(
        Character(),
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'apostate',
        ),
      );

      final updatedCharacter = CharacterLanguageService.addLanguage(
        character,
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.talent,
          id: 'linguistics',
        ),
      );

      expect(updatedCharacter.languages, hasLength(1));
      expect(updatedCharacter.languages.first.sources, hasLength(2));
      expect(updatedCharacter.languages.first.canSpeak, isTrue);
      expect(updatedCharacter.languages.first.canRead, isFalse);
    });

    test('does not duplicate an existing source', () {
      final character = CharacterLanguageService.addLanguage(
        Character(),
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'apostate',
        ),
      );

      final updatedCharacter = CharacterLanguageService.addLanguage(
        character,
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'apostate',
        ),
      );

      expect(updatedCharacter.languages, hasLength(1));
      expect(updatedCharacter.languages.first.sources, hasLength(1));
      expect(updatedCharacter.languages.first.canSpeak, isTrue);
      expect(updatedCharacter.languages.first.canRead, isFalse);
    });

    test('removes one source while preserving other sources', () {
      final character = CharacterLanguageService.addLanguage(
        Character(),
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'apostate',
        ),
      );

      final characterWithTwoSources = CharacterLanguageService.addLanguage(
        character,
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.talent,
          id: 'linguistics',
        ),
      );

      final updatedCharacter = CharacterLanguageService.removeLanguageSource(
        characterWithTwoSources,
        CharacterLanguageSourceType.background,
        'apostate',
      );

      expect(updatedCharacter.languages, hasLength(1));
      expect(updatedCharacter.languages.first.sources, hasLength(1));
      expect(updatedCharacter.languages.first.canSpeak, isTrue);
      expect(updatedCharacter.languages.first.canRead, isFalse);
    });

    test('removes language when its last source is removed', () {
      final character = CharacterLanguageService.addLanguage(
        Character(),
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: 'apostate',
        ),
      );

      final updatedCharacter = CharacterLanguageService.removeLanguageSource(
        character,
        CharacterLanguageSourceType.background,
        'apostate',
      );

      expect(updatedCharacter.languages, isEmpty);
    });

    test('removes the same source from multiple languages', () {
      var character = Character();

      character = CharacterLanguageService.addLanguage(
        character,
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.talent,
          id: 'linguistics',
        ),
      );

      character = CharacterLanguageService.addLanguage(
        character,
        'dwarven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.talent,
          id: 'linguistics',
        ),
      );

      final updatedCharacter = CharacterLanguageService.removeLanguageSource(
        character,
        CharacterLanguageSourceType.talent,
        'linguistics',
      );

      expect(updatedCharacter.languages, isEmpty);
    });

    test('replaces background languages when background changes', () {
      var character = Character();

      character = CharacterLanguageService.syncBackgroundLanguages(
        character: character,
        backgroundId: 'apostate',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'tevinter'),
        ],
        rollBonuses: [],
      );

      final updatedCharacter = CharacterLanguageService.syncBackgroundLanguages(
        character: character,
        backgroundId: 'merchant',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'antivan'),
        ],
        rollBonuses: [],
      );

      expect(
        updatedCharacter.languages.map((language) => language.languageId),
        ['antivan'],
      );
    });

    test('does not duplicate languages when synchronized repeatedly', () {
      final character = Character();

      final firstSync = CharacterLanguageService.syncBackgroundLanguages(
        character: character,
        backgroundId: 'apostate',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'tevinter'),
          BackgroundLanguageBenefit(languageId: 'elven'),
        ],
        rollBonuses: [],
      );

      final secondSync = CharacterLanguageService.syncBackgroundLanguages(
        character: firstSync,
        backgroundId: 'apostate',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'tevinter'),
          BackgroundLanguageBenefit(languageId: 'elven'),
        ],
        rollBonuses: [],
      );

      expect(secondSync.languages, hasLength(2));
      expect(
        secondSync.languages.map((language) => language.languageId).toSet(),
        {'tevinter', 'elven'},
      );
      expect(
        secondSync.languages
            .firstWhere((language) => language.languageId == 'tevinter')
            .sources,
        hasLength(1),
      );
    });

    test('preserves language sources from other source types', () {
      var character = CharacterLanguageService.addLanguage(
        Character(),
        'elven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.talent,
          id: 'linguistics',
        ),
      );

      character = CharacterLanguageService.addLanguage(
        character,
        'dwarven',
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.race,
          id: 'dwarf',
        ),
      );

      final updatedCharacter = CharacterLanguageService.syncBackgroundLanguages(
        character: character,
        backgroundId: 'apostate',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'tevinter'),
        ],
        rollBonuses: [],
      );

      expect(updatedCharacter.languages, hasLength(3));

      final elven = updatedCharacter.languages.firstWhere(
        (language) => language.languageId == 'elven',
      );
      final dwarven = updatedCharacter.languages.firstWhere(
        (language) => language.languageId == 'dwarven',
      );

      expect(elven.canSpeak, isTrue);
      expect(elven.canRead, isFalse);
      expect(elven.sources, hasLength(1));
      expect(dwarven.canSpeak, isTrue);
      expect(dwarven.canRead, isTrue);
      expect(dwarven.sources, hasLength(1));
    });

    test('combines background and random bonus sources', () {
      final updatedCharacter = CharacterLanguageService.syncBackgroundLanguages(
        character: Character(),
        backgroundId: 'apostate',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'elven'),
        ],
        rollBonuses: [
          CharacterRollBackgroundBonus.language(
            language: 'elven',
            diceResults: [2, 4],
          ),
        ],
      );

      expect(updatedCharacter.languages, hasLength(1));

      final language = updatedCharacter.languages.single;

      expect(language.canSpeak, isTrue);
      expect(language.canRead, isFalse);
      expect(language.sources, hasLength(2));
    });

    test('adds random language bonuses with separate source IDs', () {
      final updatedCharacter = CharacterLanguageService.syncBackgroundLanguages(
        character: Character(),
        backgroundId: 'apostate',
        backgroundBenefits: const [],
        rollBonuses: [
          CharacterRollBackgroundBonus.language(
            language: 'elven',
            diceResults: [2, 4],
          ),
          CharacterRollBackgroundBonus.language(
            language: 'dwarven',
            diceResults: [3, 5],
          ),
        ],
      );

      expect(updatedCharacter.languages, hasLength(2));

      final elven = updatedCharacter.languages.firstWhere(
        (language) => language.languageId == 'elven',
      );
      final dwarven = updatedCharacter.languages.firstWhere(
        (language) => language.languageId == 'dwarven',
      );

      expect(elven.canSpeak, isTrue);
      expect(elven.canRead, isFalse);
      expect(dwarven.canSpeak, isTrue);
      expect(dwarven.canRead, isTrue);

      expect(elven.sources.single.id, 'background_roll_1');
      expect(dwarven.sources.single.id, 'background_roll_2');

      expect(
        elven.sources.single.type,
        CharacterLanguageSourceType.randomBackgroundBonus,
      );
      expect(
        dwarven.sources.single.type,
        CharacterLanguageSourceType.randomBackgroundBonus,
      );
    });

    test('applies Ancient Tevene capabilities to background languages', () {
      final updatedCharacter = CharacterLanguageService.syncBackgroundLanguages(
        character: Character(),
        backgroundId: 'circle_mage',
        backgroundBenefits: const [
          BackgroundLanguageBenefit(languageId: 'ancient_tevene'),
        ],
        rollBonuses: [],
      );

      final language = updatedCharacter.languages.single;

      expect(language.canSpeak, isFalse);
      expect(language.canRead, isTrue);
    });
  });
}
