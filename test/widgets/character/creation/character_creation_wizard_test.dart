//test/widgets/character/creation/character_creation_wizard_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';

void main() {
  Widget createTestWidget({
    required Character character,
    ValueChanged<Character>? onCompleted,
    ValueChanged<Character>? onCharacterChanged,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: CharacterCreationWizard(
          character: character,
          onCompleted: onCompleted ?? (_) {},
          onCharacterChanged: onCharacterChanged ?? (_) {},
        ),
      ),
    );
  }

  group('CharacterCreationWizard - Race step', () {
    testWidgets('displays race step when character creation step is race', (
      tester,
    ) async {
      final character = Character(creationStepId: 'race');

      await tester.pumpWidget(createTestWidget(character: character));

      expect(find.text('Race'), findsOneWidget);
      expect(find.text('Dwarf'), findsOneWidget);
      expect(find.text('Human'), findsOneWidget);
      expect(find.text('Qunari'), findsOneWidget);
      expect(find.text('Elf'), findsOneWidget);
    });

    testWidgets('disables NEXT when race is not selected', (tester) async {
      final character = Character(creationStepId: 'race');

      await tester.pumpWidget(createTestWidget(character: character));

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
    });

    testWidgets('enables NEXT after selecting a race', (tester) async {
      final character = Character(creationStepId: 'race');

      await tester.pumpWidget(createTestWidget(character: character));

      await tester.tap(find.text('Human'));
      await tester.pump();

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);
    });

    testWidgets('moves to next step after selecting a race', (tester) async {
      final character = Character(creationStepId: 'race');

      await tester.pumpWidget(createTestWidget(character: character));

      await tester.tap(find.text('Elf'));
      await tester.pump();

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(find.text('Background'), findsOneWidget);
    });

    testWidgets('preserves selected race when returning to race step', (
      tester,
    ) async {
      final character = Character(creationStepId: 'race');

      await tester.pumpWidget(createTestWidget(character: character));

      await tester.tap(find.text('Qunari'));
      await tester.pump();

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(find.text('Race'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });
  });
}
