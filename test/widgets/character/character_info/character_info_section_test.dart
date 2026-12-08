//test/widgets/character/character_info/character_info_section_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/widgets/character/character_info/character_info_section.dart';

void main() {
  Future<void> pumpSection(
    WidgetTester tester,
    CharacterInfo info, {
    int? level,
  }) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CharacterInfoSection(
              info: info,
              level: level,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  bool showsText(WidgetTester tester, String text) {
    return tester
        .widgetList<EditableText>(find.byType(EditableText))
        .any((field) => field.controller.text == text);
  }

  group('CharacterInfoSection', () {
    testWidgets('shows the background name for the gender', (tester) async {
      await pumpSection(
        tester,
        const CharacterInfo(
          backgroundId: 'fereldan_freeman',
          gender: 'non_binary',
        ),
      );

      expect(showsText(tester, 'Fereldan Freeborn'), isTrue);
    });

    testWidgets('shows the gender name instead of its id', (tester) async {
      await pumpSection(tester, const CharacterInfo(gender: 'female'));

      expect(showsText(tester, 'Female'), isTrue);
      expect(showsText(tester, 'female'), isFalse);
    });

    testWidgets('shows a gender typed on the sheet as it is', (tester) async {
      await pumpSection(tester, const CharacterInfo(gender: 'Agender'));

      expect(showsText(tester, 'Agender'), isTrue);
    });

    testWidgets('shows the level in a read-only field', (tester) async {
      await pumpSection(tester, const CharacterInfo(), level: 4);

      final levelField = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .firstWhere((field) => field.controller.text == '4');

      expect(levelField.readOnly, isTrue);
    });
  });
}
