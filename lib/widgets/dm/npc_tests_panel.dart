//lib/widgets/dm/npc_tests_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/attributes/allowed_test_rolls.dart';

// A test the copy of [npc] on one side of [request] takes part in.
typedef NpcTest = ({
  Npc npc,
  TestRequest request,
  TestSide side,

  // Whether the last rolls were a tie, so both roll again.
  bool wasTied,

  // Whether the NPC has lost but may still roll again, by the button of the dice.
  bool mayReroll,

  // Who won an opposed test; null while the NPC still has to roll.
  TestSide? winner,
});

// The tests asked of the NPCs on the battle map, each with a button for every
// roll the test allows, so the game master rolls them without looking for the
// NPC. An opposed test then tells who won, until it is put away.
class NpcTestsPanel extends StatelessWidget {
  static const double width = 300;

  final List<NpcTest> tests;

  // False while other dice are still rolling.
  final bool canRoll;

  final void Function(NpcTest test, DiceRoll roll) onRoll;
  final ValueChanged<NpcTest> onDismiss;

  const NpcTestsPanel({
    super.key,
    required this.tests,
    required this.canRoll,
    required this.onRoll,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.testRequest),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              context.l10n.npcTests,
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            for (final test in tests) _buildTest(context, test),
          ],
        ),
      ),
    );
  }

  Widget _buildTest(BuildContext context, NpcTest test) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final (:request, :side, :winner, :wasTied, :mayReroll, npc: _) = test;

    return Column(
      // Both sides of one test may be NPCs.
      key: ValueKey('npc-test-${request.id}-${side.name}'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                request.partyOf(side).name,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (winner != null)
              IconButton(
                tooltip: l10n.close,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => onDismiss(test),
              ),
          ],
        ),
        Text(
          l10n.npcTestAgainst(
            request.partyOf(side.other).name,
            testSpellName(request.source, languageCode),
          ),
          style: const TextStyle(color: AppColors.secondary, fontSize: 12),
        ),
        if (winner != null)
          Text(
            l10n.targetTestWon(request.partyOf(winner).name),
            style: const TextStyle(color: AppColors.foreground, fontSize: 12),
          )
        else if (mayReroll)
          Text(
            l10n.testMayReroll,
            style: const TextStyle(color: AppColors.foreground, fontSize: 12),
          )
        else ...[
          if (wasTied)
            Text(
              l10n.targetTestTie,
              style: const TextStyle(color: AppColors.foreground, fontSize: 12),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (:key, :label, :roll) in allowedTestRolls(
                request.focusIdsOf(side),
                test.npc.character,
                l10n,
              ))
                OutlinedButton(
                  key: ValueKey(
                    'npc-test-roll-${request.id}-${side.name}-$key',
                  ),
                  onPressed: canRoll ? () => onRoll(test, roll) : null,
                  child: Text(label),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
