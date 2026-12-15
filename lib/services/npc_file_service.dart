//lib/services/npc_file_service.dart

import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/services/npc_json_codec.dart';

/// Exports NPCs to a file and imports them back. Uses the same file
/// dialogs as character files: on the web the browser downloads the file.
class NpcFileService {
  final CharacterFileStorage storage;
  final NpcJsonCodec codec;

  const NpcFileService({
    this.storage = const FilePickerCharacterFileStorage(),
    this.codec = const NpcJsonCodec(),
  });

  // Characters a file name cannot hold on some systems.
  static final _unsafeFileNameCharacters = RegExp(r'[\\/:*?"<>|\x00-\x1F]');

  /// The suggested name of the export file: the name of a single NPC, or
  /// "npcs" for several NPCs or one without a name.
  static String fileNameFor(List<Npc> npcs) {
    final name = npcs.length == 1
        ? npcs.single.name.replaceAll(_unsafeFileNameCharacters, '_').trim()
        : '';

    return '${name.isEmpty ? 'npcs' : name}.${NpcJsonCodec.fileExtension}';
  }

  /// Saves [npcs] to one file the game master chooses. Returns false when
  /// the dialog is cancelled.
  Future<bool> export(List<Npc> npcs) {
    return storage.save(
      fileName: fileNameFor(npcs),
      bytes: codec.encodeBytes(npcs),
    );
  }

  /// Reads the NPCs of a file the game master picks, each with a new id.
  /// Returns null when the dialog is cancelled and throws a
  /// [FormatException] when the file is not an NPC file.
  Future<List<Npc>?> import() async {
    final bytes = await storage.pick();
    if (bytes == null) return null;
    return codec.decodeBytes(bytes);
  }
}
