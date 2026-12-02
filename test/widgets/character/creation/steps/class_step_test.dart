//test/widgets/character/creation/steps/class_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/widgets/character/creation/steps/class_step.dart';

void main() {
  Widget createTestWidget({
    required List<String> availableClasses,
    String selectedClass = '',
    CharacterClassSelection? classSelection,
    ValueChanged<String>? onSelectClass,
    ValueChanged<CharacterClassSelection>? onClassSelectionChanged,
    ValueChanged<List<WeaponGroup>>? onWeaponProficienciesChanged,
  }) {
    var currentSelection = classSelection ?? CharacterClassSelection();

    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            return ClassStep(
              availableClasses: availableClasses,
              selectedClass: selectedClass,
              onWeaponProficienciesChanged:
                  onWeaponProficienciesChanged ?? (_) {},
              classSelection: currentSelection,
              onSelectClass: onSelectClass ?? (_) {},
              onClassSelectionChanged: (selection) {
                setState(() {
                  currentSelection = selection;
                });

                onClassSelectionChanged?.call(selection);
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> tapOption(WidgetTester tester, String option) async {
    final finder = find.text(option);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }

  group('ClassStep', () {
    group('Class list', () {
      testWidgets('displays all available classes', (tester) async {
        await tester.pumpWidget(
          createTestWidget(availableClasses: ['warrior', 'rogue', 'mage']),
        );

        expect(find.text('Warrior'), findsOneWidget);
        expect(find.text('Rogue'), findsOneWidget);
        expect(find.text('Mage'), findsOneWidget);
      });

      testWidgets('displays only available classes', (tester) async {
        await tester.pumpWidget(createTestWidget(availableClasses: ['rogue']));

        expect(find.text('Rogue'), findsOneWidget);
        expect(find.text('Warrior'), findsNothing);
        expect(find.text('Mage'), findsNothing);
      });

      testWidgets('marks selected class', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior', 'rogue', 'mage'],
            selectedClass: 'mage',
          ),
        );

        final selectedTile = tester.widget<ListTile>(
          find.ancestor(
            of: find.text('Mage').first,
            matching: find.byType(ListTile),
          ),
        );

        expect(selectedTile.selected, isTrue);
        expect(selectedTile.trailing, isA<Icon>());
        expect((selectedTile.trailing as Icon).icon, Icons.check);
      });

      testWidgets('does not mark any class when none is selected', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(availableClasses: ['warrior', 'rogue', 'mage']),
        );

        final tiles = tester.widgetList<ListTile>(find.byType(ListTile));

        expect(tiles.every((tile) => tile.selected != true), isTrue);
      });

      testWidgets('calls onSelectClass when a class is tapped', (tester) async {
        String? selectedClass;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior', 'rogue', 'mage'],
            onSelectClass: (value) => selectedClass = value,
          ),
        );

        await tester.tap(find.text('Rogue'));

        expect(selectedClass, 'rogue');
      });

      testWidgets('displays empty state when no classes are available', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget(availableClasses: []));

        expect(find.text('No classes available.'), findsOneWidget);
        expect(find.byType(ListTile), findsNothing);
      });
    });

    group('Warrior talent selection', () {
      testWidgets(
        'replaces the oldest selected talent when the selection limit is reached',
        (tester) async {
          CharacterClassSelection? updatedSelection;

          await tester.pumpWidget(
            createTestWidget(
              availableClasses: ['warrior'],
              selectedClass: 'warrior',
              onClassSelectionChanged: (value) {
                updatedSelection = value;
              },
            ),
          );

          await tapOption(tester, 'Archery Style');

          expect(updatedSelection!.selectionsFor('Warrior Initial Talents'), [
            'archery_style',
          ]);

          await tapOption(tester, 'Dual Weapon Style');

          expect(updatedSelection!.selectionsFor('Warrior Initial Talents'), [
            'archery_style',
            'dual_weapon_style',
          ]);

          await tapOption(tester, 'Single Weapon Style');

          expect(updatedSelection!.selectionsFor('Warrior Initial Talents'), [
            'dual_weapon_style',
            'single_weapon_style',
          ]);
        },
      );

      testWidgets('deselects a selected talent when tapped again', (
        tester,
      ) async {
        CharacterClassSelection? updatedSelection;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior'],
            selectedClass: 'warrior',
            onClassSelectionChanged: (value) {
              updatedSelection = value;
            },
          ),
        );

        await tapOption(tester, 'Archery Style');
        await tapOption(tester, 'Dual Weapon Style');
        await tapOption(tester, 'Archery Style');

        expect(updatedSelection!.selectionsFor('Warrior Initial Talents'), [
          'dual_weapon_style',
        ]);
      });
    });

    group('Rogue talent selection', () {
      testWidgets('replaces the previous talent with the new selection', (
        tester,
      ) async {
        CharacterClassSelection? updatedSelection;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['rogue'],
            selectedClass: 'rogue',
            onClassSelectionChanged: (value) {
              updatedSelection = value;
            },
          ),
        );

        await tapOption(tester, 'Scouting');

        expect(updatedSelection!.selectionsFor('Rogue Initial Talent'), [
          'scouting',
        ]);

        await tapOption(tester, 'Contacts');

        expect(updatedSelection!.selectionsFor('Rogue Initial Talent'), [
          'contacts',
        ]);
      });

      testWidgets('allows deselecting the selected talent', (tester) async {
        CharacterClassSelection? updatedSelection;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['rogue'],
            selectedClass: 'rogue',
            onClassSelectionChanged: (value) {
              updatedSelection = value;
            },
          ),
        );

        await tapOption(tester, 'Scouting');
        await tapOption(tester, 'Scouting');

        expect(
          updatedSelection!.selectionsFor('Rogue Initial Talent'),
          isEmpty,
        );
      });
    });

    group('Mage talent selection', () {
      testWidgets('replaces the previous talent with the new selection', (
        tester,
      ) async {
        CharacterClassSelection? updatedSelection;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['mage'],
            selectedClass: 'mage',
            onClassSelectionChanged: (value) {
              updatedSelection = value;
            },
          ),
        );

        await tapOption(tester, 'Knowledge');

        expect(updatedSelection!.selectionsFor('Mage Initial Talent'), [
          'knowledge',
        ]);

        await tapOption(tester, 'Linguistics');

        expect(updatedSelection!.selectionsFor('Mage Initial Talent'), [
          'linguistics',
        ]);
      });

      testWidgets('displays Surgery instead of the old Chirurgy name', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(availableClasses: ['mage'], selectedClass: 'mage'),
        );

        expect(find.text('Surgery'), findsOneWidget);
        expect(find.text('Chirurgy'), findsNothing);
      });

      testWidgets('allows deselecting the selected talent', (tester) async {
        CharacterClassSelection? updatedSelection;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['mage'],
            selectedClass: 'mage',
            onClassSelectionChanged: (value) {
              updatedSelection = value;
            },
          ),
        );

        await tapOption(tester, 'Knowledge');
        await tapOption(tester, 'Knowledge');

        expect(updatedSelection!.selectionsFor('Mage Initial Talent'), isEmpty);
      });
    });

    group('Warrior weapon group selection', () {
      testWidgets(
        'replaces the oldest selected weapon group when the limit is reached',
        (tester) async {
          CharacterClassSelection? updatedSelection;

          await tester.pumpWidget(
            createTestWidget(
              availableClasses: ['warrior'],
              selectedClass: 'warrior',
              onClassSelectionChanged: (value) {
                updatedSelection = value;
              },
            ),
          );

          await tapOption(tester, 'Bows');
          await tapOption(tester, 'Bludgeoning Weapons');
          await tapOption(tester, 'Polearms');

          expect(updatedSelection!.additionalWeaponGroups, [
            WeaponGroup.bows,
            WeaponGroup.bludgeoningWeapons,
            WeaponGroup.polearms,
          ]);

          await tapOption(tester, 'Staves');

          expect(updatedSelection!.additionalWeaponGroups, [
            WeaponGroup.bludgeoningWeapons,
            WeaponGroup.polearms,
            WeaponGroup.staves,
          ]);
        },
      );

      testWidgets('deselects a selected weapon group when tapped again', (
        tester,
      ) async {
        CharacterClassSelection? updatedSelection;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior'],
            selectedClass: 'warrior',
            onClassSelectionChanged: (value) {
              updatedSelection = value;
            },
          ),
        );

        await tapOption(tester, 'Bows');
        await tapOption(tester, 'Bows');

        expect(updatedSelection!.additionalWeaponGroups, isEmpty);
      });

      testWidgets(
        'does not offer automatically granted Brawling as a selection',
        (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              availableClasses: ['warrior'],
              selectedClass: 'warrior',
            ),
          );

          expect(find.text('Brawling'), findsOneWidget);
          expect(
            find.ancestor(
              of: find.text('Brawling'),
              matching: find.byType(FilterChip),
            ),
            findsNothing,
          );
        },
      );
    });
  });
}
