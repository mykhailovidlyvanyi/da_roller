//test/widgets/character/character_info/biography_section_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/widgets/character/character_info/biography_section.dart';

void main() {
  // The section with a parent that keeps its changes, as on the sheet.
  // Returns a reader of the current info.
  Future<CharacterInfo Function()> pumpSection(
    WidgetTester tester,
    CharacterInfo info,
  ) async {
    var current = info;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => BiographySection(
                info: current,
                onChanged: (info) => setState(() => current = info),
              ),
            ),
          ),
        ),
      ),
    );

    return () => current;
  }

  Finder inside(String key, Finder finder) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: finder);

  group('BiographySection', () {
    testWidgets('edits the goals and relationships', (tester) async {
      final info = await pumpSection(
        tester,
        const CharacterInfo(goals: 'Find the Anvil'),
      );

      expect(find.text('Find the Anvil'), findsOneWidget);

      await tester.enterText(
        inside('character-relationships', find.byType(TextField)),
        'Owes the Carta',
      );

      expect(info().relationships, 'Owes the Carta');
      expect(info().goals, 'Find the Anvil');
    });

    testWidgets('switches Grey Warden and Tranquil', (tester) async {
      final info = await pumpSection(tester, const CharacterInfo());

      for (final key in ['character-grey-warden', 'character-tranquil']) {
        await tester.tap(inside(key, find.byType(Switch)));
        await tester.pumpAndSettle();
      }

      expect(info().isGreyWarden, isTrue);
      expect(info().isTranquil, isTrue);
    });
  });
}
