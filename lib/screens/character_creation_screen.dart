//lib/screens/character_creation_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() =>
      _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  late Character _character;

  @override
  void initState() {
    super.initState();
    _character = Character();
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
