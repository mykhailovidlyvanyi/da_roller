//test/screens/character_selection_screen_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/screens/character_creation_screen.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/game_screen.dart';
import 'package:da_roller/services/character_file_service.dart';
import 'package:da_roller/services/character_json_codec.dart';

import '../services/fake_character_file_storage.dart';

void main() {
  const codec = CharacterJsonCodec();

  late FakeCharacterFileStorage storage;

  setUp(() {
    storage = FakeCharacterFileStorage();
  });

  Future<void> openScreen(WidgetTester tester, {DeviceHeroes? heroes}) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      UserPreferencesScope(
        controller: UserPreferencesController(),
        child: MaterialApp(
          home: CharacterSelectionScreen(
            fileService: CharacterFileService(storage: storage),
            heroes: heroes,
          ),
        ),
      ),
    );
  }

  testWidgets('lets others find the heroes of the device while it is there', (
    tester,
  ) async {
    final heroes = DeviceHeroes();
    await openScreen(tester, heroes: heroes);
    final hero = Character(
      status: CharacterStatus.completed,
      info: const CharacterInfo(name: 'Aria'),
    );
    storage.pickedBytes = Uint8List.fromList(utf8.encode(codec.encode(hero)));
    await tester.tap(find.text('IMPORT CHARACTER'));
    await tester.pumpAndSettle();
    // An imported character gets an id of its own.
    final id = tester.widget<GameScreen>(find.byType(GameScreen)).character!.id;
    expect(heroes.byId(id)?.info.name, 'Aria');
    expect(heroes.byId('nobody'), isNull);

    await tester.pumpWidget(const SizedBox());
    expect(heroes.source, isNull);
  });

  group('CharacterSelectionScreen - add character row', () {
    testWidgets('ends the character list with create on the left and '
        'import on the right', (tester) async {
      await openScreen(tester);

      final list = find.byType(ListView);
      final create = find.descendant(
        of: list,
        matching: find.text('CREATE NEW CHARACTER'),
      );
      final import = find.descendant(
        of: list,
        matching: find.text('IMPORT CHARACTER'),
      );

      expect(create, findsOneWidget);
      expect(import, findsOneWidget);
      expect(tester.getCenter(create).dy, tester.getCenter(import).dy);
      expect(
        tester.getCenter(create).dx,
        lessThan(tester.getCenter(import).dx),
      );

      final lastCard = tester.getBottomLeft(find.byType(Card).last);
      expect(tester.getTopLeft(create).dy, greaterThan(lastCard.dy));
    });

    testWidgets('create opens the character creation screen', (tester) async {
      await openScreen(tester);

      await tester.tap(find.text('CREATE NEW CHARACTER'));
      await tester.pumpAndSettle();

      expect(find.byType(CharacterCreationScreen), findsOneWidget);
    });

    testWidgets('import adds the character to the list and opens it', (
      tester,
    ) async {
      storage.pickedBytes = codec.encodeBytes(
        Character(
          creationStep: CharacterCreationStep.race,
          info: const CharacterInfo(name: 'Merrill'),
        ),
      );

      await openScreen(tester);
      await tester.tap(find.text('IMPORT CHARACTER'));
      await tester.pumpAndSettle();

      // A draft opens on its creation step.
      expect(find.byType(CharacterCreationScreen), findsOneWidget);

      Navigator.of(tester.element(find.byType(CharacterCreationScreen))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Merrill'), findsOneWidget);
    });

    testWidgets('import tells the player when the file is not a character '
        'file', (tester) async {
      storage.pickedBytes = Uint8List.fromList(utf8.encode('{"a": 1}'));

      await openScreen(tester);
      await tester.tap(find.text('IMPORT CHARACTER'));
      await tester.pumpAndSettle();

      expect(
        find.text('This is not a character file or it is damaged'),
        findsOneWidget,
      );
      expect(find.byType(CharacterCreationScreen), findsNothing);
    });

    testWidgets('import does nothing when the dialog is cancelled', (
      tester,
    ) async {
      await openScreen(tester);
      final cards = tester.widgetList(find.byType(Card)).length;

      await tester.tap(find.text('IMPORT CHARACTER'));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsNWidgets(cards));
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
