//test/widgets/character/export_character_button_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/widgets/character/export_character_button.dart';

import '../../services/fake_character_file_storage.dart';

void main() {
  late FakeCharacterFileStorage storage;

  setUp(() {
    storage = FakeCharacterFileStorage();
  });

  Future<void> tapExport(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExportCharacterButton(
            character: Character(info: const CharacterInfo(name: 'Merrill')),
            fileService: CharacterFileService(storage: storage),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Export character'));
    await tester.pumpAndSettle();
  }

  group('ExportCharacterButton', () {
    testWidgets('saves the character and says so', (tester) async {
      await tapExport(tester);

      expect(storage.savedFiles.keys, ['Merrill.json']);
      expect(find.text('Character saved to a file'), findsOneWidget);
    });

    testWidgets('says nothing when the dialog is cancelled', (tester) async {
      storage.savesFiles = false;

      await tapExport(tester);

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('tells the player when the file cannot be saved', (
      tester,
    ) async {
      storage.saveError = Exception('disk full');

      await tapExport(tester);

      expect(find.textContaining('Could not save the file'), findsOneWidget);
    });
  });
}
