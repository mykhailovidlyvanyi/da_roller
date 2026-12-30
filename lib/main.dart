//lib/main.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/device_target_controller.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/app_languages.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/dm_screen.dart';

void main() {
  runApp(const DiceRollerApp());
}

class DiceRollerApp extends StatefulWidget {
  // Tests pass their own controller; the app creates one otherwise.
  final UserPreferencesController? preferences;

  const DiceRollerApp({super.key, this.preferences});

  @override
  State<DiceRollerApp> createState() => _DiceRollerAppState();
}

class _DiceRollerAppState extends State<DiceRollerApp> {
  late final UserPreferencesController _preferences;
  late final bool _ownsPreferences;

  // The game master's NPCs, kept while the app runs: leaving the game master
  // screen does not lose them.
  final _npcRoster = NpcRosterController();

  // One battle map for the heroes and the game master of this device, kept
  // while the app runs.
  final _battleMap = BattleMapController();

  // One feed of rolls for the heroes and the game master of this device, so
  // the game master sees the rolls of the heroes, and a hero those made
  // against them.
  final _rollHistory = RollHistoryController();

  // The table this device sits at, for the heroes and the game master alike.
  // The battle map is the one of the table while it does.
  late final _gameTable = GameTableController(
    rollHistory: _rollHistory,
    battleMap: _battleMap,
    targetTests: _targetTests,
  );

  // What the others at the table do to the heroes and the NPCs of this device.
  late final DeviceTargetController _deviceTargets;

  // The turns of the heroes and the NPCs of this device in the fight on the map.
  late final EncounterTurnsController _turns;

  // What their spells do to the tokens on the map.
  late final SpellEffectsController _spellEffects;

  // What becomes of their casts after the roll.
  late final SpellCastsController _spellCasts;

  // What the deaths on the map set off.
  late final SpellDeathsController _spellDeaths;

  // The phone may have slept, and missed what the table did.
  late final AppLifecycleListener _lifecycle;

  // The tests the heroes and the NPCs of this device and of its table make
  // against each other.
  late final _targetTests = TargetTestsController(isHere: _isHere);

  // The heroes of this device, for the attacks of the NPCs on them.
  final _heroes = DeviceHeroes();

  bool _isHere(TestParty party) {
    if (party.characterId case final id?) return _heroes.byId(id) != null;

    final token = _battleMap.map.tokenById(party.tokenId);
    return token != null && _npcRoster.npcById(token.sourceId) != null;
  }

  @override
  void initState() {
    super.initState();

    _ownsPreferences = widget.preferences == null;
    _preferences = widget.preferences ?? UserPreferencesController();
    _preferences.load();
    // First of those who follow the map: the others find the effects on the sheets
    // as they are in the new turn.
    _spellEffects = SpellEffectsController(
      battleMap: _battleMap,
      npcs: _npcRoster,
      heroes: _heroes,
      tests: _targetTests,
    );
    // Before the turns: a cast nobody has answered for ends with its turn.
    _spellCasts = SpellCastsController(
      battleMap: _battleMap,
      npcs: _npcRoster,
      heroes: _heroes,
      tests: _targetTests,
      spellEffects: _spellEffects,
      rollHistory: _rollHistory,
      gameTable: _gameTable,
    );
    _deviceTargets = DeviceTargetController(
      battleMap: _battleMap,
      npcs: _npcRoster,
      heroById: _heroes.byId,
      tests: _targetTests,
      rollHistory: _rollHistory,
      gameTable: _gameTable,
    );
    _spellDeaths = SpellDeathsController(
      battleMap: _battleMap,
      npcs: _npcRoster,
      heroes: _heroes,
      tests: _targetTests,
    );
    _turns = EncounterTurnsController(
      battleMap: _battleMap,
      npcs: _npcRoster,
      heroes: _heroes,
      tests: _targetTests,
      rollHistory: _rollHistory,
      casts: _spellCasts,
      deaths: _spellDeaths,
    );
    _lifecycle = AppLifecycleListener(onShow: _gameTable.refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _deviceTargets.dispose();
    _turns.dispose();
    _spellDeaths.dispose();
    _spellCasts.dispose();
    _spellEffects.dispose();
    _gameTable.dispose();
    _npcRoster.dispose();
    _battleMap.dispose();
    _rollHistory.dispose();
    _targetTests.dispose();
    if (_ownsPreferences) _preferences.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UserPreferencesScope(
      controller: _preferences,
      child: ListenableBuilder(
        listenable: _preferences,
        builder: (context, _) {
          return MaterialApp(
            onGenerateTitle: (context) => context.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.background,
            ),
            // Null follows the device language.
            locale: _preferences.locale,
            supportedLocales: appSupportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: CharacterSelectionScreen(
              battleMap: _battleMap,
              npcs: _npcRoster,
              rollHistory: _rollHistory,
              gameTable: _gameTable,
              targetTests: _targetTests,
              heroes: _heroes,
              turns: _turns,
              spellEffects: _spellEffects,
              spellCasts: _spellCasts,
            ),
            // Opened by the hidden button of the character selection screen, or
            // by its address: "#/dm" on the web.
            routes: {
              DmScreen.routeName: (_) => DmScreen(
                roster: _npcRoster,
                battleMap: _battleMap,
                rollHistory: _rollHistory,
                gameTable: _gameTable,
                targetTests: _targetTests,
                heroById: _heroes.byId,
                turns: _turns,
                spellEffects: _spellEffects,
                spellCasts: _spellCasts,
                spellDeaths: _spellDeaths,
              ),
            },
          );
        },
      ),
    );
  }
}
