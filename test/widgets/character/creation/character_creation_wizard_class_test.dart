//test/widgets/character/creation/character_creation_wizard_class_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/services/character_class_service.dart';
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
    String backgroundId = '',
    String characterClassId = '',
    int? startingHealthRoll,
    Map<String, int> attributes = const {},
  }) {
    return Character(
      // High enough for every talent of level 1, unless set lower.
      attributes: [
        for (final attribute in Character().attributes)
          attribute.copyWith(baseValue: attributes[attribute.name] ?? 3),
      ],
      creationStep: CharacterCreationStep.characterClass,
      health: startingHealthRoll == null
          ? null
          : CharacterHealth.starting(
              baseHealth:
                  CharacterClassService.findById(characterClassId)
                      ?.baseHealth ??
                  30,
              constitution: 0,
              roll: startingHealthRoll,
            ),
      info: CharacterInfo(
        race: race,
        gender: gender,
        backgroundId: backgroundId,
        characterClassId: characterClassId,
      ),
    );
  }

  Future<void> selectRogueTalent(WidgetTester tester) async {
    final talentOption = find.text('Scouting: Novice');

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
    testWidgets('updates weapon proficiencies when class changes', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'human'),
          onCharacterChanged: (character) {
            updatedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('Warrior'));
      await tester.pump();

      expect(updatedCharacter, isNotNull);
      expect(updatedCharacter!.weaponGroups, equals([WeaponGroup.brawling]));

      await tester.tap(find.text('Mage'));
      await tester.pump();

      expect(
        updatedCharacter!.weaponGroups,
        containsAll([WeaponGroup.brawling, WeaponGroup.staves]),
      );
      expect(updatedCharacter!.weaponGroups, isNot(contains(WeaponGroup.bows)));
    });

    testWidgets('includes additional weapon groups selected for Warrior', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'human'),
          onCharacterChanged: (character) {
            updatedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('Warrior'));
      await tester.pump();

      await selectClassOption(tester, 'Bows');
      await selectClassOption(tester, 'Bludgeoning Weapons');
      await selectClassOption(tester, 'Polearms');
      await selectClassOption(tester, 'Archery Style: Novice');
      await selectClassOption(tester, 'Dual Weapon Style: Novice');

      expect(updatedCharacter, isNotNull);
      expect(
        updatedCharacter!.weaponGroups,
        containsAll([
          WeaponGroup.brawling,
          WeaponGroup.bows,
          WeaponGroup.bludgeoningWeapons,
          WeaponGroup.polearms,
        ]),
      );
    });

    testWidgets('preserves additional weapon groups after selection updates', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'human'),
          onCharacterChanged: (character) {
            updatedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('Warrior'));
      await tester.pump();

      await selectClassOption(tester, 'Bows');
      await selectClassOption(tester, 'Bludgeoning Weapons');
      await selectClassOption(tester, 'Polearms');
      await selectClassOption(tester, 'Archery Style: Novice');
      await selectClassOption(tester, 'Dual Weapon Style: Novice');

      final initialProficiencies = updatedCharacter!.weaponGroups;

      // Update the class selection without changing the selected groups.
      await selectClassOption(tester, 'Archery Style: Novice');

      expect(
        updatedCharacter!.weaponGroups,
        containsAll([
          WeaponGroup.brawling,
          WeaponGroup.bows,
          WeaponGroup.bludgeoningWeapons,
          WeaponGroup.polearms,
        ]),
      );

      expect(
        updatedCharacter!.weaponGroups,
        isNot(contains(WeaponGroup.staves)),
      );

      expect(
        updatedCharacter!.weaponGroups.toSet(),
        equals(initialProficiencies.toSet()),
      );
    });

    testWidgets('does not duplicate weapon proficiencies', (tester) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'human'),
          onCharacterChanged: (character) {
            updatedCharacter = character;
          },
        ),
      );

      await tester.tap(find.text('Warrior'));
      await tester.pump();

      await selectClassOption(tester, 'Bows');
      await selectClassOption(tester, 'Bludgeoning Weapons');
      await selectClassOption(tester, 'Polearms');
      await selectClassOption(tester, 'Archery Style: Novice');
      await selectClassOption(tester, 'Dual Weapon Style: Novice');

      final proficiencies = updatedCharacter!.weaponGroups;

      expect(proficiencies.length, proficiencies.toSet().length);
    });

    testWidgets('displays only classes allowed by selected background', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'dwarf', backgroundId: 'duster'),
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
          character: createCharacter(race: 'human', backgroundId: 'apostate'),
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
        createTestWidget(character: createCharacter(race: 'human')),
      );

      expect(find.text('Warrior'), findsOneWidget);
      expect(find.text('Rogue'), findsOneWidget);
      expect(find.text('Mage'), findsOneWidget);
    });

    testWidgets('does not mark a class that is unavailable', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'dwarf',
            backgroundId: 'duster',
            characterClassId: 'warrior',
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
          character: createCharacter(race: 'dwarf', backgroundId: 'duster'),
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
          character: createCharacter(
            race: 'dwarf',
            backgroundId: 'duster',
            characterClassId: 'rogue',
            startingHealthRoll: 4,
          ),
        ),
      );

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

    testWidgets(
      'preserves selected class and talent when returning to Class step',
      (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            character: createCharacter(
              race: 'dwarf',
              backgroundId: 'duster',
              characterClassId: 'rogue',
              startingHealthRoll: 4,
            ),
          ),
        );

        await selectRogueTalent(tester);

        await tester.tap(find.text('NEXT'));
        await tester.pump();

        expect(find.text('Name and Appearances'), findsOneWidget);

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
            of: find.text('Scouting: Novice'),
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
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'warrior',
            startingHealthRoll: 4,
          ),
        ),
      );

      var nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);

      await selectClassOption(tester, 'Bows');
      await selectClassOption(tester, 'Archery Style: Novice');

      nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );
      expect(nextButton.onPressed, isNull);

      await selectClassOption(tester, 'Dual Weapon Style: Novice');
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
          createTestWidget(character: createCharacter(race: 'human')),
        );

        await tester.tap(find.text('Rogue'));
        await tester.pump();

        await selectClassOption(tester, 'Scouting: Novice');

        // Switch to Mage.
        await selectClassOption(tester, 'Mage');
        await selectClassOption(tester, 'Lore: Novice');

        // Switch back to Rogue and verify its selection.
        await selectClassOption(tester, 'Rogue');

        expect(getClassOptionChip(tester, 'Scouting: Novice').selected, isTrue);

        // Switch to Mage again and verify its selection.
        await selectClassOption(tester, 'Mage');

        expect(getClassOptionChip(tester, 'Lore: Novice').selected, isTrue);
      },
    );

    testWidgets('a talent without its requirements cannot be chosen', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'rogue',
            attributes: {'DEXTERITY': 2},
          ),
          onCharacterChanged: (character) => updatedCharacter = character,
        ),
      );

      expect(getClassOptionChip(tester, 'Thievery: Novice').onSelected, isNull);
      expect(
        getClassOptionChip(tester, 'Scouting: Novice').onSelected,
        isNotNull,
      );

      await selectClassOption(tester, 'Thievery: Novice');

      expect(updatedCharacter, isNull);
    });

    testWidgets('returning a weapon group drops the talent that needs it', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'warrior',
          ),
          onCharacterChanged: (character) => updatedCharacter = character,
        ),
      );

      expect(
        getClassOptionChip(tester, 'Archery Style: Novice').onSelected,
        isNull,
      );

      double top(String text) => tester.getTopLeft(find.text(text)).dy;

      expect(top('Archery Style: Novice'), greaterThan(top('Unavailable')));

      await selectClassOption(tester, 'Bows');

      // The talent moves to the available ones.
      expect(top('Archery Style: Novice'), lessThan(top('Unavailable')));

      await selectClassOption(tester, 'Archery Style: Novice');
      await selectClassOption(tester, 'Dual Weapon Style: Novice');

      List<String> talents() => updatedCharacter!.classSelection.selectionsFor(
        'warrior_initial_talents',
      );

      expect(talents(), ['archery_style', 'dual_weapon_style']);

      await selectClassOption(tester, 'Bows');

      expect(talents(), ['dual_weapon_style']);
    });

    testWidgets('a rogue who meets no requirements goes on without a talent', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'rogue',
            startingHealthRoll: 4,
            attributes: {'DEXTERITY': 1, 'COMMUNICATION': 0},
          ),
        ),
      );

      expect(
        find.text(
          'The character does not meet the requirements of any of these '
          'talents. You can continue without one.',
        ),
        findsOne,
      );
      expect(
        tester
            .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'NEXT'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('keeps NEXT disabled until starting Health is rolled', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(race: 'dwarf', backgroundId: 'duster'),
        ),
      );

      await tester.tap(find.text('Rogue'));
      await tester.pump();
      await selectRogueTalent(tester);

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
      expect(find.byTooltip('Roll starting health'), findsOneWidget);
    });

    testWidgets('discards the starting Health roll when the class changes', (
      tester,
    ) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'rogue',
            startingHealthRoll: 4,
          ),
          onCharacterChanged: (character) => updatedCharacter = character,
        ),
      );

      expect(find.text('Starting Health: 29.'), findsOneWidget);

      await tester.tap(find.text('Mage'));
      await tester.pump();

      expect(updatedCharacter!.health, isNull);
      expect(updatedCharacter!.combat.maxHealth, 30);
      expect(updatedCharacter!.combat.currentHealth, 30);
      expect(find.byTooltip('Roll starting health'), findsOneWidget);
    });

    testWidgets('keeps NEXT disabled for Mage until starting Mana is rolled', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'mage',
            startingHealthRoll: 4,
          ),
        ),
      );

      await selectClassOption(tester, 'Lore: Novice');

      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'NEXT'),
      );

      expect(nextButton.onPressed, isNull);
      expect(find.byTooltip('Roll starting mana'), findsOneWidget);
    });

    testWidgets(
      'Linguistics asks for a language and drops it with the talent',
      (tester) async {
        Character? updated;

        await tester.pumpWidget(
          createTestWidget(
            character: createCharacter(race: 'human', characterClassId: 'mage'),
            onCharacterChanged: (character) => updated = character,
          ),
        );

        expect(find.text('Antivan'), findsNothing);

        await selectClassOption(tester, 'Linguistics: Novice');
        expect(CharacterClassService.isSelectionComplete(updated!), isFalse);

        await selectClassOption(tester, 'Antivan');
        expect(CharacterClassService.selectedLanguages(updated!), ['antivan']);
        expect(CharacterClassService.isSelectionComplete(updated!), isTrue);

        // Another language takes the place of the first.
        await selectClassOption(tester, 'Qunlat');
        expect(CharacterClassService.selectedLanguages(updated!), ['qunlat']);

        await selectClassOption(tester, 'Lore: Novice');
        expect(CharacterClassService.selectedLanguages(updated!), isEmpty);
        expect(CharacterClassService.isSelectionComplete(updated!), isTrue);
        expect(find.text('Antivan'), findsNothing);
      },
    );

    testWidgets('a finished mage speaks the language of Linguistics', (
      tester,
    ) async {
      Character? completed;
      final mage = createCharacter(race: 'human', characterClassId: 'mage')
          .copyWith(
            creationStep: CharacterCreationStep.goalsAndRelationships,
            classSelection: CharacterClassSelection(
              powerSelections: const {
                'mage_initial_talent': ['linguistics'],
                CharacterClassService.talentLanguagesKey: ['qunlat'],
              },
            ),
          );

      await tester.pumpWidget(
        createTestWidget(
          character: mage,
          onCompleted: (character) => completed = character,
        ),
      );
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pump();

      final language = completed!.languages.single;
      expect(language.languageId, 'qunlat');
      expect(language.sources.single.type, CharacterLanguageSourceType.talent);
    });

    testWidgets('going back discards the starting Health roll', (tester) async {
      Character? updatedCharacter;

      await tester.pumpWidget(
        createTestWidget(
          character: createCharacter(
            race: 'human',
            characterClassId: 'rogue',
            startingHealthRoll: 4,
          ),
          onCharacterChanged: (character) => updatedCharacter = character,
        ),
      );

      await tester.tap(find.text('BACK'));
      await tester.pump();

      expect(updatedCharacter!.health, isNull);
      expect(updatedCharacter!.combat.maxHealth, 30);
    });
  });
}
