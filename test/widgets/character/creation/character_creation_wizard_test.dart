//test/widgets/character/creation/character_creation_wizard_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/widgets/character/creation/character_creation_wizard.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_money.dart';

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

      expect(find.text('Gender'), findsOneWidget);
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

    group('CharacterCreationWizard - Goals and Relationships step', () {
      Character createGoalsCharacter({CharacterInfo? info}) {
        return Character(
          creationStepId: 'goals-and-relationships',
          info: info,
          money: CharacterMoney(totalCopperCoins: 1),
        );
      }

      testWidgets('allows completing creation with empty fields', (
        tester,
      ) async {
        Character? completedCharacter;

        await tester.pumpWidget(
          createTestWidget(
            character: createGoalsCharacter(),
            onCompleted: (character) {
              completedCharacter = character;
            },
          ),
        );

        expect(find.text('Goals and Relationships'), findsOneWidget);

        final nextButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'NEXT'),
        );

        expect(nextButton.onPressed, isNotNull);

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        expect(completedCharacter, isNotNull);
        expect(completedCharacter!.status, CharacterStatus.completed);
        expect(completedCharacter!.creationStepId, isNull);
        expect(completedCharacter!.info.goals, '');
        expect(completedCharacter!.info.relationships, '');
      });

      testWidgets('completes creation with populated fields', (tester) async {
        Character? completedCharacter;

        await tester.pumpWidget(
          createTestWidget(
            character: createGoalsCharacter(
              info: const CharacterInfo(
                goals: 'Become a Grey Warden',
                relationships: 'Trusts the party leader',
              ),
            ),
            onCompleted: (character) {
              completedCharacter = character;
            },
          ),
        );

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        expect(completedCharacter, isNotNull);
        expect(completedCharacter!.status, CharacterStatus.completed);
        expect(completedCharacter!.info.goals, 'Become a Grey Warden');
        expect(
          completedCharacter!.info.relationships,
          'Trusts the party leader',
        );
      });

      testWidgets('preserves values when navigating back and forward', (
        tester,
      ) async {
        Character? updatedCharacter;

        await tester.pumpWidget(
          createTestWidget(
            character: createGoalsCharacter(),
            onCharacterChanged: (character) {
              updatedCharacter = character;
            },
          ),
        );

        await tester.enterText(
          find.byKey(const ValueKey('character-goals')),
          'Protect Ferelden',
        );

        await tester.enterText(
          find.byKey(const ValueKey('character-relationships')),
          'Loyal to the party',
        );

        expect(updatedCharacter, isNotNull);
        expect(updatedCharacter!.info.goals, 'Protect Ferelden');
        expect(updatedCharacter!.info.relationships, 'Loyal to the party');

        await tester.tap(find.text('BACK'));
        await tester.pump();

        expect(find.text('Equipment'), findsOneWidget);

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        expect(find.text('Goals and Relationships'), findsOneWidget);

        final goalsField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('character-goals')),
        );

        final relationshipsField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('character-relationships')),
        );

        expect(goalsField.initialValue, 'Protect Ferelden');
        expect(relationshipsField.initialValue, 'Loyal to the party');
      });
    });
  });
}
