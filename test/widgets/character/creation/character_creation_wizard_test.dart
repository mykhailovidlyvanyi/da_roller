//test/widgets/character/creation/character_creation_wizard_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_money.dart';

import 'package:da_roller/models/character/character_focus_source.dart';

import 'package:da_roller/widgets/character/attributes/attribute_card.dart';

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
  });

  group('CharacterCreationWizard - Background navigation', () {
    testWidgets(
      'removes Background Attribute bonus and Focus with visible animations when navigating back',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1000);
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Character? updatedCharacter;

        final character = Character(creationStepId: 'race');

        await tester.pumpWidget(
          createTestWidget(
            character: character,
            onCharacterChanged: (character) {
              updatedCharacter = character;
            },
          ),
        );

        // Race: select Dwarf.
        expect(find.text('Race'), findsOneWidget);
        expect(find.text('Dwarf'), findsOneWidget);

        await tester.tap(find.text('Dwarf'));
        await tester.pump();

        expect(updatedCharacter, isNotNull);
        expect(updatedCharacter!.info.race, 'Dwarf');

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        // Gender: select Male.
        expect(find.text('Gender'), findsOneWidget);
        expect(find.text('Male'), findsOneWidget);

        await tester.tap(find.text('Male'));
        await tester.pump();

        expect(updatedCharacter!.info.gender, 'Male');

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        // Background: verify that Surface Dwarf is available.
        expect(find.text('Background'), findsOneWidget);
        expect(updatedCharacter!.info.race, 'Dwarf');
        expect(updatedCharacter!.info.gender, 'Male');
        expect(find.text('Surface Dwarf'), findsOneWidget);

        await tester.tap(find.text('Surface Dwarf'));
        await tester.pumpAndSettle();

        // Select the Stamina Focus.
        await tester.ensureVisible(find.text('Constitution (Stamina)'));
        await tester.tap(find.text('Constitution (Stamina)'));
        await tester.pumpAndSettle();

        // Verify that both benefits have been applied.
        expect(updatedCharacter, isNotNull);

        final selectedCharacter = updatedCharacter!;
        final constitution = selectedCharacter.attributes.firstWhere(
          (attribute) => attribute.name == 'CONSTITUTION',
        );

        expect(selectedCharacter.info.backgroundId, 'surface_dwarf');
        expect(
          selectedCharacter.info.backgroundBonusAttribute,
          'Constitution +1',
        );
        expect(
          selectedCharacter.info.backgroundBonusFocus,
          'constitution_stamina',
        );

        expect(constitution.bonuses['background'], 1);
        expect(constitution.value, 1);

        expect(
          constitution.focuses.any(
            (focus) =>
                focus.focusId == 'constitution_stamina' &&
                focus.source.type == CharacterFocusSourceType.background,
          ),
          isTrue,
        );

        // Find the Constitution card in the Attributes preview.
        // Find the Constitution card in the Attributes preview.
        final constitutionCard = find.byWidgetPredicate(
          (widget) =>
              widget is AttributeCard &&
              widget.attribute.name == 'CONSTITUTION',
        );

        expect(constitutionCard, findsOneWidget);

        expect(constitutionCard, findsOneWidget);

        // Both benefits must be visible before navigating back.
        expect(
          find.descendant(of: constitutionCard, matching: find.text('1')),
          findsOneWidget,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('Stamina')),
          findsOneWidget,
        );

        // Navigate back from Background to Gender.
        await tester.tap(find.text('BACK'));
        await tester.pump();

        expect(find.text('Gender'), findsOneWidget);
        expect(updatedCharacter, isNotNull);

        final characterAfterBack = updatedCharacter!;
        final constitutionAfterBack = characterAfterBack.attributes.firstWhere(
          (attribute) => attribute.name == 'CONSTITUTION',
        );

        // Verify that the Background data has been removed.
        expect(characterAfterBack.info.backgroundId, '');
        expect(characterAfterBack.info.backgroundBonusAttribute, '');
        expect(characterAfterBack.info.backgroundBonusFocus, '');
        expect(characterAfterBack.info.backgroundBonusLanguages, isEmpty);

        expect(
          constitutionAfterBack.bonuses.containsKey('background'),
          isFalse,
        );
        expect(constitutionAfterBack.value, 0);

        expect(
          constitutionAfterBack.focuses.any(
            (focus) => focus.source.type == CharacterFocusSourceType.background,
          ),
          isFalse,
        );

        // The removed value and Focus remain visible during their animations.
        expect(
          find.descendant(of: constitutionCard, matching: find.text('1')),
          findsOneWidget,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('Stamina')),
          findsOneWidget,
        );

        // Wait for the removal animations to finish.
        await tester.pump(const Duration(milliseconds: 1300));

        // The old value and Focus should now be gone from the UI.
        expect(
          find.descendant(of: constitutionCard, matching: find.text('1')),
          findsNothing,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('Stamina')),
          findsNothing,
        );

        expect(
          find.descendant(of: constitutionCard, matching: find.text('0')),
          findsOneWidget,
        );
      },
    );
  });

  group('CharacterCreationWizard - Goals and Relationships step', () {
    Character createGoalsCharacter({CharacterInfo? info}) {
      return Character(
        creationStepId: 'goals-and-relationships',
        info: info,
        money: CharacterMoney(totalCopperCoins: 1),
      );
    }

    testWidgets('allows completing creation with empty fields', (tester) async {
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
      expect(completedCharacter!.info.relationships, 'Trusts the party leader');
    });

    testWidgets('resets values when navigating back and forward', (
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

      // Return to Goals and Relationships.
      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(find.text('Goals and Relationships'), findsOneWidget);

      final goalsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-goals')),
      );

      final relationshipsField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('character-relationships')),
      );

      expect(goalsField.initialValue, '');
      expect(relationshipsField.initialValue, '');

      expect(updatedCharacter!.info.goals, '');
      expect(updatedCharacter!.info.relationships, '');
    });
  });
}
