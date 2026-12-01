//test/models/character/character_test.dart

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';

void main() {
  group('Character', () {
    test('has correct default values', () {
      final character = Character();

      expect(character.id, isNotEmpty);
      expect(character.status, CharacterStatus.draft);
      expect(character.creationStepId, isNull);
      expect(character.info, isA<CharacterInfo>());
      expect(character.attributes, hasLength(8));
    });

    test('creates character with custom creation step', () {
      final character = Character(creationStepId: 'attributes');

      expect(character.creationStepId, 'attributes');
      expect(character.status, CharacterStatus.draft);
    });

    test('copyWith updates creation step', () {
      final character = Character(creationStepId: 'attributes');

      final updatedCharacter = character.copyWith(creationStepId: 'race');

      expect(updatedCharacter.creationStepId, 'race');
      expect(character.creationStepId, 'attributes');
    });

    test('copyWith preserves creation step when not provided', () {
      final character = Character(creationStepId: 'race');

      final updatedCharacter = character.copyWith(
        info: const CharacterInfo(name: 'Test Character'),
      );

      expect(updatedCharacter.creationStepId, 'race');
      expect(updatedCharacter.info.name, 'Test Character');
    });

    test('copyWith updates status to completed', () {
      final character = Character(creationStepId: 'equipment');

      final completedCharacter = character.copyWith(
        status: CharacterStatus.completed,
        clearCreationStepId: true,
      );

      expect(completedCharacter.status, CharacterStatus.completed);
      expect(completedCharacter.creationStepId, isNull);

      expect(character.status, CharacterStatus.draft);
      expect(character.creationStepId, 'equipment');
    });

    test('copyWith preserves status when not provided', () {
      final character = Character(status: CharacterStatus.completed);

      final updatedCharacter = character.copyWith(creationStepId: 'attributes');

      expect(updatedCharacter.status, CharacterStatus.completed);
      expect(updatedCharacter.creationStepId, 'attributes');
    });

    test('copyWith preserves character ID', () {
      final character = Character();

      final updatedCharacter = character.copyWith(creationStepId: 'race');

      expect(updatedCharacter.id, character.id);
    });

    test('clearCreationStepId clears an existing step', () {
      final character = Character(creationStepId: 'class');

      final updatedCharacter = character.copyWith(clearCreationStepId: true);

      expect(updatedCharacter.creationStepId, isNull);
    });

    test('preserves avatar when character is completed', () {
      final avatarBytes = Uint8List.fromList([1, 2, 3]);

      final character = Character(
        info: CharacterInfo(name: 'Test Character', avatarBytes: avatarBytes),
      );

      final completedCharacter = character.copyWith(
        status: CharacterStatus.completed,
        clearCreationStepId: true,
      );

      expect(completedCharacter.status, CharacterStatus.completed);
      expect(completedCharacter.info.avatarBytes, avatarBytes);
      expect(character.info.avatarBytes, avatarBytes);
    });
  });
}
