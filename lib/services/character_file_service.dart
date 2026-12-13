//lib/services/character_file_service.dart

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/services/character_json_codec.dart';

/// Where the bytes of an export file go and where an import file comes
/// from. Tests replace it so no system dialog opens.
abstract class CharacterFileStorage {
  /// Lets the player save [bytes] as [fileName]. On the web the browser
  /// downloads the file. Returns false when the player cancels.
  Future<bool> save({required String fileName, required Uint8List bytes});

  /// Lets the player pick a file and returns its bytes, or null when the
  /// player cancels.
  Future<Uint8List?> pick();
}

/// System dialogs of file_picker, on every platform.
class FilePickerCharacterFileStorage implements CharacterFileStorage {
  const FilePickerCharacterFileStorage();

  static const _extensions = [CharacterJsonCodec.fileExtension];

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
      darwinOptions: const DarwinOptions(saveExtensions: _extensions),
      windowsOptions: const WindowsOptions(saveExtensions: _extensions),
      linuxOptions: const LinuxOptions(saveExtensions: _extensions),
    );

    return uri != null;
  }

  @override
  Future<Uint8List?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _extensions,
    );

    return file?.readAsBytes();
  }
}

/// Exports a character to a file and imports one back.
class CharacterFileService {
  final CharacterFileStorage storage;
  final CharacterJsonCodec codec;

  const CharacterFileService({
    this.storage = const FilePickerCharacterFileStorage(),
    this.codec = const CharacterJsonCodec(),
  });

  // Characters a file name cannot hold on some systems.
  static final _unsafeFileNameCharacters = RegExp(r'[\\/:*?"<>|\x00-\x1F]');

  /// The suggested name of the export file: the character name, or
  /// "character" for a character without one.
  static String fileNameFor(Character character) {
    final name = character.info.name
        .replaceAll(_unsafeFileNameCharacters, '_')
        .trim();

    return '${name.isEmpty ? 'character' : name}.'
        '${CharacterJsonCodec.fileExtension}';
  }

  /// Saves [character] to a file the player chooses. Returns false when
  /// the player cancels.
  Future<bool> export(Character character) {
    return storage.save(
      fileName: fileNameFor(character),
      bytes: codec.encodeBytes(character),
    );
  }

  /// Reads a character from a file the player picks. Returns null when the
  /// player cancels and throws a [FormatException] when the file is not a
  /// character file.
  ///
  /// The character gets a new id, so importing a file never replaces a
  /// character the player already has.
  Future<Character?> import() async {
    final bytes = await storage.pick();

    if (bytes == null) return null;

    final character = codec.decodeBytes(bytes);

    return character.copyWith(id: const Uuid().v4());
  }
}
