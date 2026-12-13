//test/services/character_file_service_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/services/character_json_codec.dart';

import 'fake_character_file_storage.dart';

void main() {
  const codec = CharacterJsonCodec();

  late FakeCharacterFileStorage storage;
  late CharacterFileService service;

  setUp(() {
    storage = FakeCharacterFileStorage();
    service = CharacterFileService(storage: storage);
  });

  group('CharacterFileService.fileNameFor', () {
    test('names the file after the character', () {
      final character = Character(info: const CharacterInfo(name: 'Merrill'));

      expect(CharacterFileService.fileNameFor(character), 'Merrill.json');
    });

    test('names a character without a name "character"', () {
      expect(CharacterFileService.fileNameFor(Character()), 'character.json');
    });

    test('replaces characters a file name cannot hold', () {
      final character = Character(info: const CharacterInfo(name: 'A/B: "C"?'));

      expect(CharacterFileService.fileNameFor(character), 'A_B_ _C__.json');
    });
  });

  group('CharacterFileService.export', () {
    test('saves the character file under its name', () async {
      final character = Character(info: const CharacterInfo(name: 'Merrill'));

      final isSaved = await service.export(character);

      expect(isSaved, isTrue);
      expect(
        codec.decodeBytes(storage.savedFiles['Merrill.json']!).id,
        character.id,
      );
    });

    test('reports a cancelled dialog', () async {
      storage.savesFiles = false;

      expect(await service.export(Character()), isFalse);
      expect(storage.savedFiles, isEmpty);
    });
  });

  group('CharacterFileService.import', () {
    test('reads the character from the picked file with a new id', () async {
      final character = Character(info: const CharacterInfo(name: 'Merrill'));
      storage.pickedBytes = codec.encodeBytes(character);

      final imported = await service.import();

      expect(imported?.info.name, 'Merrill');
      expect(imported?.id, isNot(character.id));
    });

    test('returns null when the dialog is cancelled', () async {
      expect(await service.import(), isNull);
    });

    test('rejects a file that is not a character file', () async {
      storage.pickedBytes = Uint8List.fromList(utf8.encode('{"a": 1}'));

      expect(service.import(), throwsFormatException);
    });
  });
}
