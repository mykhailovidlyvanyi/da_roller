//test/screens/game_screen_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/table/pubnub_keys.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';

import '../repositories/fake_game_table_repository.dart';

void main() {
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
