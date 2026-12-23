//test/screens/hidden_dm_button_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/main.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/widgets/table/game_table_button.dart';

void main() {
  testWidgets('the top left corner opens the game master screen, which keeps '
      'its NPCs after going back', (tester) async {
    await tester.pumpWidget(const DiceRollerApp());
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byType(DmScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Add NPC'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('npc-name')), 'Warden');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(DmScreen), findsNothing);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Warden'), findsOneWidget);
  });

  testWidgets('the game master sits at the same table as the heroes of the '
      'device', (tester) async {
    await tester.pumpWidget(const DiceRollerApp());
    await tester.pumpAndSettle();
    final table = tester
        .widget<CharacterSelectionScreen>(find.byType(CharacterSelectionScreen))
        .gameTable;

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    final button = tester.widget<GameTableButton>(find.byType(GameTableButton));
    expect(table, isNotNull);
    expect(button.controller, same(table));
    expect(button.isGameMaster, isTrue);
  });
}
