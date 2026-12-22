//test/screens/target_test_flow_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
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
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/common/pulsing_highlight.dart';

// Two heroes of one device: Aria casts a spell on Bran, who makes its test on
// his own sheet, then Aria rolls the damage the test leaves him.
void main() {
  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  late List<int> dice;
  late Character aria;
  late Character bran;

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
    bran = Character(
      info: const CharacterInfo(name: 'Bran'),
      combat: CharacterCombat(maxHealth: 20, currentHealth: 20),
    );
  });
  tearDown(() {
    map.dispose();
    history.dispose();
    tests.dispose();
  });

  Character? heroById(String id) => switch (id) {
    _ when id == aria.id => aria,
    _ when id == bran.id => bran,
    _ => null,
  };

  // Opens the screen of [hero] anew, as a switch to them on the character
  // list does.
  Future<void> play(WidgetTester tester, Character hero) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          key: ValueKey('${hero.id}-${DateTime.now().microsecondsSinceEpoch}'),
          character: hero,
          onCharacterChanged: (character) {
            if (character.id == aria.id) aria = character;
            if (character.id == bran.id) bran = character;
          },
          onBackToCharacters: () {},
          rollHistory: history,
          battleMap: map,
          heroById: heroById,
          targetTests: tests,
          diceRoller: (roll) async => dice.take(roll.diceCount).toList(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Battle map'));
    await tester.pumpAndSettle();
  }

  Finder onMap(String key) => find.descendant(
    of: find.byType(BattleMapBoard),
    matching: find.byKey(ValueKey(key)),
  );

  bool lit(WidgetTester tester, String key) =>
      tester.widget<PulsingHighlight>(onMap(key)).isOn;

  Future<void> castOnBran(WidgetTester tester, String spellId) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await play(tester, aria);
    await tester.tap(find.text('Join the map'));
    await tester.pumpAndSettle();
    final cell = map.map.tokens.single.cell;
    map
      ..perform(
        AddBattleMapToken(
          tokenId: 'bran',
          kind: BattleMapTokenKind.hero,
          sourceId: bran.id,
          name: 'Bran',
        ),
        by: const BattleMapActor.gameMaster(),
      )
      ..perform(
        MoveBattleMapToken(
          tokenId: 'bran',
          to: HexCell(cell.column + 2, cell.row),
        ),
        by: const BattleMapActor.gameMaster(),
      );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bran'));
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();
    await tester.tap(onMap('actions-spells'));
    await tester.pumpAndSettle();
    await tester.tap(onMap('action-cast-$spellId'));
    await tester.pumpAndSettle();
  }

  testWidgets('the damage of a cast waits for the test of the target, who '
      'may make only that one, and is less when he passes it', (tester) async {
    await castOnBran(tester, 'lightning');

    // Aria cast it: 18 against 16. Bran is asked for the test.
    expect(history.records.single.isSuccess, isTrue);
    final request = tests.awaitingRollOf(bran.id).single;
    expect(onMap('target-test-waiting-${request.id}'), findsOneWidget);
    await tester.tap(onMap('action-effect-roll-lightning'));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));

    await play(tester, bran);
    expect(onMap('target-test-request-${request.id}'), findsOneWidget);
    expect(lit(tester, 'compact-highlight-value-CONSTITUTION'), isTrue);
    expect(lit(tester, 'compact-highlight-value-DEXTERITY'), isFalse);

    // Only the test can be rolled.
    await tester.tap(onMap('compact-value-DEXTERITY'));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));
    expect(
      find.text('Roll the highlighted test against Aria first'),
      findsOneWidget,
    );

    await tester.tap(onMap('compact-value-CONSTITUTION'));
    await tester.pumpAndSettle();
    final test = history.records.last;
    expect(test.subject, isA<AttributeRollSubject>());
    expect(test.target?.characterId, aria.id);
    expect(test.targetNumber, 10);
    expect(test.isSuccess, isTrue);
    expect(lit(tester, 'compact-highlight-value-CONSTITUTION'), isFalse);

    // Back to Aria: Bran passed, so Lightning deals him 1d6 + Magic.
    final dealt = <DamageDealt>[];
    tests.damageDealt.listen(dealt.add);
    dice = [4];
    await play(tester, aria);
    await tester.tap(find.byKey(const ValueKey('map-actions-tab-major')));
    await tester.pumpAndSettle();
    await tester.tap(onMap('actions-spells'));
    await tester.pumpAndSettle();
    await tester.tap(onMap('action-effect-roll-lightning'));
    await tester.pumpAndSettle();

    final damage = history.records.last;
    expect(damage.subject, isA<SpellEffectRollSubject>());
    expect(damage.diceResults, [4]);
    expect(damage.target?.characterId, bran.id);
    expect(dealt.single.target.characterId, bran.id);
    expect(dealt.single.damage, damage.total);
    expect(dealt.single.isPenetrating, isTrue);
    // The test is used up with the damage.
    expect(tests.requestById(request.id), isNull);
  });

  testWidgets('a new turn of the caster gives up the test', (tester) async {
    await castOnBran(tester, 'lightning');
    expect(tests.awaitingRollOf(bran.id), hasLength(1));

    await tester.tap(onMap('new-turn'));
    await tester.pumpAndSettle();

    expect(tests.awaitingRollOf(bran.id), isEmpty);
  });

  testWidgets('both sides of Levitate make the opposed test, in any order, '
      'and all see who won', (tester) async {
    await castOnBran(tester, 'levitate');

    // Aria cast it: 18 against 15. Both are asked for the test.
    expect(history.records.single.isSuccess, isTrue);
    final request = tests.awaitingRollOf(aria.id).single;
    expect(tests.awaitingRollOf(bran.id).single, request);
    expect(lit(tester, 'compact-highlight-value-MAGIC'), isTrue);
    expect(lit(tester, 'compact-highlight-value-STRENGTH'), isFalse);

    // Bran rolls first, then waits for Aria.
    dice = [2, 2, 2];
    await play(tester, bran);
    expect(lit(tester, 'compact-highlight-value-STRENGTH'), isTrue);
    await tester.tap(onMap('compact-value-STRENGTH'));
    await tester.pumpAndSettle();
    expect(history.records.last.target?.characterId, aria.id);
    expect(tests.awaitingRollOf(bran.id), isEmpty);
    expect(tests.outcomeOf(request.id), isA<TestPending>());

    dice = [5, 5, 5];
    await play(tester, aria);
    await tester.tap(onMap('compact-value-MAGIC'));
    await tester.pumpAndSettle();
    expect(history.records.last.target?.characterId, bran.id);
    expect(tests.outcomeOf(request.id), const TestWon(TestSide.initiator));
    expect(onMap('target-test-won-${request.id}'), findsOneWidget);
    expect(find.textContaining('Aria wins'), findsOneWidget);
  });
}
