//lib/services/dice_roll_service.dart

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/models/character/background_language_benefit.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';

class CharacterLanguageService {
  CharacterLanguageService._();

  static Character addLanguage(
    Character character,
    String languageId,
    CharacterLanguageSource source,
  ) {
    final languages = [...character.languages];

    final languageIndex = languages.indexWhere(
      (language) => language.languageId == languageId,
    );

    if (languageIndex == -1) {
      languages.add(
        CharacterLanguage(languageId: languageId, sources: [source]),
      );
    } else {
      final language = languages[languageIndex];
      final sources = [...language.sources];

      final sourceIndex = sources.indexWhere(
        (existingSource) =>
            existingSource.type == source.type &&
            existingSource.id == source.id,
      );

      if (sourceIndex == -1) {
        sources.add(source);
      } else {
        sources[sourceIndex] = source;
      }

      languages[languageIndex] = language.copyWith(sources: sources);
    }

    return character.copyWith(languages: languages);
  }

  static Character removeLanguageSource(
    Character character,
    CharacterLanguageSourceType type,
    String sourceId,
  ) {
    final languages = character.languages
        .map((language) {
          final sources = language.sources
              .where((source) => source.type != type || source.id != sourceId)
              .toList();

          return language.copyWith(sources: sources);
        })
        .where((language) => language.sources.isNotEmpty)
        .toList();

    return character.copyWith(languages: languages);
  }

  static Character syncBackgroundLanguages({
    required Character character,
    required String backgroundId,
    required List<BackgroundLanguageBenefit> backgroundBenefits,
    required List<CharacterRollBackgroundBonus> rollBonuses,
  }) {
    var updatedCharacter = character;

    updatedCharacter = _removeLanguageSourcesByType(
      updatedCharacter,
      CharacterLanguageSourceType.background,
    );

    updatedCharacter = _removeLanguageSourcesByType(
      updatedCharacter,
      CharacterLanguageSourceType.randomBackgroundBonus,
    );

    for (final benefit in backgroundBenefits) {
      updatedCharacter = addLanguage(
        updatedCharacter,
        benefit.languageId,
        CharacterLanguageSource(
          type: CharacterLanguageSourceType.background,
          id: backgroundId,
          canSpeak: benefit.canSpeak,
          canRead: benefit.canRead,
        ),
      );
    }

    for (var i = 0; i < rollBonuses.length; i++) {
      final bonus = rollBonuses[i];

      if (bonus.type != CharacterRollBackgroundBonusType.language) {
        continue;
      }

      updatedCharacter = addLanguage(
        updatedCharacter,
        bonus.language!,
        CharacterLanguageSource(
          type: CharacterLanguageSourceType.randomBackgroundBonus,
          id: 'background_roll_${i + 1}',
          canSpeak: true,
          canRead: true,
        ),
      );
    }

    return updatedCharacter;
  }

  static Character _removeLanguageSourcesByType(
    Character character,
    CharacterLanguageSourceType type,
  ) {
    final languages = character.languages
        .map((language) {
          final sources = language.sources
              .where((source) => source.type != type)
              .toList();

          return language.copyWith(sources: sources);
        })
        .where((language) => language.sources.isNotEmpty)
        .toList();

    return character.copyWith(languages: languages);
  }
}
