//lib/screens/character_creation_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

class CharacterCreationScreen extends StatefulWidget {
  // A draft to continue. A new character is created when it is null.
  final Character? character;

  // Called on every change, so the caller can keep the draft.
  final ValueChanged<Character>? onCharacterChanged;

  const CharacterCreationScreen({
    super.key,
    this.character,
    this.onCharacterChanged,
  });

  @override
  State<CharacterCreationScreen> createState() =>
      _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  late Character _character;

  @override
  void initState() {
    super.initState();
    _character = widget.character ?? Character();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.createCharacter)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CharacterCreationWizard(
            character: _character,
            onCharacterChanged: (character) {
              setState(() {
                _character = character;
              });

              widget.onCharacterChanged?.call(character);
            },
            onCompleted: (character) {
              Navigator.of(context).pop(character);
            },
          ),
        ),
      ),
    );
  }
}
