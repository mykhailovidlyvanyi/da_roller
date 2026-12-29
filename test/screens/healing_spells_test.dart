//test/screens/healing_spells_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';

// The spells that give Health, cast by Aria on herself and on Bran. Both are
// kept by the list of the characters of one device, as in the app.
void main() {
  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  late DeviceHeroes heroes;
  late List<int> dice;
  late String ariaId;
  late String branId;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    heroes = DeviceHeroes();
    dice = [6, 6, 6];
  });
  tearDown(() {
    map.dispose();
    history.dispose();
    tests.dispose();
  });

  Character aria() => heroes.byId(ariaId)!;
  Character bran() => heroes.byId(branId)!;
  int health(Character hero) => hero.combat.currentHealth;

  // Dice of a cast that succeeds and stays without stunts.
  const success = [6, 5, 4];

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder onMap(String name) =>
      find.descendant(of: find.byType(BattleMapBoard), matching: key(name));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> play(
    WidgetTester tester, {
    int branHealth = 10,
    bool isInEncounter = false,
  }) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          home: CharacterSelectionScreen(
            targetTests: tests,
            heroes: heroes,
            battleMap: map,
            rollHistory: history,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final [first, second, ...] = heroes.all;
    ariaId = first.id;
    branId = second.id;
    List<CharacterAttribute> attributes({int magic = 0, int body = 0}) => [
      for (final name in const [
        'COMMUNICATION',
        'CONSTITUTION',
        'CUNNING',
        'DEXTERITY',
        'MAGIC',
        'PERCEPTION',
        'STRENGTH',
        'WILLPOWER',
      ])
        CharacterAttribute(
          name: name,
          baseValue: switch (name) {
            'MAGIC' => magic,
            'CONSTITUTION' => body,
            _ => 0,
          },
        ),
    ];
    heroes
      ..update(
        first.copyWith(
          status: CharacterStatus.completed,
          info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
          attributes: attributes(magic: 4),
          spellIds: const ['heal', 'regeneration', 'drain_life', 'revival'],
          combat: CharacterCombat(
            maxHealth: 30,
            currentHealth: 10,
            maxMana: 60,
            currentMana: 60,
            isInEncounter: isInEncounter,
          ),
        ),
      )
      ..update(
        second.copyWith(
          status: CharacterStatus.completed,
          info: const CharacterInfo(name: 'Bran'),
          attributes: attributes(body: 2),
          combat: CharacterCombat(maxHealth: 30, currentHealth: branHealth),
        ),
      );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push<void>(
          MaterialPageRoute(
            builder: (_) => GameScreen(
              character: aria(),
              onCharacterChanged: heroes.update,
              onBackToCharacters: () {},
              rollHistory: history,
              battleMap: map,
              heroById: heroes.byId,
              targetTests: tests,
              diceRoller: (roll) async => dice.take(roll.diceCount).toList(),
            ),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
  }

  // On the map, with Bran as the target next to Aria.
  Future<void> playOnMap(
    WidgetTester tester, {
    int branHealth = 10,
    bool isInEncounter = false,
  }) async {
    await play(tester, branHealth: branHealth, isInEncounter: isInEncounter);
    await tap(tester, find.byTooltip('Battle map'));
    await tap(tester, find.text('Join the map'));
    final cell = map.map.tokens.single.cell;
    map
      ..perform(
        AddBattleMapToken(
          tokenId: 'bran',
          kind: BattleMapTokenKind.hero,
          sourceId: branId,
          name: 'Bran',
        ),
        by: const BattleMapActor.gameMaster(),
      )
      ..perform(
        MoveBattleMapToken(
          tokenId: 'bran',
          to: HexCell(cell.column + 1, cell.row),
        ),
        by: const BattleMapActor.gameMaster(),
      );
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Bran'));
    await tap(tester, onMap('map-actions-tab-major'));
    await tap(tester, onMap('actions-spells'));
  }

  testWidgets('Heal gives the target 1d6 for each Mana, once a cast', (
    tester,
  ) async {
    await playOnMap(tester);
    dice = success;
    await tap(tester, onMap('action-strengthen-heal'));
    await tap(tester, onMap('action-cast-heal'));
    expect(health(bran()), 10);
    expect(aria().combat.currentMana, 58);

    dice = [3, 4];
    await tap(tester, onMap('action-effect-roll-heal'));
    expect(health(bran()), 17);
    expect(health(aria()), 10);
    final note = history.entries.whereType<HealthNote>().single;
    expect((note.name, note.before, note.after), ('Bran', 10, 17));

    await tap(tester, onMap('action-effect-roll-heal'));
    expect(health(bran()), 17);
  });

  testWidgets('Heal on herself leaves the target of the map alone, and a '
      'failed cast heals nobody', (tester) async {
    await playOnMap(tester);
    dice = [1, 1, 2];
    await tap(tester, onMap('action-cast-self-heal'));
    dice = [5];
    await tap(tester, onMap('action-effect-roll-heal'));
    expect(health(aria()), 10);

    dice = success;
    await tap(tester, onMap('action-cast-self-heal'));
    dice = [5];
    await tap(tester, onMap('action-effect-roll-heal'));
    expect((health(aria()), health(bran())), (15, 10));
  });

  testWidgets('Heal without the map heals the mage, or only shows a number', (
    tester,
  ) async {
    await play(tester);
    dice = success;
    await tap(tester, key('actions-spells'));
    await tap(tester, key('action-cast-self-heal'));
    dice = [5];
    await tap(tester, key('action-effect-roll-heal'));
    expect(health(aria()), 15);

    dice = success;
    await tap(tester, key('action-cast-heal'));
    dice = [5];
    await tap(tester, key('action-effect-roll-heal'));
    expect((health(aria()), health(bran())), (15, 10));
  });

  testWidgets('Heal rolled after the turn was over still heals no one by '
      'itself', (tester) async {
    await playOnMap(tester, isInEncounter: true);
    dice = success;
    await tap(tester, onMap('action-cast-heal'));
    await tap(tester, onMap('new-turn'));
    dice = [5];
    await tap(tester, onMap('action-effect-roll-heal'));
    expect((health(aria()), health(bran())), (10, 10));
  });

  testWidgets('Regeneration is cast in the grimoire on herself: 3d6 + Magic', (
    tester,
  ) async {
    await play(tester);
    await tap(tester, key('actions-open-grimoire'));
    await tap(tester, key('spell_option_regeneration'));
    dice = success;
    await tap(tester, key('grimoire-cast-self-regeneration'));
    expect(aria().combat.currentMana, 45);
    expect(aria().combat.majorActionsUsed, 0);
    dice = [2, 3, 4];
    await tap(tester, key('grimoire-effect-roll-regeneration'));
    expect(health(aria()), 10 + 9 + 4);
  });

  testWidgets(
    'Regeneration in the grimoire heals the target of the map, who has '
    'to stay in touch',
    (tester) async {
      await playOnMap(tester);
      await tap(tester, onMap('actions-open-grimoire'));
      await tap(tester, key('spell_option_regeneration'));
      dice = success;
      await tap(tester, key('grimoire-cast-regeneration'));
      dice = [2, 3, 4];
      await tap(tester, key('grimoire-effect-roll-regeneration'));
      expect((health(aria()), health(bran())), (10, 23));

      // Bran has gone 4 m away.
      final cell = map.map.tokenById('bran')!.cell;
      map.perform(
        MoveBattleMapToken(
          tokenId: 'bran',
          to: HexCell(cell.column + 1, cell.row),
        ),
        by: const BattleMapActor.gameMaster(),
      );
      await tester.pumpAndSettle();
      final mana = aria().combat.currentMana;
      dice = success;
      await tap(tester, key('grimoire-cast-regeneration'));
      expect(aria().combat.currentMana, mana);
    },
  );

  testWidgets('Drain Life heals the mage by the damage of the target, who '
      'failed the test', (tester) async {
    await playOnMap(tester, branHealth: 3);
    expect(onMap('action-cast-self-drain_life'), findsNothing);
    dice = success;
    await tap(tester, onMap('action-cast-drain_life'));
    final request = tests.awaitingRollOf(branId).single;
    tests.submitRoll(
      request.id,
      TestSide.target,
      TestRoll(
        record: RollRecord(
          characterId: branId,
          characterName: 'Bran',
          origin: RollOrigin.local,
          diceResults: const [1, 1, 2],
          totalModifier: 0,
        ),
        attributeValue: 0,
        focusBonus: 0,
      ),
    );
    await tester.pumpAndSettle();
    dice = [5];
    await tap(tester, onMap('action-effect-roll-drain_life'));
    // 5 + 4 of Magic.
    expect((health(aria()), health(bran())), (19, 0));
  });

  testWidgets('Revival gives a dying target 10 + their Constitution + Magic', (
    tester,
  ) async {
    await playOnMap(tester, branHealth: 0);
    expect(onMap('action-cast-self-revival'), findsNothing);
    dice = [1, 1, 2];
    await tap(tester, onMap('action-cast-revival'));
    expect(health(bran()), 0);

    dice = success;
    await tap(tester, onMap('action-cast-revival'));
    expect(health(bran()), 16);
    expect(bran().combat.isDying, isFalse);
  });

  testWidgets('Revival tells the mage that the target is not dying', (
    tester,
  ) async {
    await playOnMap(tester);
    dice = success;
    await tap(tester, onMap('action-cast-revival'));
    expect(health(bran()), 10);
    expect(find.textContaining('Bran is not dying'), findsOneWidget);
  });
}
