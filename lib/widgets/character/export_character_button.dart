//lib/widgets/character/export_character_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/services/character_file_service.dart';

/// Saves the character to a file: the player chooses where, the browser
/// downloads it on the web. The file can be imported back on the character
/// creation screen.
class ExportCharacterButton extends StatelessWidget {
  final Character character;
  final CharacterFileService fileService;

  const ExportCharacterButton({
    super.key,
    required this.character,
    this.fileService = const CharacterFileService(),
  });

  Future<void> _export(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;

    String message;

    try {
      final isSaved = await fileService.export(character);

      // Cancelling the dialog needs no message.
      if (!isSaved) return;

      message = l10n.characterExported;
    } catch (error) {
      message = l10n.characterExportFailed(error.toString());
    }

    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => _export(context),
      icon: const Icon(Icons.download),
      tooltip: context.l10n.exportCharacter,
    );
  }
}
