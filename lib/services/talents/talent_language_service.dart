//lib/services/talents/talent_language_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/character_language_service.dart';

// The languages Linguistics gives: one at Novice, one more at Expert and two
// more at Master, each chosen by the player when the rank is gained.
class TalentLanguageService {
  TalentLanguageService._();

  static const String linguisticsId = 'linguistics';

  // The languages the talent may give. Tevinter is not one of them.
  static const List<String> languageIds = [
    'ancient_tevene',
    'ander',
    'antivan',
    'arcanum',
    'dwarven',
    'elven',
    'orlesian',
    'qunlat',
    'rivaini',
    'trade_tongue',
  ];

  static Set<String> knownLanguages(Character character) => {
    for (final language in character.languages) language.languageId,
  };

  // How many languages the player has to choose for a new rank of a talent.
  // Fewer than usual when the character knows almost all of them.
  static int requiredCount(
    Set<String> knownLanguages,
    String talentId,
    TalentLevel level,
  ) {
    if (talentId != linguisticsId) return 0;

    return min(
      level == TalentLevel.master ? 2 : 1,
      languageIds.where((id) => !knownLanguages.contains(id)).length,
    );
  }

  // True when [chosen] has exactly [count] different new languages.
  static bool isChoiceValid(
    Set<String> knownLanguages,
    List<String> chosen,
    int count,
  ) {
    return chosen.length == count &&
        chosen.toSet().length == count &&
        chosen.every(
          (id) => languageIds.contains(id) && !knownLanguages.contains(id),
        );
  }

  // [chosen] after a tap on [languageId]: returns a chosen language, and
  // takes the place of the earliest one when all [count] are chosen.
  static List<String> toggle(
    List<String> chosen,
    String languageId,
    int count,
  ) {
    if (chosen.contains(languageId)) {
      return chosen.where((id) => id != languageId).toList();
    }

    return [...chosen.skip(max(0, chosen.length - count + 1)), languageId];
  }

  static Character addLanguages(Character character, List<String> chosen) {
    return chosen.fold(
      character,
      (current, languageId) => CharacterLanguageService.addLanguage(
        current,
        languageId,
        const CharacterLanguageSource(
          type: CharacterLanguageSourceType.talent,
          id: linguisticsId,
        ),
      ),
    );
  }
}
