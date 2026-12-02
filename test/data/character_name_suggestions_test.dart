//test/data/character_name_suggestions_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/character_name_suggestions.dart';

void main() {
  group('getCharacterNameSuggestions', () {
    test('returns dwarf suggestions for any dwarf background', () {
      final result = getCharacterNameSuggestions(
        race: 'dwarf',
        backgroundId: 'low_born_dwarf',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Dwarven names');
      expect(result.first.femaleNames, contains('Branka'));
      expect(result.first.maleNames, contains('Gorim'));
      expect(
        result.first.additionalExamples['House names'],
        contains('Tethras'),
      );
    });

    test('returns Fereldenian suggestions for City Elf', () {
      final result = getCharacterNameSuggestions(
        race: 'elf',
        backgroundId: 'city_elf',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Fereldenian names');
      expect(result.first.femaleNames, contains('Anora'));
      expect(result.first.maleNames, contains('Alistair'));
    });

    test('returns elven suggestions with clan names for Dalish Elf', () {
      final result = getCharacterNameSuggestions(
        race: 'elf',
        backgroundId: 'dalish_elf',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Elven names');
      expect(result.first.femaleNames, contains('Lanaya'));
      expect(result.first.maleNames, contains('Zathrian'));
      expect(
        result.first.additionalExamples['Valeano clan names'],
        contains('Brightmore'),
      );
    });

    test('returns elven suggestions for other elf backgrounds', () {
      final result = getCharacterNameSuggestions(
        race: 'elf',
        backgroundId: 'apostate',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Elven names');
    });

    test('returns Avvar suggestions for Avvar background', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'avvar',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Avvar names');
      expect(result.first.femaleNames, contains('Astrid'));
      expect(result.first.maleNames, contains('Amund'));
      expect(
        result.first.additionalExamples['Legend-marks'],
        contains('Cabelo-de-Sol'),
      );
    });

    test('returns Antivan suggestions for Antivan Wanderer', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'antivan_wanderer',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Antivan names');
      expect(result.first.femaleNames, contains('Chiara'));
      expect(result.first.maleNames, contains('Gianni'));
    });

    test('returns Nevarran suggestions for Nevarran Adventurer', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'nevarran_adventurer',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Nevarran names');
      expect(result.first.femaleNames, contains('Cassandra'));
      expect(result.first.maleNames, contains('Matthias'));
    });

    test('returns Orlesian suggestions for Orlesian backgrounds', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'orlesian_noble',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Orlesian names');
      expect(result.first.femaleNames, contains('Violette'));
      expect(result.first.maleNames, contains('Pierre'));
      expect(result.first.additionalExamples['Surnames'], contains('Gautron'));
    });

    test('returns Tevinter suggestions for Tevinter backgrounds', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'tevinter_altus',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Tevinter names');
      expect(result.first.femaleNames, contains('Calpernia'));
      expect(result.first.maleNames, contains('Dorian'));
    });

    test('returns Free Marches suggestions for Free Marcher Burgher', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'free_marcher_burgher',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Free Marches names');
    });

    test('returns Rivaini suggestions for Rivaini Merchant', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'rivaini_merchant',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Rivaini names');
      expect(result.first.femaleNames, contains('Isabela'));
    });

    test('returns Chasind suggestions for Chasind Wildling', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'chasind_wildling',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Chasind names');
      expect(result.first.femaleNames, contains('Vanora'));
      expect(result.first.maleNames, contains('Drystan'));
    });

    test('returns Ander suggestions for Ander Survivor', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'ander_survivor',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Ander names');
      expect(result.first.femaleNames, contains('Adelheide'));
      expect(result.first.maleNames, contains('Konrad'));
    });

    test('returns Beresaad ranks for Beresaad Qunari', () {
      final result = getCharacterNameSuggestions(
        race: 'qunari',
        backgroundId: 'beresaad_qunari',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Beresaad military ranks');
      expect(result.first.additionalExamples['Examples'], contains('Karasaad'));
    });

    test('returns Tal-Vashoth names for Tal-Vashoth', () {
      final result = getCharacterNameSuggestions(
        race: 'qunari',
        backgroundId: 'tal_vashoth',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Tal-Vashoth names');
      expect(result.first.additionalExamples['Examples'], contains('Taam-kas'));
    });

    test('returns mixed suggestions for Seheron Convert', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'seheron_convert',
      );

      expect(result.map((group) => group.title).toList(), [
        'Tevinter names',
        'Tal-Vashoth names',
      ]);
    });

    test('returns fallback suggestions for an unknown human background', () {
      final result = getCharacterNameSuggestions(
        race: 'human',
        backgroundId: 'unknown_background',
      );

      expect(result.map((group) => group.title).toList(), [
        'Fereldenian names',
        'Free Marches names',
      ]);
    });

    test('returns no suggestions for an unknown race', () {
      final result = getCharacterNameSuggestions(
        race: 'unknown',
        backgroundId: 'unknown_background',
      );

      expect(result, isEmpty);
    });

    test('returns the same dwarf suggestions regardless of background', () {
      final first = getCharacterNameSuggestions(
        race: 'dwarf',
        backgroundId: 'surface_dwarf',
      );

      final second = getCharacterNameSuggestions(
        race: 'dwarf',
        backgroundId: 'high_born_dwarf',
      );

      expect(first.first.femaleNames, second.first.femaleNames);
      expect(first.first.maleNames, second.first.maleNames);
    });
  });
}
