//lib/screens/character_creation_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/widgets/character/export_character_button.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

class CharacterCreationScreen extends StatefulWidget {
  // A draft to continue. A new character is created when it is null.
  final Character? character;

  // Called when the player saves the current state as a draft, so the
  // caller can keep it. Without it the screen has no draft saving.
  final ValueChanged<Character>? onSaveDraft;

  // Exports the character to a file and imports one from a file.
  final CharacterFileService fileService;

  const CharacterCreationScreen({
    super.key,
    this.character,
    this.onSaveDraft,
    this.fileService = const CharacterFileService(),
  });

  @override
  State<CharacterCreationScreen> createState() =>
      _CharacterCreationScreenState();
}

// The choice of the dialog shown when leaving with unsaved changes.
enum _LeaveChoice { save, discard }

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  late Character _character;

  // True when the character has changes that are not saved as a draft.
  bool _hasUnsavedChanges = false;

  // True from a Save as Draft tap until the next change.
  bool _isDraftJustSaved = false;

  bool get _canSaveDraft => widget.onSaveDraft != null;

  @override
  void initState() {
    super.initState();
    _character = widget.character ?? Character();
  }

  void _saveDraft() {
    widget.onSaveDraft?.call(_character);

    setState(() {
      _hasUnsavedChanges = false;
      _isDraftJustSaved = true;
    });
  }

  // Offers to save the unsaved changes as a draft. Returns false when the
  // player closes the dialog without a choice, to stay on this screen.
  Future<bool> _offerToSaveDraft() async {
    final l10n = context.l10n;

    final choice = await showDialog<_LeaveChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.saveDraftDialogTitle),
        content: Text(l10n.saveDraftDialogMessage),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_LeaveChoice.discard),
            child: Text(l10n.dontSaveDraft),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(_LeaveChoice.save),
            child: Text(l10n.saveDraft),
          ),
        ],
      ),
    );

    if (!mounted || choice == null) return false;

    if (choice == _LeaveChoice.save) _saveDraft();

    return true;
  }

  Future<void> _confirmLeave() async {
    if (!await _offerToSaveDraft() || !mounted) return;

    Navigator.of(context).pop();
  }

  // Loads a character from a file and leaves the screen with it, as with
  // a completed creation: the caller keeps it and opens it, a draft on its
  // creation step.
  Future<void> _importCharacter() async {
    final Character? character;

    try {
      character = await widget.fileService.import();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.characterImportFailed)),
      );
      return;
    }

    if (!mounted || character == null) return;

    // The imported character replaces the one on this screen.
    if (_canSaveDraft && _hasUnsavedChanges && !await _offerToSaveDraft()) {
      return;
    }

    if (!mounted) return;

    Navigator.of(context).pop(character);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Character>(
      canPop: !_canSaveDraft || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;

        _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.createCharacter),
          actions: [
            IconButton(
              onPressed: _importCharacter,
              icon: const Icon(Icons.upload_file),
              tooltip: context.l10n.importCharacter,
            ),
            ExportCharacterButton(
              character: _character,
              fileService: widget.fileService,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CharacterCreationWizard(
              character: _character,
              onCharacterChanged: (character) {
                setState(() {
                  _character = character;
                  _hasUnsavedChanges = true;
                  _isDraftJustSaved = false;
                });
              },
              onSaveDraft: _canSaveDraft ? _saveDraft : null,
              isDraftSaved: _isDraftJustSaved,
              onCompleted: (character) {
                Navigator.of(context).pop(character);
              },
            ),
          ),
        ),
      ),
    );
  }
}
