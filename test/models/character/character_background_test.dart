//test/models/character/character_background_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/models/character/character_background.dart';
import 'package:da_roller/models/character/background_language_benefit.dart';

void main() {
  group('CharacterBackground', () {
    test('allows creating a background without optional benefits', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Human'],
      );

      expect(background.id, 'test_background');
      expect(background.backgroundBonusAttributeChooseOne, isEmpty);
      expect(background.backgroundBonusFocusChooseOne, isEmpty);
      expect(background.backgroundClassChooseOne, isEmpty);
      expect(background.backgroundBonusLanguageChooseAll, isEmpty);

      expect(
        background.getBackgroundBonusAttributeChooseOneForRace('Human'),
        isEmpty,
      );
      expect(
        background.getBackgroundBonusFocusChooseOneForRace('Human'),
        isEmpty,
      );
      expect(background.getBackgroundClassChooseOneForRace('Human'), isEmpty);
      expect(
        background.getBackgroundBonusLanguageChooseAllForRace('Human'),
        isEmpty,
      );
    });

    test('combines common and race-specific attribute bonuses', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Human', 'Dwarf'],
        backgroundBonusAttributeChooseOne: ['Constitution +1'],
        raceSpecificBackgroundBonusAttributeChooseOne: {
          'Dwarf': ['Strength +1'],
        },
      );

      expect(background.getBackgroundBonusAttributeChooseOneForRace('Human'), [
        'Constitution +1',
      ]);

      expect(background.getBackgroundBonusAttributeChooseOneForRace('Dwarf'), [
        'Constitution +1',
        'Strength +1',
      ]);
    });

    test('combines common and race-specific focus bonuses', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Human', 'Dwarf'],
        backgroundBonusFocusChooseOne: ['Communication (Bargaining)'],
        raceSpecificBackgroundBonusFocusChooseOne: {
          'Dwarf': ['Strength (Axes)'],
        },
      );

      expect(background.getBackgroundBonusFocusChooseOneForRace('Dwarf'), [
        'Communication (Bargaining)',
        'Strength (Axes)',
      ]);
    });

    test('combines common and race-specific class options', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Human', 'Dwarf'],
        backgroundClassChooseOne: ['Warrior'],
        raceSpecificBackgroundClassChooseOne: {
          'Dwarf': ['Rogue'],
        },
      );

      expect(background.getBackgroundClassChooseOneForRace('Dwarf'), [
        'Warrior',
        'Rogue',
      ]);
    });

    test('combines common and race-specific languages', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Human', 'Dwarf'],
        backgroundBonusLanguageChooseAll: [
          BackgroundLanguageBenefit(languageId: 'common'),
        ],
        raceSpecificBackgroundBonusLanguageChooseAll: {
          'Dwarf': [BackgroundLanguageBenefit(languageId: 'dwarven')],
        },
      );

      expect(
        background
            .getBackgroundBonusLanguageChooseAllForRace('Dwarf')
            .map((language) => language.languageId)
            .toList(),
        ['common', 'dwarven'],
      );
    });

    test('returns only common bonuses for races without specific bonuses', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Human', 'Dwarf'],
        backgroundBonusAttributeChooseOne: ['Constitution +1'],
        raceSpecificBackgroundBonusAttributeChooseOne: {
          'Dwarf': ['Strength +1'],
        },
      );

      expect(background.getBackgroundBonusAttributeChooseOneForRace('Human'), [
        'Constitution +1',
      ]);
    });

    test('checks race availability', () {
      const background = CharacterBackground(
        id: 'test_background',
        availableRaces: ['Dwarf'],
      );

      expect(background.isAvailableForRace('Dwarf'), isTrue);
      expect(background.isAvailableForRace('Human'), isFalse);
    });
  });
}
