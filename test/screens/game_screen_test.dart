//test/screens/game_screen_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';

import '../repositories/fake_game_table_repository.dart';

void main() {
  testWidgets('a star in the stunts table is saved with the character', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var latest = Character(info: const CharacterInfo(name: 'Aria'));

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          character: latest,
          onCharacterChanged: (character) => latest = character,
          onBackToCharacters: () {},
          diceRoller: (roll) async => [3, 3, 5],
        ),
      ),
    );

    final attack = find.byTooltip('Roll attack').first;
    await tester.ensureVisible(attack);
    await tester.tap(attack);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show stunts'));
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('stunt_skirmish'));

    await tester.tap(
      find.descendant(of: row, matching: find.byTooltip('Add to favorites')),
    );
    await tester.pumpAndSettle();
    expect(latest.favoriteStuntIds, ['skirmish']);

    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(latest.favoriteStuntIds, isEmpty);
  });

  group('GameScreen magic mishap', () {
    final overlay = find.byKey(const ValueKey('magic-mishap-overlay'));
    final panel = find.byKey(const ValueKey('magic-mishap-panel'));
    final badge = find.byKey(const ValueKey('magic-mishap-badge'));

    // A mage who knows Grease (7 Mana, TN 15, a spell with a prerequisite).
    // Rolls land on [dice] in order.
    Future<Character Function()> castGrease(
      WidgetTester tester,
      List<List<int>> dice, {
      VoidCallback? onBack,
    }) async {
      tester.view.physicalSize = const Size(1600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var latest = Character(
        info: const CharacterInfo(name: 'Lorrahn', characterClassId: 'mage'),
        spellIds: const ['grease'],
        combat: CharacterCombat(maxMana: 30, currentMana: 30),
      );
      final history = RollHistoryController();
      addTearDown(history.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: latest,
            onCharacterChanged: (character) => latest = character,
            onBackToCharacters: onBack ?? () {},
            rollHistory: history,
            diceRoller: (roll) async => dice.removeAt(0),
          ),
        ),
      );

      final cast = find.byKey(const ValueKey('spell-cast-grease'));
      await tester.ensureVisible(cast);
      await tester.pumpAndSettle();
      await tester.tap(cast);
      await tester.pumpAndSettle();

      return () => latest;
    }

    testWidgets('a failed cast with 1 on the dragon die opens the mishap '
        'panel over a screen that cannot be tapped', (tester) async {
      var wentBack = false;
      await castGrease(tester, [
        [2, 3, 1],
      ], onBack: () => wentBack = true);

      expect(panel, findsOne);
      expect(overlay, findsOne);
      expect(badge, findsOne);
      expect(find.text('Failure'), findsNothing);

      await tester.tap(
        find.byTooltip('Back to characters'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(wentBack, isFalse);
    });

    testWidgets('paying the cost again takes the Mana and closes the mishap '
        'panel', (tester) async {
      final latest = await castGrease(tester, [
        [2, 3, 1],
        [6, 6, 6],
      ]);

      await tester.tap(
        find.byKey(const ValueKey('magic-mishap-self-discipline')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('magic-mishap-avoid-fall')));
      await tester.pumpAndSettle();

      expect(panel, findsNothing);
      expect(overlay, findsNothing);
      expect(badge, findsNothing);
      // 30 - 7 for the cast - 7 to stay standing.
      expect(latest().combat.availableMana, 16);
    });

    testWidgets('the roll history opens over the mishap and closes back to '
        'it', (tester) async {
      await castGrease(tester, [
        [2, 3, 1],
      ]);

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Lorrahn - Cast (Grease)'), findsOne);

      await tester.tap(find.byTooltip('Close roll history'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Lorrahn - Cast (Grease)'), findsNothing);
      expect(panel, findsOne);
      expect(overlay, findsOne);
    });

    testWidgets('a cast without a mishap opens no panel', (tester) async {
      await castGrease(tester, [
        [2, 3, 2],
      ]);

      expect(panel, findsNothing);
      expect(overlay, findsNothing);
      expect(find.text('Failure'), findsOne);
    });
  });

  group('GameScreen roll history', () {
    testWidgets('records a roll while the history is closed', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final character = Character(info: const CharacterInfo(name: 'Aria'));
      final history = RollHistoryController();
      addTearDown(history.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: character,
            onBackToCharacters: () {},
            rollHistory: history,
          ),
        ),
      );

      await tester.tap(find.byTooltip('Roll all'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final record = history.recordsFor(character.id).single;
      expect(record.characterName, 'Aria');
      expect(record.diceResults, hasLength(3));

      await tester.tap(find.byTooltip('Roll history'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Aria - Roll 3d6 - ${record.diceResults.join(', ')}',
        ),
        findsOneWidget,
      );
    });
  });

  group('GameScreen layout', () {
    testWidgets('section insets match the edges of the sheet sections', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: Character(info: const CharacterInfo(name: 'Aria')),
            onBackToCharacters: () {},
          ),
        ),
      );

      final section = tester.getRect(
        find.byKey(const ValueKey('section_hero')),
      );
      final insets = CharacterSheet.sectionInsets(1600);

      expect(section.left, insets.left);
      expect(section.right, 1600 - insets.right);
    });
  });

  group('GameScreen table', () {
    testWidgets('sends rolls of the character to the table', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final character = Character(info: const CharacterInfo(name: 'Aria'));
      final history = RollHistoryController();
      final repository = FakeGameTableRepository();
      final table = GameTableController(
        rollHistory: history,
        repository: repository,
      );
      addTearDown(() {
        table.dispose();
        history.dispose();
      });

      await table.join(
        keys: const PubNubKeys(publishKey: 'pub-c-1', subscribeKey: 'sub-c-1'),
        pin: '1234',
        name: 'Somebody',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(
            character: character,
            onBackToCharacters: () {},
            rollHistory: history,
            gameTable: table,
          ),
        ),
      );

      // At the table the player goes by the name of the character.
      await tester.pump();
      expect(table.players.first.name, 'Aria');

      await tester.tap(find.byTooltip('Roll all'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final sent = repository.session!.published.single;
      expect(sent.characterName, 'Aria');
      expect(
        sent.diceResults,
        history.recordsFor(character.id).single.diceResults,
      );
    });
  });
}
