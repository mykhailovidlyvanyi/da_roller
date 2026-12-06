//test/widgets/dice/dice_roll_button_test.dart

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/dice/dice_roll_button.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );
  }

  ElevatedButton button(WidgetTester tester) {
    return tester.widget<ElevatedButton>(find.byType(ElevatedButton));
  }

  group('DiceRollButton', () {
    testWidgets('shows only one die per rolled die', (tester) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(diceCount: 2, subject: 'Strength', onPressed: () {}),
        ),
      );

      expect(find.text('🎲 🎲'), findsOneWidget);
      expect(find.text('Strength'), findsNothing);
      expect(find.byTooltip('Roll Strength'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var pressed = false;

      await tester.pumpWidget(
        wrap(
          DiceRollButton(
            diceCount: 3,
            subject: 'Strength',
            onPressed: () => pressed = true,
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));

      expect(pressed, isTrue);
    });

    testWidgets('shows grey dice when disabled', (tester) async {
      await tester.pumpWidget(
        wrap(
          const DiceRollButton(
            diceCount: 3,
            subject: 'Strength',
            onPressed: null,
          ),
        ),
      );

      expect(button(tester).onPressed, isNull);
      expect(find.byType(ColorFiltered), findsOneWidget);
    });

    testWidgets('shows colored dice when enabled', (tester) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(diceCount: 3, subject: 'Strength', onPressed: () {}),
        ),
      );

      expect(find.byType(ColorFiltered), findsNothing);
    });

    testWidgets('is disabled and tells what is rolling while rolling', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(
            diceCount: 3,
            subject: 'Strength',
            isRolling: true,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byTooltip('Rolling Strength'), findsOneWidget);
      expect(find.byTooltip('Roll Strength'), findsNothing);
      expect(button(tester).onPressed, isNull);
      expect(find.byType(ColorFiltered), findsOneWidget);
    });

    testWidgets('stays disabled and says so once the roll is done', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(
            diceCount: 3,
            subject: 'starting money',
            isRolled: true,
            onPressed: () {},
          ),
        ),
      );

      expect(button(tester).onPressed, isNull);
      expect(find.byType(ColorFiltered), findsOneWidget);
      expect(find.byTooltip('Starting money already rolled'), findsOneWidget);
    });

    testWidgets('says reroll for a reroll', (tester) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(
            diceCount: 2,
            subject: 'bonus 1',
            isReroll: true,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byTooltip('Reroll bonus 1'), findsOneWidget);
    });

    testWidgets('shows the tooltip on hover', (tester) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(diceCount: 3, subject: 'Strength', onPressed: () {}),
        ),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(ElevatedButton)));
      await tester.pumpAndSettle();

      expect(find.text('Roll Strength'), findsOneWidget);
    });

    testWidgets('shows the tooltip on hover when disabled', (tester) async {
      await tester.pumpWidget(
        wrap(
          DiceRollButton(
            diceCount: 3,
            subject: 'starting money',
            isRolled: true,
            onPressed: () {},
          ),
        ),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(ElevatedButton)));
      await tester.pumpAndSettle();

      expect(find.text('Starting money already rolled'), findsOneWidget);
    });
  });
}
