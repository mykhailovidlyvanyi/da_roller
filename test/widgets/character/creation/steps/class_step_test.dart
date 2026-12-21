//test/widgets/character/creation/steps/class_step_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/widgets/character/creation/steps/class_step.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

void main() {
  Widget createTestWidget({
    required List<String> availableClasses,
    String selectedClass = '',
    CharacterClassSelection? classSelection,
    ValueChanged<String>? onSelectClass,
    ValueChanged<CharacterClassSelection>? onClassSelectionChanged,
    CharacterHealth? health,
    bool isRolling = false,
    VoidCallback? onRollStartingHealth,
    CharacterMana? mana,
    VoidCallback? onRollStartingMana,
  }) {
    var currentSelection = classSelection ?? CharacterClassSelection();

    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            return ClassStep(
              availableClasses: availableClasses,
              selectedClass: selectedClass,
              classSelection: currentSelection,
              character: Character(),
              availableOptionsOf: (power) => power.selectionOptions,
              requiredOptionCountOf: (power) => power.selectionCount,
              onSelectClass: onSelectClass ?? (_) {},
              onClassSelectionChanged: (selection) {
                setState(() {
                  currentSelection = selection;
                });

                onClassSelectionChanged?.call(selection);
              },
              health: health,
              isRolling: isRolling,
              onRollStartingHealth: onRollStartingHealth ?? () {},
              mana: mana,
              onRollStartingMana: onRollStartingMana ?? () {},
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

  // Hidden status lines stay in the tree to keep their height, so a
  // line counts as shown only when its Visibility is visible.
  bool isShown(WidgetTester tester, Finder text) {
    expect(text, findsOneWidget);

    return tester
        .widget<Visibility>(
          find.ancestor(of: text, matching: find.byType(Visibility)).first,
        )
        .visible;
  }

  Finder statusOf(Finder text) {
    return find.ancestor(of: text, matching: find.byType(CreationChoiceStatus));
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

          await tapOption(tester, 'Archery Style: Novice');

          expect(updatedSelection!.selectionsFor('warrior_initial_talents'), [
            'archery_style',
          ]);

          await tapOption(tester, 'Dual Weapon Style: Novice');

          expect(updatedSelection!.selectionsFor('warrior_initial_talents'), [
            'archery_style',
            'dual_weapon_style',
          ]);

          await tapOption(tester, 'Single Weapon Style: Novice');

          expect(updatedSelection!.selectionsFor('warrior_initial_talents'), [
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

        await tapOption(tester, 'Archery Style: Novice');
        await tapOption(tester, 'Dual Weapon Style: Novice');
        await tapOption(tester, 'Archery Style: Novice');

        expect(updatedSelection!.selectionsFor('warrior_initial_talents'), [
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

        await tapOption(tester, 'Scouting: Novice');

        expect(updatedSelection!.selectionsFor('rogue_initial_talent'), [
          'scouting',
        ]);

        await tapOption(tester, 'Contacts: Novice');

        expect(updatedSelection!.selectionsFor('rogue_initial_talent'), [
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

        await tapOption(tester, 'Scouting: Novice');
        await tapOption(tester, 'Scouting: Novice');

        expect(
          updatedSelection!.selectionsFor('rogue_initial_talent'),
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

        await tapOption(tester, 'Lore: Novice');

        expect(updatedSelection!.selectionsFor('mage_initial_talent'), [
          'knowledge',
        ]);

        await tapOption(tester, 'Linguistics: Novice');

        expect(updatedSelection!.selectionsFor('mage_initial_talent'), [
          'linguistics',
        ]);
      });

      testWidgets('displays the Surgery talent', (tester) async {
        await tester.pumpWidget(
          createTestWidget(availableClasses: ['mage'], selectedClass: 'mage'),
        );

        expect(find.text('Surgery: Novice'), findsOneWidget);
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

        await tapOption(tester, 'Lore: Novice');
        await tapOption(tester, 'Lore: Novice');

        expect(updatedSelection!.selectionsFor('mage_initial_talent'), isEmpty);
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

      testWidgets('shows automatically granted Brawling checked and disabled', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior'],
            selectedClass: 'warrior',
          ),
        );

        final brawling = tester.widget<FilterChip>(
          find.byKey(const ValueKey('weapon-group-brawling')),
        );

        expect(brawling.selected, isTrue);
        expect(brawling.onSelected, isNull);
        expect(
          find.ancestor(
            of: find.byKey(const ValueKey('weapon-group-brawling')),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Tooltip &&
                  widget.message == 'You already know this weapon group.',
            ),
          ),
          findsOne,
        );
      });
    });
    group('Choice status', () {
      testWidgets('asks to choose weapon groups until all are selected', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior'],
            selectedClass: 'warrior',
          ),
        );

        final pending = find.text(
          'Choose 3 additional weapon groups to continue (0/3 selected).',
        );
        final status = statusOf(pending);
        final pendingHeight = tester.getSize(status).height;

        expect(isShown(tester, pending), isTrue);
        expect(isShown(tester, find.text('Weapon groups selected.')), isFalse);

        await tapOption(tester, 'Bows');
        await tapOption(tester, 'Bludgeoning Weapons');

        expect(
          isShown(
            tester,
            find.text(
              'Choose 3 additional weapon groups to continue (2/3 selected).',
            ),
          ),
          isTrue,
        );
        expect(isShown(tester, find.text('Weapon groups selected.')), isFalse);

        await tapOption(tester, 'Polearms');

        expect(isShown(tester, find.text('Weapon groups selected.')), isTrue);
        expect(
          isShown(
            tester,
            find.text(
              'Choose 3 additional weapon groups to continue (3/3 selected).',
            ),
          ),
          isFalse,
        );
        expect(
          tester.getSize(statusOf(find.text('Weapon groups selected.'))).height,
          pendingHeight,
        );
      });

      testWidgets('asks to choose power options until all are selected', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['warrior'],
            selectedClass: 'warrior',
          ),
        );

        expect(
          isShown(
            tester,
            find.text('Choose 2 options to continue (0/2 selected).'),
          ),
          isTrue,
        );
        expect(isShown(tester, find.text('Options selected.')), isFalse);

        await tapOption(tester, 'Archery Style: Novice');

        expect(isShown(tester, find.text('Options selected.')), isFalse);

        await tapOption(tester, 'Dual Weapon Style: Novice');

        expect(isShown(tester, find.text('Options selected.')), isTrue);
        expect(
          isShown(
            tester,
            find.text('Choose 2 options to continue (2/2 selected).'),
          ),
          isFalse,
        );
      });

      testWidgets('shows the single option status for a one-option power', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(availableClasses: ['rogue'], selectedClass: 'rogue'),
        );

        final pending = find.text(
          'Choose 1 option to continue (0/1 selected).',
        );
        final pendingHeight = tester.getSize(statusOf(pending)).height;

        expect(isShown(tester, pending), isTrue);
        expect(isShown(tester, find.text('Option selected.')), isFalse);

        await tapOption(tester, 'Scouting: Novice');

        expect(isShown(tester, find.text('Option selected.')), isTrue);
        expect(
          tester.getSize(statusOf(find.text('Option selected.'))).height,
          pendingHeight,
        );

        await tapOption(tester, 'Scouting: Novice');

        expect(
          isShown(
            tester,
            find.text('Choose 1 option to continue (0/1 selected).'),
          ),
          isTrue,
        );
        expect(isShown(tester, find.text('Option selected.')), isFalse);
      });
    });

    group('Starting Health roll', () {
      Finder rollButton() {
        return find.ancestor(
          of: find.byType(DiceEmojis),
          matching: find.byType(ElevatedButton),
        );
      }

      testWidgets('asks to roll the class Health die before the roll', (
        tester,
      ) async {
        var rollCount = 0;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['rogue'],
            selectedClass: 'rogue',
            onRollStartingHealth: () => rollCount++,
          ),
        );

        expect(find.text('25 + Constitution + 1d6'), findsOneWidget);
        expect(
          isShown(
            tester,
            find.text(
              'Roll 1d6 to determine your starting Health and continue.',
            ),
          ),
          isTrue,
        );
        expect(find.text('🎲'), findsOneWidget);

        await tester.ensureVisible(rollButton());
        await tester.tap(rollButton());
        await tester.pump();

        expect(rollCount, 1);
      });

      testWidgets('shows the kept parts of the starting Health', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['rogue'],
            selectedClass: 'rogue',
            health: CharacterHealth.starting(
              baseHealth: 25,
              constitution: 3,
              roll: 4,
            ),
          ),
        );

        expect(find.text('25 + Constitution (3) + 1d6 (4)'), findsOneWidget);
        expect(isShown(tester, find.text('Starting Health: 32.')), isTrue);
        expect(tester.widget<ElevatedButton>(rollButton()).onPressed, isNull);
      });

      testWidgets('disables the roll while dice are rolling', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['mage'],
            selectedClass: 'mage',
            isRolling: true,
          ),
        );

        expect(
          tester
              .widgetList<ElevatedButton>(rollButton())
              .map((button) => button.onPressed),
          everyElement(isNull),
        );
      });
    });

    group('Starting Mana roll', () {
      Finder manaRollButton() {
        return find.ancestor(
          of: find.byTooltip('Roll starting mana'),
          matching: find.byType(Tooltip),
        );
      }

      testWidgets('classes without Mana show no Mana roll', (tester) async {
        await tester.pumpWidget(
          createTestWidget(availableClasses: ['rogue'], selectedClass: 'rogue'),
        );

        expect(find.byTooltip('Roll starting mana'), findsNothing);
        expect(find.textContaining('Mana'), findsNothing);
      });

      testWidgets('asks Mage to roll the Mana die before the roll', (
        tester,
      ) async {
        var rollCount = 0;

        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['mage'],
            selectedClass: 'mage',
            onRollStartingMana: () => rollCount++,
          ),
        );

        expect(find.text('10 + Magic + 1d6'), findsOneWidget);
        expect(
          isShown(
            tester,
            find.text('Roll 1d6 to determine your starting Mana and continue.'),
          ),
          isTrue,
        );

        final button = find.descendant(
          of: manaRollButton().first,
          matching: find.byType(ElevatedButton),
        );

        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();

        expect(rollCount, 1);
      });

      testWidgets('places Mana right of Health on wide screens', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          createTestWidget(availableClasses: ['mage'], selectedClass: 'mage'),
        );

        final health = tester.getRect(find.text('20 + Constitution + 1d6'));
        final mana = tester.getRect(find.text('10 + Magic + 1d6'));

        // The same row: the formulas overlap vertically, even when the
        // longer one wraps.
        expect(mana.top, lessThan(health.bottom));
        expect(mana.bottom, greaterThan(health.top));
        expect(mana.left, greaterThan(health.right));
      });

      testWidgets('places Mana below Health on narrow screens', (tester) async {
        tester.view.physicalSize = const Size(360, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          createTestWidget(availableClasses: ['mage'], selectedClass: 'mage'),
        );

        final health = tester.getTopLeft(find.text('20 + Constitution + 1d6'));
        final mana = tester.getTopLeft(find.text('10 + Magic + 1d6'));

        expect(mana.dy, greaterThan(health.dy));
        expect(mana.dx, health.dx);
      });

      testWidgets('shows the kept parts of the starting Mana', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            availableClasses: ['mage'],
            selectedClass: 'mage',
            mana: CharacterMana.starting(baseMana: 10, magic: 3, roll: 5),
          ),
        );

        expect(find.text('10 + Magic (3) + 1d6 (5)'), findsOneWidget);
        expect(isShown(tester, find.text('Starting Mana: 18.')), isTrue);
        expect(find.byTooltip('Starting mana already rolled'), findsOneWidget);
      });
    });
  });
}
