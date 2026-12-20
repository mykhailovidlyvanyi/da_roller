//test/widgets/dice/talent_reminder_badge_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/widgets/dice/dice_reroll_button.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

void main() {
  for (final (width, talentId, text) in [
    (360.0, 'contacts', 'Contacts (Novice)\nIf you tried'),
    (1200.0, 'knowledge', 'Lore (Novice)\nIf the test succeeded'),
  ]) {
    testWidgets('$talentId fits beside the reroll, $width wide', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Doubles, so that there are stunt points too.
      final dice = DiceRollController(
        roller: (_) async => [3, 3, 5],
        waitForPanel: () async {},
      );
      addTearDown(dice.dispose);

      final result = await dice.roll(
        const DiceRoll(type: DiceRollType.attribute, diceCount: 3),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: DicePanel(
                controller: dice,
                onOpenSkinSelection: () {},
                onToggleStunts: () {},
                rerollOffer: RerollOffer(
                  result: result!,
                  sources: const [
                    (
                      talentId: 'oratory',
                      level: TalentLevel.novice,
                      focusId: null,
                    ),
                  ],
                  onlyIfFailed: true,
                ),
                onReroll: () {},
                onDismissReroll: () {},
                talentReminder: TalentReminder(
                  result: result,
                  talentId: talentId,
                ),
              ),
            ),
          ),
        ),
      );

      final reminder = find.byKey(const ValueKey('talent-reminder'));
      expect(reminder, findsOneWidget);
      expect(find.byType(DiceRerollButton), findsOneWidget);

      await tester.tap(reminder);
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
    });
  }
}
