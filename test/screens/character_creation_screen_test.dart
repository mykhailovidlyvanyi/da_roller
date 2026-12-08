//test/screens/character_creation_screen_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/screens/character_creation_screen.dart';

void main() {
  // Opens the creation screen on the Race step from a home page.
  Future<void> openScreen(
    WidgetTester tester, {
    required Character character,
    required ValueChanged<Character> onSaveDraft,
  }) async {
    // Room for the app bar, the step and the dice panel.
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<Character>(
                  builder: (_) => CharacterCreationScreen(
                    character: character,
                    onSaveDraft: onSaveDraft,
                  ),
                ),
              ),
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
  }

  Future<void> tapAppBarBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  group('CharacterCreationScreen - drafts', () {
    late List<Character> savedDrafts;
    late Character character;

    setUp(() {
      savedDrafts = [];
      character = Character(creationStep: CharacterCreationStep.race);
    });

    testWidgets('Save as Draft saves the current state of the step', (
      tester,
    ) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();
      await tester.tap(find.text('SAVE AS DRAFT'));
      await tester.pumpAndSettle();

      expect(savedDrafts, hasLength(1));
      expect(savedDrafts.single.id, character.id);
      expect(savedDrafts.single.info.race, 'elf');
      expect(savedDrafts.single.creationStep, CharacterCreationStep.race);
    });

    testWidgets('turns Save as Draft into Saved until the next change', (
      tester,
    ) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();
      await tester.tap(find.text('SAVE AS DRAFT'));
      await tester.pumpAndSettle();

      expect(find.text('SAVED'), findsOneWidget);
      expect(find.text('SAVE AS DRAFT'), findsNothing);

      await tester.tap(find.text('Dwarf'));
      await tester.pumpAndSettle();

      expect(find.text('SAVE AS DRAFT'), findsOneWidget);
      expect(find.text('SAVED'), findsNothing);
    });

    testWidgets('leaves without a dialog after the draft is saved', (
      tester,
    ) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();
      await tester.tap(find.text('SAVE AS DRAFT'));
      await tester.pumpAndSettle();

      await tapAppBarBack(tester);

      expect(find.text('Save draft?'), findsNothing);
      expect(find.byType(CharacterCreationScreen), findsNothing);
      expect(savedDrafts, hasLength(1));
    });

    testWidgets('leaves without a dialog when nothing has changed', (
      tester,
    ) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tapAppBarBack(tester);

      expect(find.text('Save draft?'), findsNothing);
      expect(find.byType(CharacterCreationScreen), findsNothing);
      expect(savedDrafts, isEmpty);
    });

    testWidgets('asks to save unsaved changes and saves them', (tester) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();

      await tapAppBarBack(tester);

      expect(find.text('Save draft?'), findsOneWidget);

      await tester.tap(find.text('SAVE DRAFT'));
      await tester.pumpAndSettle();

      expect(find.byType(CharacterCreationScreen), findsNothing);
      expect(savedDrafts, hasLength(1));
      expect(savedDrafts.single.info.race, 'elf');
    });

    testWidgets('asks to save unsaved changes and leaves without saving', (
      tester,
    ) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();

      await tapAppBarBack(tester);
      await tester.tap(find.text("DON'T SAVE"));
      await tester.pumpAndSettle();

      expect(find.byType(CharacterCreationScreen), findsNothing);
      expect(savedDrafts, isEmpty);
    });

    testWidgets('asks again for changes made after saving', (tester) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();
      await tester.tap(find.text('SAVE AS DRAFT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dwarf'));
      await tester.pump();

      await tapAppBarBack(tester);

      expect(find.text('Save draft?'), findsOneWidget);
    });

    testWidgets('stays on the screen when the dialog is dismissed', (
      tester,
    ) async {
      await openScreen(
        tester,
        character: character,
        onSaveDraft: savedDrafts.add,
      );

      await tester.tap(find.text('Elf'));
      await tester.pump();

      await tapAppBarBack(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('Save draft?'), findsNothing);
      expect(find.byType(CharacterCreationScreen), findsOneWidget);
      expect(savedDrafts, isEmpty);
    });
  });
}
