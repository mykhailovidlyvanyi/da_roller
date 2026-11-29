//test/models/character/character_info_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_info.dart';

void main() {
  group('CharacterInfo', () {
    test('has empty race by default', () {
      const characterInfo = CharacterInfo();

      expect(characterInfo.race, '');
    });

    test('copyWith updates race', () {
      const characterInfo = CharacterInfo();

      final updatedInfo = characterInfo.copyWith(race: 'Elf');

      expect(updatedInfo.race, 'Elf');
      expect(characterInfo.race, '');
    });

    test('copyWith preserves race when not provided', () {
      const characterInfo = CharacterInfo(race: 'Dwarf');

      final updatedInfo = characterInfo.copyWith(name: 'Test Character');

      expect(updatedInfo.race, 'Dwarf');
      expect(updatedInfo.name, 'Test Character');
    });

    test('stores goals and relationships as text fields', () {
      const characterInfo = CharacterInfo(
        goals: 'Find my family',
        relationships: 'Childhood friend',
      );

      expect(characterInfo.goals, 'Find my family');
      expect(characterInfo.relationships, 'Childhood friend');
    });

    test('copyWith preserves goals and relationships when updating race', () {
      const characterInfo = CharacterInfo(
        goals: 'Find my family',
        relationships: 'Childhood friend',
      );

      final updatedInfo = characterInfo.copyWith(race: 'Qunari');

      expect(updatedInfo.race, 'Qunari');
      expect(updatedInfo.goals, 'Find my family');
      expect(updatedInfo.relationships, 'Childhood friend');
    });
  });
}
