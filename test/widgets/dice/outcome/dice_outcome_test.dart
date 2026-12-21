// test/widgets/dice/outcome/dice_outcome_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/outcome/dice_outcome.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

void main() {
  Future<void> pump(WidgetTester tester, {int? targetNumber, bool? isSuccess}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              height: 44,
              child: DiceOutcome(
                targetNumber: targetNumber,
                isSuccess: isSuccess,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('is empty for a roll without a target number', (tester) async {
    await pump(tester);

    expect(find.byKey(const ValueKey('dice-outcome')), findsNothing);
  });

  testWidgets('shows the target number while the dice roll', (tester) async {
    await pump(tester, targetNumber: 16);

    expect(find.text('TN 16'), findsOne);
    expect(find.text('Success'), findsNothing);
    expect(find.text('Failure'), findsNothing);
  });

  testWidgets('shows a success', (tester) async {
    await pump(tester, targetNumber: 16, isSuccess: true);

    expect(find.text('Success'), findsOne);
  });

  testWidgets('shows a failure', (tester) async {
    await pump(tester, targetNumber: 16, isSuccess: false);

    expect(find.text('Failure'), findsOne);
  });

  testWidgets('the dice panel shows the outcome of a spellcasting roll', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final dice = DiceRollController(
      roller: (roll) async => [2, 3, 1],
      waitForPanel: () async {},
    );
    addTearDown(dice.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: DicePanel(controller: dice, onOpenSkinSelection: () {}),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('dice-outcome')), findsNothing);

    await dice.roll(
      const DiceRoll(
        type: DiceRollType.spellcasting,
        diceCount: 3,
        modifier: 3,
        modifierLabel: 'Attribute',
        targetNumber: 12,
      ),
    );
    await tester.pump();

    // 2 + 3 + 1 + 3 = 9, short of 12.
    expect(find.text('TN 12'), findsOne);
    expect(find.text('Failure'), findsOne);

    await tester.tap(find.byKey(const ValueKey('dice-outcome')));
    await tester.pumpAndSettle();
    expect(find.text('The total fell short of the target number 12'), findsOne);

    await tester.tap(find.byTooltip('Dismiss outcome'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dice-outcome')), findsNothing);

    // The next roll shows its own.
    await dice.roll(
      const DiceRoll(
        type: DiceRollType.spellcasting,
        diceCount: 3,
        targetNumber: 5,
      ),
    );
    await tester.pump();
    expect(find.text('Success'), findsOne);
  });
}
