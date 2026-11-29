//lib/screens/character_creation_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

class CharacterCreationScreen extends StatelessWidget {
  const CharacterCreationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Character')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CharacterCreationWizard(
            character: Character(),
            onCompleted: (character) {
              Navigator.of(context).pop(character);
            },
          ),
        ),
      ),
    );
  }
}
