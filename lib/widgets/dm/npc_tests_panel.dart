//lib/widgets/dm/npc_tests_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/services/armor_penalty_service.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/attributes/attribute_rolls.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// A test the copy of [npc] on one side of [request] takes part in.
typedef NpcTest = ({
  Npc npc,
  TestRequest request,
  TestSide side,

  // Whether the last rolls were a tie, so both roll again.
  bool wasTied,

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
    final (:request, :side, :winner, :wasTied, npc: _) = test;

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
              for (final (:key, :label, :roll) in _rollsOf(
                test,
                l10n,
                languageCode,
              ))
                OutlinedButton(
                  key: ValueKey(
                    'npc-test-roll-${request.id}-${side.name}-$key',
                  ),
                  onPressed: canRoll ? () => onRoll(test, roll) : null,
                  child: Text(
                    '$label ${formatSignedModifier(roll.totalModifier)}',
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  // The rolls the test allows, as TargetTestService.highlightOf lights them
  // for a hero: the focuses the NPC has, and the attribute alone for others.
  //
  // TODO: Show on the button all that the roll adds. The roll is right, but the
  // number on the button has no bonus of any effect: DmScreen._rollTest adds those of
  // the actions (CombatEffectService.applyTo) and of the spells
  // (ActiveSpellService.withTestEffects) to [onRoll] only once the button is tapped.
  // CharacterSheet.testEffects has a part of the same problem.
  // For example, an NPC under Anti-Magic Ward rolls with +5 against spellpower, and
  // one under Daze with -1, but the button shows neither.
  // To see it: put a hero mage and an NPC on the battle map, cast Anti-Magic Ward on
  // the NPC as the game master, then cast Daze on it as the hero. The button in the
  // panel of the tests has no +5. Tap it: the total of the roll has it.
  static List<({String key, String label, DiceRoll roll})> _rollsOf(
    NpcTest test,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final character = test.npc.character;
    final highlight = TargetTestService.highlightOf(
      test.request.focusIdsOf(test.side),
      character.attributes,
    );

    int penaltyOf(CharacterAttribute attribute) => attribute.name == 'DEXTERITY'
        ? ArmorPenaltyService.dexterityPenalty(character)
        : 0;

    return [
      for (final attribute in character.attributes) ...[
        for (final focus in attribute.focuses)
          if (highlight.lightsFocusOf(focus.focusId))
            (
              key: focus.focusId,
              label:
                  '${getAttributeName(attribute.name, languageCode)} '
                  '(${getCharacterFocusName(focus.focusId, languageCode)})',
              roll: focusRoll(
                attribute,
                focus,
                l10n,
                penalty: penaltyOf(attribute),
              ),
            ),
        if (highlight.lightsValueOf(attribute))
          (
            key: attribute.name,
            label: getAttributeName(attribute.name, languageCode),
            roll: attributeRoll(attribute, l10n, penalty: penaltyOf(attribute)),
          ),
      ],
    ];
  }
}
