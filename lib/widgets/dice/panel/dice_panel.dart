//lib/widgets/dice/panel/dice_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/widgets/dice/dice_reroll_button.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/mishap/magic_mishap_badge.dart';
import 'package:da_roller/widgets/dice/outcome/dice_outcome.dart';
import 'package:da_roller/widgets/dice/panel/dice_group.dart';
import 'package:da_roller/widgets/dice/results/dice_results.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel_actions.dart';
import 'package:da_roller/widgets/dice/stunts/dice_stunts.dart';
import 'package:da_roller/widgets/dice/talent_reminder_badge.dart';

// Dice panel driven by a DiceRollController: shows its state and rolls all
// dice or one die. Opening the skin selection is left to the screen.
class DicePanel extends StatelessWidget {
  final DiceRollController controller;
  final VoidCallback onOpenSkinSelection;

  // Opens or closes the stunts panel. Called from the stunts button, which
  // shows the stunt points of the last roll that could generate them.
  final VoidCallback? onToggleStunts;

  // Whether the stunts panel is open, so the stunts button shows it.
  final bool isStuntsOpen;

  // False hides the stunts button without dropping the stunt points, such as
  // while another NPC than the one that rolled them is open.
  final bool showsStunts;

  // Opens the roll history. Null hides its button.
  final VoidCallback? onOpenHistory;

  // The casting roll of the magic mishap being handled, or null without
  // one. While it is the shown roll the mishap block takes the place of
  // the failure; after other rolls it stands beside their outcome.
  final DiceRollResult? magicMishapRoll;

  // Lets the player reroll a result. The button shows only while that result
  // does.
  final RerollOffer? rerollOffer;
  final VoidCallback? onReroll;
  final VoidCallback? onDismissReroll;

  // Reminds of a talent after a test. Shows only while that result does.
  final TalentReminder? talentReminder;

  const DicePanel({
    super.key,
    required this.controller,
    required this.onOpenSkinSelection,
    this.onToggleStunts,
    this.isStuntsOpen = false,
    this.showsStunts = true,
    this.onOpenHistory,
    this.magicMishapRoll,
    this.rerollOffer,
    this.onReroll,
    this.onDismissReroll,
    this.talentReminder,
  });

  Future<void> _roll(BuildContext context, DiceRoll roll) async {
    try {
      await controller.roll(roll);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.unableToRollDice(error.toString())),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildPanel(context),
    );
  }

  Widget _buildPanel(BuildContext context) {
    const cardColor = AppColors.surface;

    final isRolling = controller.isRolling;
    final rollResult = controller.currentResult;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        final spacing = (constraints.maxWidth * 0.02)
            .clamp(8.0, 20.0)
            .toDouble();

        final diceGroup = DiceGroup(
          key: controller.diceGroupKey,
          diceCount: controller.diceCount,
          skinSet: controller.skin,
          onResultsChanged: controller.onResultsChanged,
          onRollingChanged: controller.onRollingChanged,
          onSingleRollRequested: (index) => _roll(
            context,
            DiceRoll(
              type: DiceRollType.simple1d6roll,
              diceCount: 1,
              targetDieIndex: index,
            ),
          ),
        );

        final diceResults = DiceResults(
          results: controller.results,
          diceCount: controller.diceCount,
          modifier: controller.modifier,
          modifierLabel: controller.modifierLabel,
          extraModifier: controller.extraModifier,
          extraModifierLabel: controller.extraModifierLabel,
          bonusModifier: controller.bonusModifier,
          bonusModifierLabel: controller.bonusModifierLabel,
          selectedSingleDieIndex: controller.selectedSingleDieIndex,
        );

        final stunts = SizedBox(
          width: 72,
          child: DiceStunts(
            stuntPoints: showsStunts ? controller.stuntPoints : null,
            isOpen: isStuntsOpen,
            onPressed: onToggleStunts,
            onDismiss: controller.clearStunts,
          ),
        );

        final targetNumber = controller.targetNumber;
        final magicMishapRoll = this.magicMishapRoll;
        final showsMishapRoll =
            magicMishapRoll != null &&
            !isRolling &&
            identical(rollResult, magicMishapRoll);

        // Success or failure against the target number, such as that of a
        // spell. Takes no room for a roll without one.
        final outcome = targetNumber == null || showsMishapRoll
            ? null
            : DiceOutcome(
                targetNumber: targetNumber,
                isSuccess: isRolling ? null : rollResult?.isSuccess,
              );

        final mishap = magicMishapRoll == null
            ? null
            : const MagicMishapBadge();

        final rerollOffer = this.rerollOffer;
        final reroll =
            rerollOffer == null ||
                isRolling ||
                !identical(rollResult, rerollOffer.result)
            ? null
            : SizedBox(
                width: 72,
                child: DiceRerollButton(
                  offer: rerollOffer,
                  onPressed: onReroll,
                  onDismiss: onDismissReroll,
                ),
              );

        final talentReminder = this.talentReminder;
        final reminder =
            talentReminder == null ||
                isRolling ||
                !identical(rollResult, talentReminder.result)
            ? null
            : TalentReminderBadge(reminder: talentReminder);

        final actions = DicePanelActions(
          isRolling: isRolling,
          onOpenSkinSelection: onOpenSkinSelection,
          onOpenHistory: onOpenHistory,
          onRollAll: () => _roll(
            context,
            const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
          ),
        );

        return Container(
          decoration: const BoxDecoration(
            color: cardColor,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: isCompact ? 8 : 4,
          ),
          child: isCompact
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    diceGroup,
                    SizedBox(height: spacing),
                    SizedBox(height: 40, child: diceResults),
                    SizedBox(height: spacing),
                    SizedBox(
                      // Room for the stunts button and the x over its
                      // corner.
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (outcome != null) ...[
                            outcome,
                            SizedBox(width: spacing),
                          ],
                          if (mishap != null) ...[
                            mishap,
                            SizedBox(width: spacing),
                          ],
                          if (reminder != null) ...[
                            reminder,
                            SizedBox(width: spacing),
                          ],
                          if (reroll != null) ...[
                            reroll,
                            SizedBox(width: spacing),
                          ],
                          stunts,
                        ],
                      ),
                    ),
                    SizedBox(height: spacing),
                    actions,
                  ],
                )
              : SizedBox(
                  height: MediaQuery.of(context).size.height * 0.10,
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: diceGroup),
                      SizedBox(width: spacing),
                      Expanded(flex: 5, child: diceResults),
                      SizedBox(width: spacing),
                      if (outcome != null) ...[
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 44),
                            child: outcome,
                          ),
                        ),
                        SizedBox(width: spacing),
                      ],
                      if (mishap != null) ...[
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 44),
                            child: mishap,
                          ),
                        ),
                        SizedBox(width: spacing),
                      ],
                      if (reminder != null) ...[
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 44),
                            child: reminder,
                          ),
                        ),
                        SizedBox(width: spacing),
                      ],
                      if (reroll != null) ...[reroll, SizedBox(width: spacing)],
                      stunts,
                      SizedBox(width: spacing),
                      SizedBox(
                        width: onOpenHistory == null ? 88 : 128,
                        child: actions,
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
