//lib/screens/character_selection_screen.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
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
import 'package:da_roller/screens/dm_screen.dart';

import 'package:da_roller/screens/game_screen.dart';

import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/services/healing_service.dart';
import 'package:da_roller/services/mana_service.dart';
import 'package:da_roller/services/hero_damage_service.dart';
import 'package:da_roller/models/table/target_test_event.dart';

import 'package:da_roller/widgets/settings/language_menu_button.dart';

class CharacterSelectionScreen extends StatefulWidget {
  // Imports a character from a file.
  final CharacterFileService fileService;

  // The battle map this device shares. Without it there is no button to it.
  final BattleMapController? battleMap;

  // The NPCs of the game master of this device, see GameScreen.npcs.
  final NpcRosterController? npcs;

  // Rolls of every character of this device, shared with the game master's
  // screen. The screen keeps its own when none is given.
  final RollHistoryController? rollHistory;

  // The table of players this device sits at, shared with the game master's
  // screen. The screen keeps its own when none is given.
  final GameTableController? gameTable;

  // The tests between the heroes at the table, see GameScreen.targetTests. The
  // damage other heroes deal to the heroes of this device comes from it and
  // is taken off their sheets here.
  final TargetTestsController? targetTests;

  // Lets the screen of the game master find the heroes of this device.
  final DeviceHeroes? heroes;

  // Keeps the turns of the heroes in step with the fight on the battle map.
  final EncounterTurnsController? turns;

  // Puts what the heroes cast on the battle map.
  final SpellEffectsController? spellEffects;

  // See GameScreen.spellCasts.
  final SpellCastsController? spellCasts;

  const CharacterSelectionScreen({
    super.key,
    this.battleMap,
    this.npcs,
    this.rollHistory,
    this.gameTable,
    this.targetTests,
    this.heroes,
    this.turns,
    this.spellEffects,
    this.spellCasts,
    this.fileService = const CharacterFileService(),
  });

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

  // Rolls of every character, kept while the app runs.
  late final _rollHistory = widget.rollHistory ?? RollHistoryController();

  // The table of players this device sits at, kept while the app runs.
  late final _gameTable =
      widget.gameTable ??
      GameTableController(
        rollHistory: _rollHistory,
        battleMap: widget.battleMap,
      );

  StreamSubscription<DamageDealt>? _damageSubscription;
  StreamSubscription<HealthGiven>? _healthSubscription;
  StreamSubscription<KnockedDown>? _knockSubscription;
  StreamSubscription<ManaChanged>? _manaSubscription;

  // What the damage dealt to the heroes of this device took, by its id, so a
  // reroll of it can replace it.
  final Map<String, HeroHit> _heroHits = {};

  // The same for the Health given to them.
  final Map<String, Healing> _heroHealings = {};

  // The same for the changes of their Mana.
  final Map<String, ManaTook> _heroMana = {};

  // What the heroes rolled this turn, by their ids: an attack may wait for its
  // answer while their sheet is closed.
  final Map<String, TurnRolls> _turnRolls = {};

