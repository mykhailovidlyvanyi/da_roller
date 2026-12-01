//test/data/character_name_suggestions_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/character_name_suggestions.dart';

void main() {
  group('getCharacterNameSuggestions', () {
    test('returns dwarf suggestions for dwarf backgrounds', () {
      final result = getCharacterNameSuggestions(
        race: 'Dwarf',
        background: 'Low-Caste Dwarf',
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

    test('returns Fereldenian suggestions for Urban Elf', () {
      final result = getCharacterNameSuggestions(
        race: 'Elf',
        background: 'Urban Elf',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Fereldenian names');
      expect(result.first.femaleNames, contains('Anora'));
      expect(result.first.maleNames, contains('Alistair'));
    });

    test('returns elven suggestions with clan names for Valeano Elf', () {
      final result = getCharacterNameSuggestions(
        race: 'Elf',
        background: 'Valeano Elf',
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
        race: 'Elf',
        background: 'Apostate',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Elven names');
    });

    test('returns Avvar suggestions for Avvar background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Avvar',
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

    test('returns Antivan suggestions for Antivan background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Wanderer Antivanus',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Antivan names');
      expect(result.first.femaleNames, contains('Chiara'));
      expect(result.first.maleNames, contains('Gianni'));
    });

    test('returns Nevarran suggestions for Nevarran background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Nevarran Adventurer',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Nevarran names');
      expect(result.first.femaleNames, contains('Cassandra'));
      expect(result.first.maleNames, contains('Matthias'));
    });

    test('returns Orlesian suggestions for Orlesian backgrounds', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Noble Orlesian',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Orlesian names');
      expect(result.first.femaleNames, contains('Violette'));
      expect(result.first.maleNames, contains('Pierre'));
      expect(result.first.additionalExamples['Surnames'], contains('Gautron'));
    });

    test('returns Tevinter suggestions for Tevinter backgrounds', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Tevinter, Altus',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Tevinter names');
      expect(result.first.femaleNames, contains('Calpernia'));
      expect(result.first.maleNames, contains('Dorian'));
    });

    test('returns Free Marches suggestions for Free Marches background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Bourgeois of Free Plains',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Free Marches names');
    });

    test('returns Rivaini suggestions for Rivaini background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Rivaini Merchant',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Rivaini names');
      expect(result.first.femaleNames, contains('Isabela'));
    });

    test('returns Chasind suggestions for Chasind background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Wild chasind',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Chasind names');
      expect(result.first.femaleNames, contains('Vanora'));
      expect(result.first.maleNames, contains('Drystan'));
    });

    test('returns Ander suggestions for Ander background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Survivor ander',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Ander names');
      expect(result.first.femaleNames, contains('Adelheide'));
      expect(result.first.maleNames, contains('Konrad'));
    });

    test('returns Beresaad ranks for Beresaad Qunari', () {
      final result = getCharacterNameSuggestions(
        race: 'Qunari',
        background: 'Beresaad Qunari',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Beresaad military ranks');
      expect(result.first.additionalExamples['Examples'], contains('Karasaad'));
    });

    test('returns Tal-Vashoth names for Tal-Vashoth', () {
      final result = getCharacterNameSuggestions(
        race: 'Qunari',
        background: 'Tal-Vashoth',
      );

      expect(result, hasLength(1));
      expect(result.first.title, 'Tal-Vashoth names');
      expect(result.first.additionalExamples['Examples'], contains('Taam-kas'));
    });

    test('returns mixed suggestions for Converted Seheron', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Converted Seheron',
      );

      expect(result.map((group) => group.title).toList(), [
        'Tevinter names',
        'Tal-Vashoth names',
      ]);
    });

    test('returns fallback suggestions for an unknown human background', () {
      final result = getCharacterNameSuggestions(
        race: 'Human',
        background: 'Unknown background',
      );

      expect(result.map((group) => group.title).toList(), [
        'Fereldenian names',
        'Free Marches names',
      ]);
    });

    test('returns no suggestions for an unknown race', () {
      final result = getCharacterNameSuggestions(
        race: 'Unknown',
        background: 'Unknown background',
      );

      expect(result, isEmpty);
    });

    test('returns the same dwarf suggestions regardless of background', () {
      final first = getCharacterNameSuggestions(
        race: 'Dwarf',
        background: 'Surface Dwarf',
      );

      final second = getCharacterNameSuggestions(
        race: 'Dwarf',
        background: 'High-Caste Dwarf',
      );

      expect(first.first.femaleNames, second.first.femaleNames);
      expect(first.first.maleNames, second.first.maleNames);
    });
  });
}
