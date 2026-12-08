//lib/screens/character_creation_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

class CharacterCreationScreen extends StatefulWidget {
  // A draft to continue. A new character is created when it is null.
  final Character? character;

  // Called when the player saves the current state as a draft, so the
  // caller can keep it. Without it the screen has no draft saving.
  final ValueChanged<Character>? onSaveDraft;

  const CharacterCreationScreen({super.key, this.character, this.onSaveDraft});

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

  Future<void> _confirmLeave() async {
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

    // Closing the dialog without a choice keeps the player on this screen.
    if (!mounted || choice == null) return;

    if (choice == _LeaveChoice.save) _saveDraft();

    Navigator.of(context).pop();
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
        appBar: AppBar(title: Text(context.l10n.createCharacter)),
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
