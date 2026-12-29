//test/screens/npc_target_test_flow_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/dice/dice_reroll_button.dart';
import 'package:da_roller/widgets/dm/npc_tests_panel.dart';

import '../helpers/talents.dart';

// Aria casts a spell on the second copy of a Genlock, the game master rolls
// its test, then Aria rolls the damage the test leaves it.
void main() {
  const gameMaster = BattleMapActor.gameMaster();

  late BattleMapController map;
  late NpcRosterController roster;
  late RollHistoryController history;
  late TargetTestsController tests;
  late List<int> dice;
  late Character aria;
  late Npc genlock;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    dice = [6, 6, 6];
    aria = Character(
      info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
      spellIds: const ['lightning', 'levitate'],
      combat: CharacterCombat(
        maxMana: 30,
        currentMana: 30,
        isInEncounter: true,
      ),
    );
    genlock = Npc()
        .withName('Genlock')
        .withAttribute('constitution', 3)
        .withFocus('constitution_stamina')
        .withAttribute('strength', 2);
    roster = NpcRosterController()..addAll([genlock]);
  });
  tearDown(() {
    map.dispose();
    roster.dispose();
    history.dispose();
    tests.dispose();
  });

  Future<List<int>> roll(int count) async => dice.take(count).toList();

  Finder onMap(String key) => find.descendant(
    of: find.byType(BattleMapBoard),
    matching: find.byKey(ValueKey(key)),
  );

  Future<void> playAria(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          key: UniqueKey(),
          character: aria,
          onCharacterChanged: (character) => aria = character,
          onBackToCharacters: () {},
          rollHistory: history,
          battleMap: map,
          npcs: roster,
          targetTests: tests,
          diceRoller: (diceRoll) => roll(diceRoll.diceCount),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
  }

  Future<void> openSpells(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();
    await tester.tap(onMap('actions-spells'));
    await tester.pumpAndSettle();
  }

  Future<void> openGameMaster(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          key: UniqueKey(),
          roster: roster,
          rollHistory: history,
          battleMap: map,
          targetTests: tests,
          diceRoller: (diceRoll) => roll(diceRoll.diceCount),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<TestRequest> castOnGenlock(WidgetTester tester, String spellId) async {
    tester.view.physicalSize = const Size(1600, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await playAria(tester);
    await tester.tap(find.text('Join the map'));
    await tester.pumpAndSettle();
    final cell = map.map.tokens.single.cell;
    for (final id in ['g1', 'g2']) {
      map.perform(
        AddBattleMapToken(
          tokenId: id,
          kind: BattleMapTokenKind.npc,
          sourceId: genlock.id,
          name: 'Genlock',
          health: 30,
          maxHealth: 30,
        ),
        by: gameMaster,
      );
    }
    map.perform(
      MoveBattleMapToken(tokenId: 'g2', to: HexCell(cell.column + 2, cell.row)),
      by: gameMaster,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Genlock 2'));
    await openSpells(tester);
    await tester.tap(onMap('action-cast-$spellId'));
    await tester.pumpAndSettle();

    return tests.involvingNpcs.single.request;
  }

  testWidgets('the game master rolls the test of the copy, which takes less '
      'damage when it passes', (tester) async {
    final request = await castOnGenlock(tester, 'lightning');
    expect(request.target.tokenId, 'g2');
    expect(onMap('target-test-waiting-${request.id}'), findsOneWidget);

    // The damage waits for the test.
    await tester.tap(onMap('action-effect-roll-lightning'));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));

    await openGameMaster(tester);
    expect(find.text('Aria: Lightning'), findsOneWidget);
    dice = [4, 4, 4];
    await tester.tap(
      find.byKey(
        ValueKey('npc-test-roll-${request.id}-target-constitution_stamina'),
      ),
    );
    await tester.pumpAndSettle();

    final test = history.records.last;
    expect(test.characterName, 'GM (Genlock 2)');
    expect(test.subject, isA<FocusRollSubject>());
    expect(test.total, 12 + 3 + 2);
    expect(test.targetNumber, 10);
    expect(test.target?.characterId, aria.id);
    expect(tests.outcomeOf(request.id), const TestWon(TestSide.target));
    expect(find.byType(NpcTestsPanel), findsNothing);

    dice = [4, 5, 6];
    await playAria(tester);
    await openSpells(tester);
    await tester.tap(onMap('action-effect-roll-lightning'));
    await tester.pumpAndSettle();

    final damage = history.records.last;
    expect(damage.diceResults, [4]);
    expect(map.map.tokenById('g2')!.health, 30 - damage.total);
    expect(map.map.tokenById('g1')!.health, 30);
    expect(tests.requestById(request.id), isNull);
  });

  // [ends] is how the game master ends the wait of an NPC that has failed and may
  // roll again.
  for (final (how, ends, winner) in [
    ('rolls again', find.byType(DiceRerollButton), TestSide.target),
    ('gives it up', find.byTooltip('Dismiss reroll'), TestSide.initiator),
  ]) {
    testWidgets('the test of an NPC waits until the game master $how', (
      tester,
    ) async {
      final scout = genlock.withFocus('dexterity_stealth');
      roster.remove(genlock.id);
      genlock = scout.copyWith(
        character: scout.character.copyWith(
          talents: talentUpTo('scouting', TalentLevel.novice),
        ),
      );
      roster.addAll([genlock]);
      final asked = await castOnGenlock(tester, 'lightning');
      tests.cancel(asked.id);
      final id = tests.request(
        initiator: asked.initiator,
        target: asked.target,
        focusIds: const ['dexterity_stealth'],
        difficulty: asked.difficulty,
        source: asked.source,
      );
      await openGameMaster(tester);
      dice = [1, 1, 1];
      await tester.tap(
        find.byKey(ValueKey('npc-test-roll-$id-target-dexterity_stealth')),
      );
      await tester.pumpAndSettle();
      expect(tests.outcomeOf(id), const TestRerollable(TestSide.target));
      expect(
        find.text('The test has failed, but it may still be rolled again'),
        findsOneWidget,
      );

      dice = [6, 6, 6];
      await tester.tap(ends);
      await tester.pumpAndSettle();
      expect(tests.outcomeOf(id), TestWon(winner));
      expect(find.byType(NpcTestsPanel), findsNothing);
    });
  }

  testWidgets('an NPC rolls its side of an opposed test over the map, and the '
      'game master puts the result away', (tester) async {
    final request = await castOnGenlock(tester, 'levitate');

    await openGameMaster(tester);
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
    dice = [2, 2, 2];
    // Without the focus the attribute is rolled alone.
    await tester.tap(
      find.byKey(ValueKey('npc-test-roll-${request.id}-target-STRENGTH')),
    );
    await tester.pumpAndSettle();
    expect(tests.outcomeOf(request.id), isA<TestPending>());
    expect(find.byType(NpcTestsPanel), findsNothing);

    dice = [5, 5, 5];
    await playAria(tester);
    await tester.tap(onMap('compact-value-MAGIC'));
    await tester.pumpAndSettle();
    expect(tests.outcomeOf(request.id), const TestWon(TestSide.initiator));

    await openGameMaster(tester);
    expect(find.text('Aria wins the opposed test'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(NpcTestsPanel), findsNothing);
  });

  testWidgets('the tests of the NPCs move aside for the roll history', (
    tester,
  ) async {
    await castOnGenlock(tester, 'lightning');
    await openGameMaster(tester);
    final panel = find.byType(NpcTestsPanel);
    final right = tester.getTopRight(panel).dx;

    await tester.tap(find.byTooltip('Show the roll history'));
    await tester.pumpAndSettle();
    final handle = find.byTooltip('Hide the roll history');
    expect(
      tester.getTopRight(panel).dx,
      lessThan(tester.getTopLeft(handle).dx),
    );

    await tester.tap(handle);
    await tester.pumpAndSettle();
    expect(tester.getTopRight(panel).dx, right);
  });

  testWidgets('a deleted NPC takes its tokens and its test with it', (
    tester,
  ) async {
    final request = await castOnGenlock(tester, 'lightning');

    await openGameMaster(tester);
    await tester.tap(find.byTooltip('Delete NPC').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Its 2 tokens leave the battle map too.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(map.map.tokens.single.kind, BattleMapTokenKind.hero);
    expect(tests.requestById(request.id), isNull);
  });

  testWidgets('the caster does not wait for an NPC that left the map', (
    tester,
  ) async {
    final request = await castOnGenlock(tester, 'lightning');

    await openGameMaster(tester);
    expect(find.byType(NpcTestsPanel), findsOneWidget);
    map.perform(const RemoveBattleMapToken('g2'), by: gameMaster);
    await tester.pumpAndSettle();

    expect(tests.requestById(request.id), isNull);
    expect(find.byType(NpcTestsPanel), findsNothing);
  });
}
