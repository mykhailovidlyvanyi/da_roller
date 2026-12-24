//lib/widgets/dice/outcome/dice_outcome.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/dice/dice_block.dart';

// The target number of the roll and, once the dice stop, whether the total
// reached it: a green Success or a red Failure. Empty for a roll without a
// target number. A hidden one, as the Defence of the target of an attack,
// shows only by its name, and may be unknown to this device.
class DiceOutcome extends StatelessWidget {
  final int? targetNumber;
  final bool isTargetNumberHidden;

  // Null while the dice roll or before the result.
  final bool? isSuccess;

  final VoidCallback? onDismiss;

  const DiceOutcome({
    super.key,
    required this.targetNumber,
    required this.isSuccess,
    this.isTargetNumberHidden = false,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final targetNumber = this.targetNumber;

    if (targetNumber == null && !isTargetNumberHidden) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final isSuccess = this.isSuccess;
    final color = switch (isSuccess) {
      true => AppColors.success,
      false => AppColors.error,
      null => AppColors.muted,
    };
    final targetText = isTargetNumberHidden
        ? l10n.defence
        : l10n.diceTargetNumber(targetNumber!);

    return DiceBlock(
      key: const ValueKey('dice-outcome'),
      label: targetText,
      color: color,
      isFilled: isSuccess != null,
      tooltip: switch (isSuccess) {
        true when isTargetNumberHidden => l10n.diceHitTooltip,
        false when isTargetNumberHidden => l10n.diceMissTooltip,
        true => l10n.diceSuccessTooltip(targetNumber!),
        false => l10n.diceFailureTooltip(targetNumber!),
        null => targetText,
      },
      dismissTooltip: l10n.dismissOutcome,
      onDismiss: onDismiss,
      child: Text(
        switch (isSuccess) {
          true => l10n.diceSuccess,
          false => l10n.diceFailure,
          null => '-',
        },
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