  @override
  void dispose() {
    widget.heroes
      ?..source = null
      ..everyone = null
      ..onChanged = null
      ..turnRolls = null;
    unawaited(_damageSubscription?.cancel());
    unawaited(_healthSubscription?.cancel());
    unawaited(_knockSubscription?.cancel());
    unawaited(_manaSubscription?.cancel());
    if (widget.gameTable == null) _gameTable.dispose();
    if (widget.rollHistory == null) _rollHistory.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    widget.heroes
      ?..source = _characterById
      ..everyone = (() => [..._characters])
      ..onChanged = _updateCharacter
      ..turnRolls = _turnRollsOf;
    _damageSubscription = widget.targetTests?.damageDealt.listen(_takeDamage);
    _healthSubscription = widget.targetTests?.healthGiven.listen(_takeHealth);
    _knockSubscription = widget.targetTests?.knockedDown.listen(_fall);
    _manaSubscription = widget.targetTests?.manaChanged.listen(_takeMana);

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
          CharacterWeaponProficiency(
            group: WeaponGroup.brawling,
            source: CharacterWeaponProficiencySource(
              type: CharacterWeaponProficiencySourceType.characterClass,
              id: 'mage',
            ),
          ),
          CharacterWeaponProficiency(
            group: WeaponGroup.staves,
            source: CharacterWeaponProficiencySource(
              type: CharacterWeaponProficiencySourceType.characterClass,
              id: 'mage',
            ),
          ),
          // The second Background roll.
          CharacterWeaponProficiency(
            group: WeaponGroup.bows,
            source: CharacterWeaponProficiencySource(
              type: CharacterWeaponProficiencySourceType.backgroundRoll,
              id: 'background_roll_2',
            ),
          ),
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

  // Loads a character from a file, adds it to the list and opens it, a
  // draft on its creation step.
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
          rollHistory: _rollHistory,
          gameTable: _gameTable,
          battleMap: widget.battleMap,
          npcs: widget.npcs,
          heroById: _characterById,
          targetTests: widget.targetTests,
          turnRolls: _turnRollsOf(character.id),
          turns: widget.turns,
          spellEffects: widget.spellEffects,
          spellCasts: widget.spellCasts,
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

  TurnRolls _turnRollsOf(String id) =>
      _turnRolls.putIfAbsent(id, TurnRolls.new);

  Character? _characterById(String id) {
    final index = _characters.indexWhere((character) => character.id == id);
    if (index < 0) return null;

    // One that has just come to this device may be on the battle map already.
    return _characters[index] = _prepared(_characters[index]);
  }

  Character _prepared(Character character) =>
      widget.heroes?.prepare?.call(character) ?? character;

  void _updateCharacter(Character updatedCharacter) {
    final index = _characters.indexWhere(
      (character) => character.id == updatedCharacter.id,
    );

    if (index == -1) return;

    setState(() {
      _characters[index] = _prepared(updatedCharacter);
    });
    widget.heroes?.onKept?.call(_characters[index]);
  }

  // Damage another hero dealt to one of this device. Damage to a hero of
  // another device is theirs to take.
  void _takeDamage(DamageDealt event) {
    final characterId = event.target.characterId;
    final hero = characterId == null ? null : _characterById(characterId);
    if (hero == null) return;

    final replaced = _heroHits[event.replacesId];
    widget.turns?.addToStarts(event, replaced: replaced);
    final taken = HeroDamageService.apply(hero, event, replaced: replaced);
    _heroHits[event.id] = taken.hit;
    _updateCharacter(taken.hero);
    final hasFallen =
        taken.hit.healthLost > 0 && taken.hero.combat.currentHealth == 0;
    if (event.spellId case final spellId? when hasFallen) {
      widget.spellEffects?.heroFelled(hero.id, spellId);
    }
    _rollHistory.add(taken.note, turnId: () => event.turnId);
    widget.targetTests
      ?..giveDrained(event, taken.dealt)
      ..confirmDamage(event.id);
  }

  // The same for Health.
  void _takeHealth(HealthGiven event) {
    final characterId = event.target.characterId;
    final hero = characterId == null ? null : _characterById(characterId);
    if (hero == null) return;

    final replaced = _heroHealings[event.replacesId];
    widget.turns?.addHealthToStarts(event, replaced: replaced);
    final refusal = HealingService.refusalOf(hero, event);
    final healed = HealingService.apply(hero, event, replaced: replaced);
    if (healed != null) {
      _heroHealings[event.id] = healed.healing;
      _updateCharacter(healed.hero);
      _rollHistory.add(healed.note, turnId: () => event.turnId);
    }
    widget.targetTests?.confirmHealth(event.id, refusal: refusal);
  }

  // The same for Mana.
  void _takeMana(ManaChanged event) {
    final characterId = event.target.characterId;
    final hero = characterId == null ? null : _characterById(characterId);
    if (hero == null) return;

    final replaced = _heroMana[event.replacesId];
    widget.turns?.addManaToStarts(event, replaced: replaced);
    final taken = ManaService.apply(hero, event, replaced: replaced);
    if (taken != null) {
      _heroMana[event.id] = taken.took;
      _updateCharacter(hero.copyWith());
      _rollHistory.add(taken.note, turnId: () => event.turnId);
    }
    widget.targetTests?.confirmMana(event.id);
  }

  // The same for a fall.
  void _fall(KnockedDown event) {
    final characterId = event.target.characterId;
    final hero = characterId == null ? null : _characterById(characterId);
    if (hero == null) return;

    widget.turns?.addFallToStarts(event);
    hero.combat.fall(losesPrepared: event.losesPrepared);
    _updateCharacter(hero.copyWith());
    widget.targetTests?.confirmKnock(event.id);
  }

  void _returnToCharacterSelection() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _buildCharacterCard(Character character) {
    final l10n = context.l10n;
    final avatar = character.info.avatarBytes;

    return Card(
      color: AppColors.surface,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 26,
          backgroundImage: avatar != null ? MemoryImage(avatar) : null,
          child: avatar == null ? const Icon(Icons.person) : null,
        ),
        title: Text(
          character.info.name.isEmpty
              ? l10n.unnamedCharacter
              : character.info.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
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
  }

  // The last row of the list: a new character on the left, an imported one
  // on the right.
  Widget _buildAddCharacterRow() {
    final l10n = context.l10n;
    const padding = EdgeInsets.symmetric(vertical: 18);

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: _createCharacter,
            icon: const Icon(Icons.person_add),
            label: Text(l10n.createNewCharacter),
            style: FilledButton.styleFrom(padding: padding),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _importCharacter,
            icon: const Icon(Icons.upload_file),
            label: Text(l10n.importCharacterButton),
            style: OutlinedButton.styleFrom(padding: padding),
          ),
        ),
      ],
    );
  }

  // An invisible button in the top left corner that opens the game master
  // screen. Nothing gives it away: no ripple, pointer, tooltip or label. It
  // fits into the empty space above the title and beside the list.
  Widget _buildHiddenDmButton() {
    return GestureDetector(
      key: const ValueKey('hidden-dm-button'),
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => Navigator.of(context).pushNamed(DmScreen.routeName),
      child: const SizedBox.square(dimension: 48),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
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
                        child: ListView(
                          children: [
                            if (_characters.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: Text(
                                  l10n.noCharactersYet,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                            for (final character in _characters) ...[
                              _buildCharacterCard(character),
                              const SizedBox(height: 8),
                            ],
                            _buildAddCharacterRow(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(top: 0, left: 0, child: _buildHiddenDmButton()),
          ],
        ),
      ),
    );
  }
}
