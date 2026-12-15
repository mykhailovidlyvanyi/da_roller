// test/widgets/dice/mishap/magic_mishap_badge_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

void main() {
  testWidgets('the mishap block takes the place of the failure of its cast '
      'and stays beside the outcome of later rolls', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final dice = DiceRollController(
      roller: (roll) async => [2, 3, 1],
      waitForPanel: () async {},
    );
    addTearDown(dice.dispose);

    DiceRollResult? mishapRoll;

    Future<void> pumpPanel() => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: DicePanel(
              controller: dice,
              onOpenSkinSelection: () {},
              magicMishapRoll: mishapRoll,
            ),
          ),
        ),
      ),
    );

    mishapRoll = await dice.roll(
      const DiceRoll(
        type: DiceRollType.spellcasting,
        diceCount: 3,
        targetNumber: 15,
      ),
    );
    await pumpPanel();

    expect(find.byKey(const ValueKey('magic-mishap-badge')), findsOne);
    expect(find.text('Failure'), findsNothing);

    await dice.roll(
      const DiceRoll(
        type: DiceRollType.attribute,
        diceCount: 3,
        targetNumber: 4,
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('magic-mishap-badge')), findsOne);
    expect(find.text('Success'), findsOne);
    expect(
      tester.getSize(find.byKey(const ValueKey('magic-mishap-badge'))),
      tester.getSize(find.byKey(const ValueKey('dice-outcome'))),
    );

    // The mishap is handled.
    mishapRoll = null;
    await pumpPanel();

    expect(find.byKey(const ValueKey('magic-mishap-badge')), findsNothing);
    expect(find.text('Success'), findsOne);
  });
}
