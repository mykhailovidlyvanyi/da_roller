//lib/screens/character_selection_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';

import 'package:da_roller/screens/character_creation_screen.dart';

import 'package:da_roller/screens/dice_screen.dart';

import 'package:da_roller/widgets/settings/language_menu_button.dart';

class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({super.key});

  @override
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> {
  late final List<Character> _characters;

  @override
  void initState() {
    super.initState();

    _characters = [Character(info: const CharacterInfo(name: 'Character 1'))];
  }

  Future<void> _createCharacter() async {
    final character = await Navigator.of(context).push<Character>(
      MaterialPageRoute(builder: (_) => const CharacterCreationScreen()),
    );

    if (!mounted || character == null) return;

    setState(() {
      _characters.add(character);
    });

    _openCharacter(character);
  }

  Future<void> _openCharacter(Character character) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DiceScreen(
          character: character,
          onCharacterChanged: _updateCharacter,
          onBackToCharacters: _returnToCharacterSelection,
        ),
      ),
    );
  }

  void _updateCharacter(Character updatedCharacter) {
    final index = _characters.indexWhere(
      (character) => character.id == updatedCharacter.id,
    );

    if (index == -1) return;

    setState(() {
      _characters[index] = updatedCharacter;
    });
  }

  void _openDiceRoller() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DiceScreen(onBackToCharacters: _returnToCharacterSelection),
      ),
    );
  }

  void _returnToCharacterSelection() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.myCharacters,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const LanguageMenuButton(),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _characters.isEmpty
                        ? Center(
                            child: Text(
                              l10n.noCharactersYet,
                              style: const TextStyle(color: Colors.white54),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _characters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final character = _characters[index];

                              return Card(
                                color: const Color(0xFF252525),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: CircleAvatar(
                                    radius: 26,
                                    backgroundImage:
                                        character.info.avatarBytes != null
                                        ? MemoryImage(
                                            character.info.avatarBytes!,
                                          )
                                        : null,
                                    child: character.info.avatarBytes == null
                                        ? const Icon(Icons.person)
                                        : null,
                                  ),
                                  title: Text(
                                    character.info.name.isEmpty
                                        ? l10n.unnamedCharacter
                                        : character.info.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(l10n.openCharacterSheet),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => _openCharacter(character),
                                ),
                              );
                            },
                          ),
                  ),
                  FilledButton.icon(
                    onPressed: _createCharacter,
                    icon: const Icon(Icons.person_add),
                    label: Text(l10n.createNewCharacter),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _openDiceRoller,
                    icon: const Icon(Icons.casino),
                    label: Text(l10n.openDiceRoller),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
