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

  Future<void> selectRogueTalent(WidgetTester tester) async {
    final talentOption = find.text('Scouting');

    await tester.ensureVisible(talentOption);
    await tester.tap(talentOption);
    await tester.pump();
  }

  Future<void> selectClassOption(WidgetTester tester, String option) async {
    final finder = find.text(option);

    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }

  FilterChip getClassOptionChip(WidgetTester tester, String option) {
    return tester.widget<FilterChip>(
      find.ancestor(of: find.text(option), matching: find.byType(FilterChip)),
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

    testWidgets('keeps NEXT disabled until required class choices are made', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      await tester.tap(find.text('Rogue'));
      await tester.pump();

      var nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);

      await selectRogueTalent(tester);

      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);
    });

    testWidgets('moves to Defence and Speed after completing class selection', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
        ),
      );

      await tester.tap(find.text('Rogue'));
      await tester.pump();

      await selectRogueTalent(tester);

      await tester.tap(find.text('NEXT'));
      await tester.pump();

      expect(find.text('Defence and Speed'), findsOneWidget);
    });

    testWidgets(
      'preserves selected class and talent when returning to Class step',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            character: createCharacter(race: 'Dwarf', background: 'Dust Dwarf'),
          ),
        );

        await tester.tap(find.text('Rogue'));
        await tester.pump();

        await selectRogueTalent(tester);

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        await tester.tap(find.text('BACK'));
        await tester.pump();

        expect(find.text('Class'), findsOneWidget);

        final selectedTile = tester.widget<ListTile>(
          find.ancestor(
            of: find.text('Rogue'),
            matching: find.byType(ListTile),
          ),
        );

        expect(selectedTile.selected, isTrue);
        expect(selectedTile.trailing, isA<Icon>());
        expect((selectedTile.trailing as Icon).icon, Icons.check);

        final scoutingChip = tester.widget<FilterChip>(
          find.ancestor(
            of: find.text('Scouting'),
            matching: find.byType(FilterChip),
          ),
        );

        expect(scoutingChip.selected, isTrue);
      },
    );

    testWidgets('requires three weapon groups and two talents for Warrior', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(character: createCharacter(race: 'Human')),
      );

      await tester.tap(find.text('Warrior'));
      await tester.pump();

      var nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);

      await selectClassOption(tester, 'Style of Archery');

      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );
      expect(nextButton.onPressed, isNull);

      await selectClassOption(tester, 'Dual Weapon Style');
      await selectClassOption(tester, 'Bows');
      await selectClassOption(tester, 'Bludgeoning Weapons');

      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );
      expect(nextButton.onPressed, isNull);

      await selectClassOption(tester, 'Polearms');

      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNotNull);
    });

    testWidgets(
      'preserves separate talent selections when switching between classes',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(character: createCharacter(race: 'Human')),
        );

        await tester.tap(find.text('Rogue'));
        await tester.pump();

        await selectClassOption(tester, 'Scouting');

        // Switch to Mage.
        await selectClassOption(tester, 'Mage');
        await selectClassOption(tester, 'Knowledge');

        // Switch back to Rogue and verify its selection.
        await selectClassOption(tester, 'Rogue');

        expect(getClassOptionChip(tester, 'Scouting').selected, isTrue);

        // Switch to Mage again and verify its selection.
        await selectClassOption(tester, 'Mage');

        expect(getClassOptionChip(tester, 'Knowledge').selected, isTrue);
      },
    );
  });
}
