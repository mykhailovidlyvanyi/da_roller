//test/screens/character_creation_screen_import_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/screens/character_creation_screen.dart';
import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/services/character_json_codec.dart';

import '../services/fake_character_file_storage.dart';

void main() {
  const codec = CharacterJsonCodec();

  late FakeCharacterFileStorage storage;
  late List<Character> savedDrafts;

  // What the creation screen returned when it closed.
  late Character? result;

  setUp(() {
    storage = FakeCharacterFileStorage();
    savedDrafts = [];
    result = null;
  });

  // Opens the creation screen on the Race step from a home page.
  Future<void> openScreen(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push(
                  MaterialPageRoute<Character>(
                    builder: (_) => CharacterCreationScreen(
                      character: Character(
                        creationStep: CharacterCreationStep.race,
                      ),
                      onSaveDraft: savedDrafts.add,
                      fileService: CharacterFileService(storage: storage),
                    ),
                  ),
                );
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
  }

  Future<void> tapImport(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Import character'));
    await tester.pumpAndSettle();
  }

  group('CharacterCreationScreen - import', () {
    testWidgets('leaves the screen with the imported character', (
      tester,
    ) async {
      final character = Character(
        status: CharacterStatus.completed,
        level: 3,
        info: const CharacterInfo(name: 'Merrill'),
      );
      storage.pickedBytes = codec.encodeBytes(character);

      await openScreen(tester);
      await tapImport(tester);

      expect(find.byType(CharacterCreationScreen), findsNothing);
      expect(result?.info.name, 'Merrill');
      expect(result?.level, 3);
      expect(result?.status, CharacterStatus.completed);
    });

    testWidgets('keeps the creation step of an imported draft', (tester) async {
      storage.pickedBytes = codec.encodeBytes(
        Character(creationStep: CharacterCreationStep.background),
      );

      await openScreen(tester);
      await tapImport(tester);

      expect(result?.status, CharacterStatus.draft);
      expect(result?.creationStep, CharacterCreationStep.background);
    });

    testWidgets('stays on the screen when the dialog is cancelled', (
      tester,
    ) async {
      await openScreen(tester);
      await tapImport(tester);

      expect(find.byType(CharacterCreationScreen), findsOneWidget);
      expect(result, isNull);
    });

    testWidgets('tells the player when the file is not a character file', (
      tester,
    ) async {
      storage.pickedBytes = Uint8List.fromList(utf8.encode('{"a": 1}'));

      await openScreen(tester);
      await tapImport(tester);

      expect(find.byType(CharacterCreationScreen), findsOneWidget);
      expect(
        find.text('This is not a character file or it is damaged'),
        findsOneWidget,
      );
    });

    testWidgets('offers to save unsaved changes before importing', (
      tester,
    ) async {
      storage.pickedBytes = codec.encodeBytes(
        Character(info: const CharacterInfo(name: 'Merrill')),
      );

      await openScreen(tester);
      await tester.tap(find.text('Elf'));
      await tester.pump();
      await tapImport(tester);

      expect(find.text('Save draft?'), findsOneWidget);

      await tester.tap(find.text('SAVE DRAFT'));
      await tester.pumpAndSettle();

      expect(savedDrafts, hasLength(1));
      expect(result?.info.name, 'Merrill');
    });
  });

  group('CharacterCreationScreen - export', () {
    testWidgets('saves the character being created to a file', (tester) async {
      await openScreen(tester);

      await tester.tap(find.byTooltip('Export character'));
      await tester.pumpAndSettle();

      expect(storage.savedFiles.keys, ['character.json']);
      expect(find.text('Character saved to a file'), findsOneWidget);
    });
  });
}
