//test/widgets/character/attributes/attribute_card_test.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/widgets/character/attributes/attribute_card.dart';
import 'package:da_roller/widgets/common/pulsing_highlight.dart';

void main() {
  Widget createTestWidget({
    required CharacterAttribute attribute,
    ValueChanged<CharacterAttribute>? onChanged,
    ValueChanged<DiceRoll>? onRoll,
    AttributeAnimationController? animationController,
    CharacterInfo? info,
    bool readOnly = false,
    bool canRoll = true,
    int rollPenalty = 0,
    TestHighlight testHighlight = TestHighlight.none,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 400,
          height: 120,
          child: AttributeCard(
            attribute: attribute,
            onChanged: onChanged ?? (_) {},
            onRoll: onRoll ?? (_) {},
            animationController: animationController,
            info: info,
            readOnly: readOnly,
            canRoll: canRoll,
            rollPenalty: rollPenalty,
            testHighlight: testHighlight,
          ),
        ),
      ),
    );
  }

  Color? animatedTextColor(WidgetTester tester, String text) {
    final finder = find.ancestor(
      of: find.text(text),
      matching: find.byType(AnimatedDefaultTextStyle),
    );

    return tester.widget<AnimatedDefaultTextStyle>(finder.first).style.color;
  }

  group('AttributeCard', () {
    group('a test asked of the hero', () {
      final constitution = CharacterAttribute(
        name: 'CONSTITUTION',
        baseValue: 2,
        focuses: [CharacterFocusAssignment.manual('constitution_stamina')],
      );

      bool lit(WidgetTester tester, String key) =>
          tester.widget<PulsingHighlight>(find.byKey(ValueKey(key))).isOn;

      testWidgets('lights the focus the hero has, not the value', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            attribute: constitution,
            testHighlight: const TestHighlight(
              focusIds: {'constitution_stamina'},
            ),
          ),
        );
        await tester.pump();

        expect(
          lit(tester, 'attribute-highlight-focus-constitution_stamina'),
          isTrue,
        );
        expect(lit(tester, 'attribute-highlight-value-CONSTITUTION'), isFalse);
      });

      testWidgets('lights the value when the hero lacks the focus', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            attribute: constitution,
            testHighlight: const TestHighlight(attributes: {'CONSTITUTION'}),
          ),
        );
        await tester.pump();

        expect(lit(tester, 'attribute-highlight-value-CONSTITUTION'), isTrue);
        expect(
          lit(tester, 'attribute-highlight-focus-constitution_stamina'),
          isFalse,
        );
      });
    });

    testWidgets('displays attribute name and value', (tester) async {
      const attribute = CharacterAttribute(name: 'STRENGTH', baseValue: 3);

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('STRENGTH'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('displays default value', (tester) async {
      const attribute = CharacterAttribute(name: 'STRENGTH');

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('displays focus when provided', (tester) async {
      final attribute = CharacterAttribute(
        name: 'STRENGTH',
        focuses: [CharacterFocusAssignment.manual('strength_axes')],
      );

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('Axes'), findsOneWidget);
    });

    testWidgets('displays placeholder when focus is empty', (tester) async {
      const attribute = CharacterAttribute(name: 'STRENGTH');

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('No focuses yet'), findsOneWidget);
    });

    testWidgets('calls onRoll with attribute DiceRoll', (tester) async {
      DiceRoll? receivedRoll;

      const attribute = CharacterAttribute(name: 'STRENGTH', baseValue: 4);

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      await tester.tap(find.text('4'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll, isNotNull);
      expect(receivedRoll!.type, DiceRollType.attribute);
      expect(receivedRoll!.diceCount, 3);
      expect(receivedRoll!.modifier, 4);
      expect(receivedRoll!.modifierLabel, 'Attribute');
    });

    testWidgets('takes the roll penalty off attribute and focus tests', (
      tester,
    ) async {
      final rolls = <DiceRoll>[];

      final attribute = CharacterAttribute(
        name: 'DEXTERITY',
        baseValue: 3,
        focuses: [CharacterFocusAssignment.manual('dexterity_bows')],
      );

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          rollPenalty: 2,
          onRoll: rolls.add,
        ),
      );

      // The stored value stays, the penalty shows next to it.
      expect(find.text('3'), findsOneWidget);
      expect(find.text('-2'), findsOneWidget);

      await tester.tap(find.text('3'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Bows'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(rolls.map((roll) => roll.modifier), [1, 1]);
      expect(rolls.last.extraModifier, 2);
    });

    testWidgets('displays total value including bonuses', (tester) async {
      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 3,
        bonuses: {'race': 2, 'background': 1},
      );

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('6'), findsOneWidget);
    });

    testWidgets('uses total attribute value as roll modifier', (tester) async {
      DiceRoll? receivedRoll;

      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 3,
        bonuses: {'race': 2, 'background': 1},
      );

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      await tester.tap(find.text('6'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll, isNotNull);
      expect(receivedRoll!.modifier, 6);
    });

    testWidgets('tapping a focus rolls the attribute with the focus bonus', (
      tester,
    ) async {
      DiceRoll? receivedRoll;

      final attribute = CharacterAttribute(
        name: 'DEXTERITY',
        baseValue: 1,
        focuses: [CharacterFocusAssignment.manual('dexterity_bows')],
      );

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      expect(find.text('+2'), findsOneWidget);

      await tester.tap(find.text('Bows'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll, isNotNull);
      expect(receivedRoll!.type, DiceRollType.attribute);
      expect(receivedRoll!.diceCount, 3);
      expect(receivedRoll!.modifier, 1);
      expect(receivedRoll!.modifierLabel, 'Attribute');
      expect(receivedRoll!.extraModifier, 2);
      expect(receivedRoll!.extraModifierLabel, 'Focus');
    });

    testWidgets('an improved focus rolls with +3', (tester) async {
      DiceRoll? receivedRoll;

      final attribute = CharacterAttribute(
        name: 'DEXTERITY',
        baseValue: 1,
        focuses: [
          CharacterFocusAssignment.manual('dexterity_bows')
              .copyWith(isImproved: true),
        ],
      );

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      expect(find.text('+3'), findsOneWidget);

      await tester.tap(find.text('Bows'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll?.extraModifier, 3);
    });

    testWidgets('hovering a focus shows a click cursor and highlights it', (
      tester,
    ) async {
      final attribute = CharacterAttribute(
        name: 'DEXTERITY',
        baseValue: 1,
        focuses: [
          CharacterFocusAssignment.manual('dexterity_bows'),
          CharacterFocusAssignment.manual('dexterity_stealth'),
        ],
      );

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.text('Bows')));
      await tester.pumpAndSettle();

      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      expect(animatedTextColor(tester, 'Bows'), Colors.amberAccent);
      expect(animatedTextColor(tester, 'Stealth'), Colors.white);

      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();

      expect(animatedTextColor(tester, 'Bows'), Colors.white);
    });

    testWidgets('a read only focus keeps the basic cursor on hover', (
      tester,
    ) async {
      final attribute = CharacterAttribute(
        name: 'DEXTERITY',
        baseValue: 1,
        focuses: [CharacterFocusAssignment.manual('dexterity_bows')],
      );

      await tester.pumpWidget(
        createTestWidget(attribute: attribute, readOnly: true),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.text('Bows')));
      await tester.pumpAndSettle();

      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.basic,
      );
      expect(animatedTextColor(tester, 'Bows'), Colors.white);
    });

    testWidgets('tapping a focus does not roll when read only', (tester) async {
      DiceRoll? receivedRoll;

      final attribute = CharacterAttribute(
        name: 'DEXTERITY',
        baseValue: 1,
        focuses: [CharacterFocusAssignment.manual('dexterity_bows')],
      );

      await tester.pumpWidget(
        createTestWidget(
          attribute: attribute,
          readOnly: true,
          onRoll: (roll) => receivedRoll = roll,
        ),
      );

      await tester.tap(find.text('Bows'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(receivedRoll, isNull);
    });

    group('Focus picker', () {
      const backgroundBows = CharacterFocusAssignment(
        focusId: 'dexterity_bows',
        source: CharacterFocusSource(
          type: CharacterFocusSourceType.background,
          id: 'soldier',
        ),
      );

      Future<void> openPicker(WidgetTester tester) async {
        final focusArea = find.text('FOCUS');
        await tester.tap(focusArea);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(focusArea);
        await tester.pumpAndSettle();
      }

      testWidgets('lists catalog focuses of the attribute', (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 2000));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(name: 'DEXTERITY'),
          ),
        );

        await openPicker(tester);

        expect(find.text('Acrobatics'), findsOneWidget);
        expect(find.text('Bows'), findsOneWidget);
        expect(find.byType(CheckboxListTile), findsNWidgets(15));
      });

      testWidgets('saves picked focus as a manual assignment', (tester) async {
        CharacterAttribute? changed;

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(name: 'DEXTERITY'),
            onChanged: (attribute) => changed = attribute,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Acrobatics'));
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(changed!.focuses, [
          CharacterFocusAssignment.manual('dexterity_acrobatics'),
        ]);
      });

      testWidgets('unchecking a picked focus removes it', (tester) async {
        CharacterAttribute? changed;

        await tester.pumpWidget(
          createTestWidget(
            attribute: CharacterAttribute(
              name: 'DEXTERITY',
              focuses: [CharacterFocusAssignment.manual('dexterity_bows')],
            ),
            onChanged: (attribute) => changed = attribute,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Bows').last);
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(changed!.focuses, isEmpty);
      });

      testWidgets('keeps gained focuses when adding a custom one', (
        tester,
      ) async {
        CharacterAttribute? changed;

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(
              name: 'DEXTERITY',
              focuses: [backgroundBows],
            ),
            onChanged: (attribute) => changed = attribute,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Acrobatics'));
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(changed!.focuses, [
          backgroundBows,
          CharacterFocusAssignment.manual('dexterity_acrobatics'),
        ]);
      });

      testWidgets('asks to confirm removing gained focuses', (tester) async {
        CharacterAttribute? changed;

        const classAcrobatics = CharacterFocusAssignment(
          focusId: 'dexterity_acrobatics',
          source: CharacterFocusSource(
            type: CharacterFocusSourceType.characterClass,
            id: 'rogue_level_1',
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(
              name: 'DEXTERITY',
              focuses: [backgroundBows, classAcrobatics],
            ),
            onChanged: (attribute) => changed = attribute,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Bows').last);
        await tester.tap(find.text('Acrobatics').last);
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Remove gained focuses?'), findsOneWidget);
        expect(
          find.text('Your Dexterity focuses will be saved without:'),
          findsOneWidget,
        );
        expect(find.text('Bows, gained from Background'), findsOneWidget);
        expect(find.text('Acrobatics, gained from Class'), findsOneWidget);

        await tester.tap(find.text('Save').last);
        await tester.pumpAndSettle();

        expect(changed!.focuses, isEmpty);
        expect(find.text('Remove gained focuses?'), findsNothing);
      });

      testWidgets('cancelling the confirmation keeps the picker open', (
        tester,
      ) async {
        var changeCount = 0;

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(
              name: 'DEXTERITY',
              focuses: [backgroundBows],
            ),
            onChanged: (_) => changeCount++,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Bows').last);
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel').last);
        await tester.pumpAndSettle();

        expect(changeCount, 0);
        expect(find.text('Manage Focuses'), findsOneWidget);
      });

      testWidgets('removes a custom focus without confirmation', (
        tester,
      ) async {
        CharacterAttribute? changed;

        await tester.pumpWidget(
          createTestWidget(
            attribute: CharacterAttribute(
              name: 'DEXTERITY',
              focuses: [
                backgroundBows,
                CharacterFocusAssignment.manual('dexterity_brawling'),
              ],
            ),
            onChanged: (attribute) => changed = attribute,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Brawling').last);
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Remove gained focuses?'), findsNothing);
        expect(changed!.focuses, [backgroundBows]);
      });

      testWidgets('shows how each checked focus was gained', (tester) async {
        const granted = CharacterFocusAssignment(
          focusId: 'dexterity_bows',
          source: CharacterFocusSource(
            type: CharacterFocusSourceType.background,
            id: 'soldier',
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(
              name: 'DEXTERITY',
              focuses: [granted],
            ),
          ),
        );

        await openPicker(tester);

        Finder sourceOf(String focusName) => find.descendant(
          of: find.ancestor(
            of: find.text(focusName).last,
            matching: find.byType(CheckboxListTile),
          ),
          matching: find.text('Custom'),
        );

        expect(find.text('Background'), findsOneWidget);
        expect(find.text('Custom'), findsNothing);

        await tester.tap(find.text('Acrobatics'));
        await tester.pump();

        expect(sourceOf('Acrobatics'), findsOneWidget);

        await tester.tap(find.text('Acrobatics'));
        await tester.pump();

        expect(find.text('Custom'), findsNothing);
      });

      testWidgets('hides focuses the character cannot take', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(name: 'PERCEPTION'),
            info: const CharacterInfo(race: 'human'),
          ),
        );

        await openPicker(tester);

        expect(find.text('Detect Darkspawn'), findsNothing);
        expect(find.text('Empathy'), findsOneWidget);
      });

      testWidgets('cancel leaves focuses unchanged', (tester) async {
        var changeCount = 0;

        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(name: 'DEXTERITY'),
            onChanged: (_) => changeCount++,
          ),
        );

        await openPicker(tester);
        await tester.tap(find.text('Acrobatics'));
        await tester.pump();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(changeCount, 0);
      });
    });

    group('Value dialog', () {
      const attribute = CharacterAttribute(
        name: 'STRENGTH',
        baseValue: 2,
        bonuses: {'background_roll_1': 1, 'background': 1},
      );

      Finder field(String label) =>
          find.byKey(ValueKey('attribute-value-$label'));

      String fieldText(WidgetTester tester, String label) =>
          tester.widget<TextField>(field(label)).controller!.text;

      Future<void> openDialog(WidgetTester tester) async {
        await tester.tap(find.text('4'));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('4'));
        await tester.pumpAndSettle();
      }

      testWidgets('lists every source of the value and the total', (
        tester,
      ) async {
        await tester.pumpWidget(createTestWidget(attribute: attribute));
        await openDialog(tester);

        expect(find.text('Manage Value'), findsOneWidget);

        final labels = tester
            .widgetList<TextField>(find.byType(TextField))
            .map((field) => (field.key! as ValueKey<String>).value)
            .toList();

        expect(labels, [
          'attribute-value-Roll',
          'attribute-value-Background',
          'attribute-value-Background Roll 1',
          'attribute-value-Custom',
          'attribute-value-Total',
        ]);

        expect(fieldText(tester, 'Roll'), '2');
        expect(fieldText(tester, 'Background'), '1');
        expect(fieldText(tester, 'Background Roll 1'), '1');
        expect(fieldText(tester, 'Custom'), '');
        expect(fieldText(tester, 'Total'), '4');
      });

      testWidgets('saves a custom value without confirmation', (tester) async {
        CharacterAttribute? result;

        await tester.pumpWidget(
          createTestWidget(
            attribute: attribute,
            onChanged: (value) => result = value,
          ),
        );
        await openDialog(tester);

        await tester.enterText(field('Custom'), '-1');
        await tester.pump();

        expect(fieldText(tester, 'Total'), '3');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Change gained values?'), findsNothing);
        expect(result!.customValue, -1);
        expect(result!.baseValue, 2);
        expect(result!.bonuses, {'background': 1, 'background_roll_1': 1});
        expect(result!.value, 3);
      });

      testWidgets('editing the total changes the custom value', (tester) async {
        CharacterAttribute? result;

        await tester.pumpWidget(
          createTestWidget(
            attribute: attribute,
            onChanged: (value) => result = value,
          ),
        );
        await openDialog(tester);

        await tester.enterText(field('Total'), '7');
        await tester.pump();

        expect(fieldText(tester, 'Custom'), '3');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(result!.customValue, 3);
        expect(result!.value, 7);
      });

      testWidgets('keeps what a spell adds out of the values of the hero', (
        tester,
      ) async {
        CharacterAttribute? result;
        await tester.pumpWidget(
          createTestWidget(
            attribute: const CharacterAttribute(
              name: 'STRENGTH',
              baseValue: 2,
              effects: [
                (spellId: 'heroic_offense', value: 3),
                (spellId: 'weakness', value: -1),
              ],
            ),
            onChanged: (value) => result = value,
          ),
        );
        await openDialog(tester);

        expect(find.text('Heroic Offense +3'), findsOneWidget);
        expect(find.text('Weakness -1'), findsOneWidget);
        expect(fieldText(tester, 'Total'), '4');

        await tester.enterText(field('Custom'), '3');
        await tester.pump();
        expect(fieldText(tester, 'Total'), '7');
        await tester.enterText(field('Total'), '5');
        await tester.pump();
        expect(fieldText(tester, 'Custom'), '1');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect((result!.value, result!.permanentValue), (5, 3));
      });

      testWidgets(
        'shows the points spent with the cost of the typed value, and '
        'keeps them',
        (tester) async {
          CharacterAttribute? result;
          await tester.pumpWidget(
            createTestWidget(
              attribute: const CharacterAttribute(
                name: 'STRENGTH',
                baseValue: 3,
                advanceProgress: 1,
                effects: [(spellId: 'heroic_offense', value: 1)],
              ),
              onChanged: (value) => result = value,
            ),
          );
          await openDialog(tester);
          expect(find.text('Points spent: 1 of 1 to reach 4'), findsOneWidget);

          // The total has 1 of the spell in it.
          for (final (total, text) in [
            ('5', 'Points spent: 1 of 1 to reach 5'),
            ('6', 'Points spent: 1 of 2 to reach 6'),
            ('7', 'Points spent: 1 of 2 to reach 7'),
            ('9', 'Points spent: 1 of 3 to reach 9'),
            ('13', 'Points spent: 1'),
          ]) {
            await tester.enterText(field('Total'), total);
            await tester.pump();
            expect(find.text(text), findsOneWidget, reason: total);
          }
          await tester.enterText(field('Custom'), '2');
          await tester.pump();
          expect(find.text('Points spent: 1 of 2 to reach 6'), findsOneWidget);

          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
          expect((result!.permanentValue, result!.advanceProgress), (5, 1));
        },
      );

      testWidgets('asks to confirm changing a gained value', (tester) async {
        CharacterAttribute? result;

        await tester.pumpWidget(
          createTestWidget(
            attribute: attribute,
            onChanged: (value) => result = value,
          ),
        );
        await openDialog(tester);

        await tester.enterText(field('Background'), '3');
        await tester.enterText(field('Background Roll 1'), '');
        await tester.pump();

        expect(fieldText(tester, 'Total'), '5');

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('Change gained values?'), findsOneWidget);
        expect(find.text('Background: 1 → 3'), findsOneWidget);
        expect(find.text('Background Roll 1: 1 → none'), findsOneWidget);

        await tester.tap(find.text('Save').last);
        await tester.pumpAndSettle();

        expect(result!.bonuses, {'background': 3});
        expect(result!.value, 5);
      });

      testWidgets('cancelling the confirmation keeps the dialog open', (
        tester,
      ) async {
        var changeCount = 0;

        await tester.pumpWidget(
          createTestWidget(
            attribute: attribute,
            onChanged: (_) => changeCount++,
          ),
        );
        await openDialog(tester);

        await tester.enterText(field('Roll'), '5');
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Cancel').last);
        await tester.pumpAndSettle();

        expect(find.text('Manage Value'), findsOneWidget);
        expect(changeCount, 0);
      });

      testWidgets('cancel leaves the value unchanged', (tester) async {
        var changeCount = 0;

        await tester.pumpWidget(
          createTestWidget(
            attribute: attribute,
            onChanged: (_) => changeCount++,
          ),
        );
        await openDialog(tester);

        await tester.enterText(field('Custom'), '2');
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(changeCount, 0);
      });
    });

    group('Animations', () {
      late AttributeAnimationController animationController;

      setUp(() {
        animationController = AttributeAnimationController();
      });

      tearDown(() {
        animationController.dispose();
      });

      testWidgets('highlights added value in green', (tester) async {
        const previous = CharacterAttribute(name: 'STRENGTH');
        const updated = CharacterAttribute(name: 'STRENGTH', baseValue: 3);

        await tester.pumpWidget(
          createTestWidget(
            attribute: previous,
            animationController: animationController,
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: updated,
            animationController: animationController,
          ),
        );

        animationController.update([previous], [updated]);
        await tester.pump();

        expect(find.text('3'), findsOneWidget);
        expect(animatedTextColor(tester, '3'), Colors.greenAccent);
      });

      testWidgets('shows removed value in red before displaying new value', (
        tester,
      ) async {
        const previous = CharacterAttribute(
          name: 'STRENGTH',
          baseValue: 3,
          bonuses: {'background': 2},
        );

        const updated = CharacterAttribute(name: 'STRENGTH', baseValue: 3);

        await tester.pumpWidget(
          createTestWidget(
            attribute: previous,
            animationController: animationController,
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: updated,
            animationController: animationController,
          ),
        );

        animationController.update([previous], [updated]);
        await tester.pump();

        expect(find.text('5'), findsOneWidget);
        expect(animatedTextColor(tester, '5'), Colors.redAccent);

        await tester.pump(const Duration(milliseconds: 1200));

        expect(find.text('5'), findsNothing);
        expect(find.text('3'), findsOneWidget);
      });

      testWidgets('highlights added focus in green', (tester) async {
        const previous = CharacterAttribute(name: 'STRENGTH');

        final focus = CharacterFocusAssignment.manual('strength_might');

        final updated = CharacterAttribute(name: 'STRENGTH', focuses: [focus]);

        await tester.pumpWidget(
          createTestWidget(
            attribute: previous,
            animationController: animationController,
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: updated,
            animationController: animationController,
          ),
        );

        animationController.update([previous], [updated]);
        await tester.pump();

        expect(find.text('Might'), findsOneWidget);
        expect(animatedTextColor(tester, 'Might'), Colors.greenAccent);
      });

      testWidgets('shows removed focus in red before removing it', (
        tester,
      ) async {
        final focus = CharacterFocusAssignment.manual('strength_might');

        final previous = CharacterAttribute(name: 'STRENGTH', focuses: [focus]);

        const updated = CharacterAttribute(name: 'STRENGTH');

        await tester.pumpWidget(
          createTestWidget(
            attribute: previous,
            animationController: animationController,
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: updated,
            animationController: animationController,
          ),
        );

        animationController.update([previous], [updated]);
        await tester.pump();

        expect(find.text('Might'), findsOneWidget);
        expect(animatedTextColor(tester, 'Might'), Colors.redAccent);

        await tester.pump(const Duration(milliseconds: 1200));

        expect(find.text('Might'), findsNothing);
        expect(find.text('No focuses yet'), findsOneWidget);
      });

      testWidgets('shows a swapped focus in green and the old one in red', (
        tester,
      ) async {
        final oldFocus = CharacterFocusAssignment.manual('strength_might');
        final newFocus = CharacterFocusAssignment.manual('strength_climbing');

        final previous = CharacterAttribute(
          name: 'STRENGTH',
          focuses: [oldFocus],
        );
        final updated = CharacterAttribute(
          name: 'STRENGTH',
          focuses: [newFocus],
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: previous,
            animationController: animationController,
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: updated,
            animationController: animationController,
          ),
        );

        animationController.update([previous], [updated]);
        await tester.pump();

        expect(animatedTextColor(tester, 'Climbing'), Colors.greenAccent);
        expect(animatedTextColor(tester, 'Might'), Colors.redAccent);

        await tester.pump(const Duration(milliseconds: 1200));

        expect(find.text('Might'), findsNothing);
        expect(animatedTextColor(tester, 'Climbing'), Colors.greenAccent);

        await tester.pump(const Duration(milliseconds: 400));

        expect(animatedTextColor(tester, 'Climbing'), Colors.white);
      });

      testWidgets('reset clears active value and focus removal animations', (
        tester,
      ) async {
        final focus = CharacterFocusAssignment.manual('strength_might');

        final previous = CharacterAttribute(
          name: 'STRENGTH',
          baseValue: 3,
          bonuses: {'background': 2},
          focuses: [focus],
        );

        const updated = CharacterAttribute(name: 'STRENGTH', baseValue: 3);

        await tester.pumpWidget(
          createTestWidget(
            attribute: previous,
            animationController: animationController,
          ),
        );

        await tester.pumpWidget(
          createTestWidget(
            attribute: updated,
            animationController: animationController,
          ),
        );

        animationController.update([previous], [updated]);
        await tester.pump();

        expect(find.text('5'), findsOneWidget);
        expect(find.text('Might'), findsOneWidget);

        animationController.reset();
        await tester.pump();

        expect(find.text('5'), findsNothing);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('Might'), findsNothing);
        expect(find.text('No focuses yet'), findsOneWidget);
      });
    });
  });

  testWidgets('a character who cannot roll gets no attribute or focus rolls', (
    tester,
  ) async {
    final rolls = <DiceRoll>[];
    final attribute = CharacterAttribute(
      name: 'DEXTERITY',
      baseValue: 1,
      focuses: [CharacterFocusAssignment.manual('dexterity_bows')],
    );

    await tester.pumpWidget(
      createTestWidget(attribute: attribute, onRoll: rolls.add, canRoll: false),
    );

    await tester.tap(find.text('1'));
    await tester.tap(find.text('Bows'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(rolls, isEmpty);
  });
}
