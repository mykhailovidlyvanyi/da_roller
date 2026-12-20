//test/services/talents/talent_language_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/language/languages.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/character_level_service.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';

import '../../helpers/talents.dart';

void main() {
  int countAt(TalentLevel level, {Set<String> known = const {}}) =>
      TalentLanguageService.requiredCount(known, 'linguistics', level);

  test('gives only languages of the catalogue', () {
    expect(
      languages.map((language) => language.id),
      containsAll(TalentLanguageService.languageIds),
    );
  });

  test('gives one language, one more and two more', () {
    expect(TalentLevel.values.map(countAt), [1, 1, 2]);
    expect(
      TalentLanguageService.requiredCount({}, 'scouting', TalentLevel.novice),
      0,
    );
  });

  test('asks for no more languages than are left', () {
    final known = TalentLanguageService.languageIds.toSet();

    expect(countAt(TalentLevel.novice, known: known), 0);
    expect(countAt(TalentLevel.master, known: known.difference({'elven'})), 1);
  });

  test('refuses known, repeated and foreign languages', () {
    bool isValid(List<String> chosen) =>
        TalentLanguageService.isChoiceValid({'elven'}, chosen, 2);

    expect(isValid(['ander', 'qunlat']), isTrue);
    expect(isValid(['ander']), isFalse);
    expect(isValid(['ander', 'ander']), isFalse);
    expect(isValid(['ander', 'elven']), isFalse);
    expect(isValid(['ander', 'tevinter']), isFalse);
  });

  test('a tap chooses, returns or takes the place of the earliest', () {
    expect(TalentLanguageService.toggle([], 'ander', 2), ['ander']);
    expect(TalentLanguageService.toggle(['ander'], 'ander', 2), isEmpty);
    expect(TalentLanguageService.toggle(['ander', 'elven'], 'qunlat', 2), [
      'elven',
      'qunlat',
    ]);
  });

  test('a Master of Linguistics learns two languages at level up', () {
    final rogue = Character(
      info: const CharacterInfo(characterClassId: 'rogue'),
      level: 4,
      talents: talentUpTo('linguistics', TalentLevel.expert),
    );
    const choices = {'rogue_level_5_talent': 'linguistics'};

    Character levelUp(List<String> languages) {
      return CharacterLevelService.levelUp(
        rogue,
        attributeName: 'CUNNING',
        focusId: CharacterLevelService.focusOptions(rogue, 5).first.focusId,
        powerChoices: choices,
        languages: languages,
        healthRoll: 3,
      );
    }

    expect(() => levelUp(['ander']), throwsArgumentError);
    expect(levelUp(['ander', 'qunlat']).languages.map((l) => l.languageId), [
      'ander',
      'qunlat',
    ]);
  });
}
