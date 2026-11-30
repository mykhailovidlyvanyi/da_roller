//test/widgets/character/creation/character_creation_wizard_class_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_info.dart';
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

  Character createCharacter({
    String race = '',
    String gender = '',
    String background = '',
    String characterClass = '',
  }) {
    return Character(
      creationStepId: 'class',
      info: CharacterInfo(
        race: race,
        gender: gender,
        background: background,
        characterClass: characterClass,
      ),
    );
  }

  group('CharacterCreationWizard - Class step', () {
    testWidgets('displays only classes allowed by selected background', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      expect(find.text('Class'), findsOneWidget);
      expect(find.text('Rogue'), findsOneWidget);
      expect(find.text('Warrior'), findsNothing);
      expect(find.text('Mage'), findsNothing);
    });

    testWidgets('displays classes allowed by background for selected race', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Human', background: 'Apostate'),
        ),
      );

      expect(find.text('Mage'), findsOneWidget);
      expect(find.text('Warrior'), findsNothing);
      expect(find.text('Rogue'), findsNothing);
    });

    testWidgets('uses global classes when no background is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(character: createCharacter(race: 'Human')),
      );

      expect(find.text('Warrior'), findsOneWidget);
      expect(find.text('Rogue'), findsOneWidget);
      expect(find.text('Mage'), findsOneWidget);
    });

    testWidgets('does not mark a class that is unavailable', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'Dwarf',
            background: 'Dust Dwarf',
            characterClass: 'Warrior',
          ),
        ),
      );

      final tiles = tester.widgetList<ListTile>(find.byType(ListTile));

      expect(tiles.every((tile) => tile.selected != true), isTrue);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('disables NEXT when no class is selected', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
    });

    testWidgets('enables NEXT after selecting an available class', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      await tester.tap(find.text('Rogue'));
      await tester.pump();

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);
    });

    testWidgets('moves to Defence and Speed after selecting a class', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      await tester.tap(find.text('Rogue'));
      await tester.pump();

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(find.text('Defence and Speed'), findsOneWidget);
    });

    testWidgets('preserves selected class when returning to Class step', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      await tester.tap(find.text('Rogue'));
      await tester.pump();

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(find.text('Class'), findsOneWidget);

      final selectedTile = tester.widget<ListTile>(
        find.ancestor(of: find.text('Rogue'), matching: find.byType(ListTile)),
      );

      expect(selectedTile.selected, isTrue);
      expect(selectedTile.trailing, isA<Icon>());
      expect((selectedTile.trailing as Icon).icon, Icons.check);
    });
  });
}
