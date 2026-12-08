//test/widgets/character/attributes/attribute_card_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';
import 'package:da_roller/widgets/character/attributes/attribute_card.dart';

void main() {
  Widget createTestWidget({
    required CharacterAttribute attribute,
    ValueChanged<CharacterAttribute>? onChanged,
    ValueChanged<DiceRoll>? onRoll,
    AttributeAnimationController? animationController,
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
        focuses: [CharacterFocusAssignment.custom('Melee combat')],
      );

      await tester.pumpWidget(createTestWidget(attribute: attribute));

      expect(find.text('Melee combat'), findsOneWidget);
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

        final focus = CharacterFocusAssignment.custom('Athletics');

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

        expect(find.text('Athletics'), findsOneWidget);
        expect(animatedTextColor(tester, 'Athletics'), Colors.greenAccent);
      });

      testWidgets('shows removed focus in red before removing it', (
        tester,
      ) async {
        final focus = CharacterFocusAssignment.custom('Athletics');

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

        expect(find.text('Athletics'), findsOneWidget);
        expect(animatedTextColor(tester, 'Athletics'), Colors.redAccent);

        await tester.pump(const Duration(milliseconds: 1200));

        expect(find.text('Athletics'), findsNothing);
        expect(find.text('No focuses yet'), findsOneWidget);
      });

      testWidgets('shows a swapped focus in green and the old one in red', (
        tester,
      ) async {
        final oldFocus = CharacterFocusAssignment.custom('Athletics');
        final newFocus = CharacterFocusAssignment.custom('Climbing');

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
        expect(animatedTextColor(tester, 'Athletics'), Colors.redAccent);

        await tester.pump(const Duration(milliseconds: 1200));

        expect(find.text('Athletics'), findsNothing);
        expect(animatedTextColor(tester, 'Climbing'), Colors.greenAccent);

        await tester.pump(const Duration(milliseconds: 400));

        expect(animatedTextColor(tester, 'Climbing'), Colors.white);
      });

      testWidgets('reset clears active value and focus removal animations', (
        tester,
      ) async {
        final focus = CharacterFocusAssignment.custom('Athletics');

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
        expect(find.text('Athletics'), findsOneWidget);

        animationController.reset();
        await tester.pump();

        expect(find.text('5'), findsNothing);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('Athletics'), findsNothing);
        expect(find.text('No focuses yet'), findsOneWidget);
      });
    });
  });
}
