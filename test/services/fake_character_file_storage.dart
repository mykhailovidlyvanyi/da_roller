//test/services/fake_character_file_storage.dart

import 'dart:typed_data';

import 'package:da_roller/services/character_file_service.dart';

/// Keeps saved files in memory and returns [pickedBytes] on pick.
class FakeCharacterFileStorage implements CharacterFileStorage {
  final Map<String, Uint8List> savedFiles = {};

  // What pick returns: null as a cancelled dialog.
  Uint8List? pickedBytes;

  // False makes save behave like a cancelled dialog.
  bool savesFiles = true;

  // Thrown by save, as a failed write.
  Object? saveError;

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final error = saveError;
    if (error != null) throw error;

    if (!savesFiles) return false;

    savedFiles[fileName] = bytes;
    return true;
  }

  @override
  Future<Uint8List?> pick() async => pickedBytes;
}
