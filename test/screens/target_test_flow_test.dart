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
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/character/actions_section/awaited_actions.dart';
import 'package:da_roller/widgets/common/pulsing_highlight.dart';
import 'package:da_roller/widgets/dice/dice_reroll_button.dart';

import '../helpers/talents.dart';

// Two heroes of one device: Aria casts a spell on Bran, who makes its test on
// his own sheet, then Aria rolls the damage the test leaves him.
void main() {
  late BattleMapController map;
  late RollHistoryController history;
  late TargetTestsController tests;
  late List<int> dice;
  late Character aria;
  late Character bran;
  late Character cara;

  setUp(() {
    map = BattleMapController();
    history = RollHistoryController();
    tests = TargetTestsController();
    // As DeviceTargetController does.
    tests.rollsCancelled.listen((event) => history.cancelRoll(event.rollId));
    dice = [6, 6, 6];
    aria = Character(
      info: const CharacterInfo(name: 'Aria', characterClassId: 'mage'),
      spellIds: const ['lightning', 'levitate', 'chain_lightning', 'daze'],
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
    cara = Character(
      info: const CharacterInfo(name: 'Cara'),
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
    _ when id == cara.id => cara,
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
            if (character.id == cara.id) cara = character;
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

  // [beforeCast] runs once the spell is in sight, with where Bran stands.
  Future<void> castOnBran(
    WidgetTester tester,
    String spellId, {
    Future<void> Function(HexCell bran)? beforeCast,
  }) async {
    tester.view.physicalSize = const Size(1600, 2000);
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
    await beforeCast?.call(HexCell(cell.column + 2, cell.row));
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

  testWidgets('the damage waits as well while the target may roll the failed '
      'test again', (tester) async {
    bran = _scout(bran);
    await castOnBran(tester, 'lightning');
    final asked = tests.awaitingRollOf(bran.id).single;
    // No spell asks for a test that can be made again.
    tests.cancel(asked.id);
    final id = tests.request(
      initiator: asked.initiator,
      target: asked.target,
      focusIds: const ['dexterity_stealth'],
      difficulty: asked.difficulty,
      source: asked.source,
    );
    dice = [1, 1, 1];
    await play(tester, bran);
    await tester.tap(onMap('compact-focus-DEXTERITY'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const ValueKey('compact-highlight-focus-item-dexterity_stealth'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tests.outcomeOf(id), const TestRerollable(TestSide.target));

    dice = [6, 6, 6];
    await tester.tap(find.byType(DiceRerollButton));
    await tester.pumpAndSettle();
    expect(tests.outcomeOf(id), const TestWon(TestSide.target));
    expect(tests.rollOf(id, TestSide.target)!.dragonDie, 6);
  });

  testWidgets('the mage sees who may still roll the failed test again, and '
      'rolls the damage once it stands', (tester) async {
    bran = _scout(bran);
    await castOnBran(tester, 'lightning');
    final asked = tests.awaitingRollOf(bran.id).single;
    TestRoll lost({required bool canReroll}) => TestRoll(
      record: RollRecord(
        id: 'first',
        characterId: bran.id,
        characterName: 'Bran',
        origin: RollOrigin.remote,
        diceResults: const [1, 1, 1],
        totalModifier: 0,
      ),
      attributeValue: 0,
      canReroll: canReroll,
    );
    tests.submitRoll(asked.id, TestSide.target, lost(canReroll: true));
    await tester.pumpAndSettle();
    expect(find.text('Bran may still roll the test again'), findsOneWidget);
    final rolled = history.records.length;
    await tester.tap(onMap('action-effect-roll-lightning'));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(rolled));

    tests.settleRoll('first');
    await tester.pumpAndSettle();
    dice = [4, 4, 4];
    await tester.tap(onMap('action-effect-roll-lightning'));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(rolled + 1));
  });

  testWidgets('a new turn of the caster keeps the test', (tester) async {
    await castOnBran(tester, 'lightning');
    final request = tests.awaitingRollOf(bran.id).single;

    await tester.tap(onMap('new-turn'));
    await tester.pumpAndSettle();
    expect(tests.awaitingRollOf(bran.id).single, request);

    await tester.pump(AwaitedActions.delay);
    expect(find.textContaining('waiting for the test (Bran)'), findsWidgets);
  });

  testWidgets('a cast comes to nothing when the same spell is cast again '
      'before the target rolls, not after', (tester) async {
    await castOnBran(tester, 'lightning');
    final cost = 30 - aria.combat.currentMana!;
    final first = tests.awaitingRollOf(bran.id).single;

    await tester.tap(onMap('action-cast-lightning'));
    await tester.pumpAndSettle();
    final second = tests.awaitingRollOf(bran.id).single;
    expect(second.id, isNot(first.id));
    expect(aria.combat.currentMana, 30 - 2 * cost);
    expect(history.records.first.isCancelled, isTrue);

    tests.submitRoll(
      second.id,
      TestSide.target,
      TestRoll(record: history.records.last, attributeValue: 0, focusBonus: 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(onMap('action-cast-lightning'));
    await tester.pumpAndSettle();
    expect(aria.combat.currentMana, 30 - 3 * cost);
    expect(history.records.last.isCancelled, isFalse);
  });

  testWidgets('a lasting spell cast again before the test takes the place of '
      'the earlier one', (tester) async {
    await castOnBran(tester, 'daze');
    final first = aria.combat.spells.single.castId;
    await tester.tap(onMap('action-cast-daze'));
    await tester.pumpAndSettle();

    expect(aria.combat.spells.single.castId, history.records.last.id);
    expect(aria.combat.spells.single.castId, isNot(first));
    expect(history.records.first.isCancelled, isTrue);
  });

  testWidgets('a cast whose target has rolled stands when the encounter ends', (
    tester,
  ) async {
    await castOnBran(tester, 'lightning');
    final request = tests.awaitingRollOf(bran.id).single;
    tests.submitRoll(
      request.id,
      TestSide.target,
      TestRoll(record: history.records.last, attributeValue: 0, focusBonus: 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(onMap('end-encounter'));
    await tester.pumpAndSettle();
    expect(history.records.single.isCancelled, isFalse);
  });

  testWidgets('a cast waits on after a tie, and comes to nothing when the '
      'encounter ends', (tester) async {
    await castOnBran(tester, 'levitate');
    final request = tests.awaitingRollOf(bran.id).single;

    TestRoll roll() => TestRoll(
      record: RollRecord(
        characterId: 'c',
        characterName: 'c',
        origin: RollOrigin.local,
        diceResults: const [3, 3, 3],
        totalModifier: 0,
      ),
      attributeValue: 0,
      focusBonus: 0,
    );
    for (final side in [
      TestSide.initiator,
      TestSide.target,
      TestSide.initiator,
    ]) {
      tests.submitRoll(request.id, side, roll());
      await tester.pumpAndSettle();
    }
    await tester.pump(AwaitedActions.delay);
    expect(tests.wasTied(request.id), isFalse);
    expect(tests.awaitingRollOf(bran.id), hasLength(1));
    expect(find.textContaining('waiting for the test (Bran)'), findsWidgets);

    await tester.tap(onMap('end-encounter'));
    await tester.pumpAndSettle();
    expect(tests.awaitingRollOf(bran.id), isEmpty);
    expect(history.records.single.isCancelled, isTrue);
  });

  testWidgets('the end of the encounter drops a cast that waits, and its Mana '
      'stays spent', (tester) async {
    await castOnBran(tester, 'lightning');
    final mana = aria.combat.currentMana!;
    expect(mana, lessThan(30));
    await tester.tap(onMap('end-encounter'));
    await tester.pumpAndSettle();

    expect(tests.awaitingRollOf(bran.id), isEmpty);
    expect(aria.combat.currentMana, mana);
    expect(history.records.single.isCancelled, isTrue);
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

  testWidgets('Chain Lightning pays for no target that moved too far from '
      'the first one before the cast', (tester) async {
    await castOnBran(
      tester,
      'chain_lightning',
      beforeCast: (cell) async {
        map
          ..perform(
            AddBattleMapToken(
              tokenId: 'cara',
              kind: BattleMapTokenKind.hero,
              sourceId: cara.id,
              name: 'Cara',
            ),
            by: const BattleMapActor.gameMaster(),
          )
          ..perform(
            MoveBattleMapToken(
              tokenId: 'cara',
              to: HexCell(cell.column + 1, cell.row),
            ),
            by: const BattleMapActor.gameMaster(),
          );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          onMap('action-pick-secondary-chain_lightning'),
        );
        await tester.pumpAndSettle();
        await tester.tap(onMap('action-pick-secondary-chain_lightning'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Cara'));
        await tester.pumpAndSettle();
        expect(find.text('Targets (1)'), findsOneWidget);

        map.perform(
          MoveBattleMapToken(
            tokenId: 'cara',
            to: HexCell(cell.column + 7, cell.row),
          ),
          by: const BattleMapActor.gameMaster(),
        );
        await tester.pumpAndSettle();
        expect(find.text('Targets (0)'), findsOneWidget);
      },
    );

    expect(aria.combat.currentMana, 30 - 15);
    expect(tests.awaitingRollOf(cara.id), isEmpty);
    expect(tests.awaitingRollOf(bran.id), hasLength(1));
  });

  testWidgets('Chain Lightning arcs to the picked targets, who all make the '
      'test, and each takes their dice of one roll', (tester) async {
    await castOnBran(
      tester,
      'chain_lightning',
      beforeCast: (cell) async {
        map
          ..perform(
            AddBattleMapToken(
              tokenId: 'cara',
              kind: BattleMapTokenKind.hero,
              sourceId: cara.id,
              name: 'Cara',
            ),
            by: const BattleMapActor.gameMaster(),
          )
          ..perform(
            MoveBattleMapToken(
              tokenId: 'cara',
              to: HexCell(cell.column + 1, cell.row),
            ),
            by: const BattleMapActor.gameMaster(),
          );
        await tester.pumpAndSettle();

        // Each target picked raises the power step, which pays for it.
        await tester.ensureVisible(
          onMap('action-pick-secondary-chain_lightning'),
        );
        await tester.pumpAndSettle();
        await tester.tap(onMap('action-pick-secondary-chain_lightning'));
        await tester.pumpAndSettle();
        expect(onMap('map-pick-zone'), findsOneWidget);
        await tester.tap(find.byTooltip('Cara'));
        await tester.pumpAndSettle();
        expect(onMap('token-target-number-cara'), findsOneWidget);
        expect(find.text('Targets (1)'), findsOneWidget);
        await tester.tap(onMap('action-pick-secondary-chain_lightning'));
        await tester.pumpAndSettle();
      },
    );

    // 15 Mana and 3 for Cara.
    expect(aria.combat.currentMana, 30 - 18);
    final toBran = tests.awaitingRollOf(bran.id).single;
    final toCara = tests.awaitingRollOf(cara.id).single;
    expect(toBran.id, isNot(toCara.id));

    // The damage waits for the tests of all the targets.
    await tester.tap(onMap('action-effect-roll-chain_lightning'));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));

    // Bran fails, Cara passes.
    tests
      ..submitRoll(
        toBran.id,
        TestSide.target,
        TestRoll(
          record: RollRecord(
            characterId: 'x',
            characterName: 'X',
            origin: RollOrigin.local,
            diceResults: [1, 1, 1],
            totalModifier: 0,
          ),
          attributeValue: 0,
          focusBonus: 0,
        ),
      )
      ..submitRoll(
        toCara.id,
        TestSide.target,
        TestRoll(
          record: RollRecord(
            characterId: 'x',
            characterName: 'X',
            origin: RollOrigin.local,
            diceResults: [6, 6, 6],
            totalModifier: 0,
          ),
          attributeValue: 0,
          focusBonus: 0,
        ),
      );
    await tester.pumpAndSettle();

    final dealt = <DamageDealt>[];
    tests.damageDealt.listen(dealt.add);
    // One roll: Bran takes all three dice, Cara, who passed, the first
    // of the two of a secondary target.
    dice = [4, 5, 6];
    await tester.tap(onMap('action-effect-roll-chain_lightning'));
    await tester.pumpAndSettle();

    expect(history.records, hasLength(2));
    expect(history.records.last.diceResults, [4, 5, 6]);
    expect(
      {for (final hit in dealt) hit.target.characterId: hit.damage},
      {bran.id: 15, cara.id: 4},
    );
    expect(tests.awaitingRollOf(bran.id), isEmpty);
    expect(tests.requestById(toBran.id), isNull);
    expect(tests.requestById(toCara.id), isNull);
  });
}

// Scouting lets them make a failed test of Dexterity (Stealth) again.
Character _scout(Character hero) => hero.copyWith(
  talents: talentUpTo('scouting', TalentLevel.novice),
  attributes: [
    for (final attribute in hero.attributes)
      attribute.name == 'DEXTERITY'
          ? CharacterAttribute(
              name: attribute.name,
              baseValue: attribute.baseValue,
              focuses: const [
                CharacterFocusAssignment(
                  focusId: 'dexterity_stealth',
                  source: CharacterFocusSource(
                    type: CharacterFocusSourceType.custom,
                    id: 'test',
                  ),
                ),
              ],
            )
          : attribute,
  ],
);
