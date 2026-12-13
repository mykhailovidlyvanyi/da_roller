//test/screens/game_screen_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/screens/game_screen.dart';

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
}
