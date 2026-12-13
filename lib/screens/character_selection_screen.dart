//lib/screens/character_selection_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/character/home_county.dart';

import 'package:da_roller/screens/character_creation_screen.dart';

import 'package:da_roller/screens/game_screen.dart';

import 'package:da_roller/widgets/settings/language_menu_button.dart';

class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({super.key});

  @override
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> {
  static const _attributeNames = [
    'COMMUNICATION',
    'CONSTITUTION',
    'CUNNING',
    'DEXTERITY',
    'MAGIC',
    'PERCEPTION',
    'STRENGTH',
    'WILLPOWER',
  ];

  late final List<Character> _characters;

  @override
  void initState() {
    super.initState();

    _characters = [
      Character(
        status: CharacterStatus.completed,
        level: 1,
        info: const CharacterInfo(name: 'Character 1'),
      ),
      // A draft with every attribute rolled at the highest value (18 on 3d6)
      // that opens on the Race step.
      Character(
        creationStep: CharacterCreationStep.race,
        info: const CharacterInfo(name: 'all4'),
        attributes: [
          for (final name in _attributeNames)
            CharacterAttribute(name: name, baseValue: 4),
        ],
      ),
      // A male Elf Apostate Mage with the highest attributes, starting
      // Health and Mana, that opens on the step after the Class step: the
      // Grimoire, with no spells chosen yet.
      Character(
        creationStep: CharacterCreationStep.grimoire,
        info: const CharacterInfo(
          name: 'all4-elf-male-ferelden-apostate-self_discipline-elven-bows-mage-30hp-20mp-knowledge',
          race: 'elf',
          gender: 'male',
          backgroundId: 'apostate',
          homeCounty: HomeCounty.ferelden,
          backgroundBonusAttribute: 'Willpower +1',
          backgroundBonusFocus: 'willpower_self_discipline',
          backgroundBonusLanguages: ['trade_tongue'],
          characterClassId: 'mage',
        ),
        attributes: [
          for (final name in _attributeNames)
            if (name == 'WILLPOWER')
              CharacterAttribute(
                name: name,
                baseValue: 4,
                bonuses: const {'background': 1},
                focuses: const [
                  CharacterFocusAssignment(
                    focusId: 'willpower_self_discipline',
                    source: CharacterFocusSource(
                      type: CharacterFocusSourceType.background,
                      id: 'apostate',
                    ),
                  ),
                ],
              )
            else
              CharacterAttribute(name: name, baseValue: 4),
        ],
        rollBackgroundBonuses: [
          CharacterRollBackgroundBonus.language(
            language: 'elven',
            diceResults: [1, 2],
          ),
          CharacterRollBackgroundBonus.weaponProficiency(
            weaponGroup: WeaponGroup.bows,
            diceResults: [6, 6],
          ),
        ],
        weaponProficiencies: const [
          WeaponGroup.brawling,
          WeaponGroup.staves,
          WeaponGroup.bows,
        ],
        classSelection: CharacterClassSelection(
          powerSelections: const {
            'mage_initial_talent': ['knowledge'],
          },
        ),
        health: CharacterHealth.starting(
          baseHealth: 20,
          constitution: 4,
          roll: 6,
        ),
        mana: CharacterMana.starting(baseMana: 10, magic: 4, roll: 6),
        combat: CharacterCombat(
          maxHealth: 30,
          currentHealth: 30,
          maxMana: 20,
          currentMana: 20,
        ),
      ),
    ];
  }

  Future<void> _createCharacter() async {
    final character = await Navigator.of(context).push<Character>(
      MaterialPageRoute(
        builder: (_) => CharacterCreationScreen(onSaveDraft: _saveCharacter),
      ),
    );

    if (!mounted || character == null) return;

    _saveCharacter(character);
    _openCharacter(character);
  }

  Future<void> _openCharacter(Character character) async {
    if (character.status == CharacterStatus.draft) {
      await _continueCharacterCreation(character);
      return;
    }

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          character: character,
          onCharacterChanged: _updateCharacter,
          onBackToCharacters: _returnToCharacterSelection,
        ),
      ),
    );
  }

  Future<void> _continueCharacterCreation(Character draft) async {
    final character = await Navigator.of(context).push<Character>(
      MaterialPageRoute(
        builder: (_) => CharacterCreationScreen(
          character: draft,
          onSaveDraft: _saveCharacter,
        ),
      ),
    );

    if (!mounted || character == null) return;

    _saveCharacter(character);
    _openCharacter(character);
  }

  // Adds a new character to the list or replaces the one with the same id.
  void _saveCharacter(Character character) {
    final index = _characters.indexWhere((item) => item.id == character.id);

    setState(() {
      if (index == -1) {
        _characters.add(character);
      } else {
        _characters[index] = character;
      }
    });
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
            GameScreen(onBackToCharacters: _returnToCharacterSelection),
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
      backgroundColor: AppColors.background,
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
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _characters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final character = _characters[index];

                              return Card(
                                color: AppColors.surface,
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
                                  subtitle: Text(
                                    character.status == CharacterStatus.draft
                                        ? l10n.continueCharacterCreation
                                        : l10n.openCharacterSheet,
                                  ),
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
