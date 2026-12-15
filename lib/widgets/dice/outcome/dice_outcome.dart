//lib/widgets/dice/outcome/dice_outcome.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

// The target number of the roll and, once the dice stop, whether the total
// reached it: a green Success or a red Failure. Empty for a roll without a
// target number.
class DiceOutcome extends StatelessWidget {
  // The size of the block, shared with the magic mishap block beside it, so
  // both stay the same whatever their texts.
  static const double width = 64;
  static const double height = 36;

  final int? targetNumber;

  // Null while the dice roll or before the result.
  final bool? isSuccess;

  const DiceOutcome({
    super.key,
    required this.targetNumber,
    required this.isSuccess,
  });

  @override
  Widget build(BuildContext context) {
    final targetNumber = this.targetNumber;

    if (targetNumber == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final isSuccess = this.isSuccess;
    final color = switch (isSuccess) {
      true => AppColors.success,
      false => AppColors.error,
      null => AppColors.muted,
    };
    final targetText = l10n.diceTargetNumber(targetNumber);

    return Tooltip(
      message: switch (isSuccess) {
        true => l10n.diceSuccessTooltip(targetNumber),
        false => l10n.diceFailureTooltip(targetNumber),
        null => targetText,
      },
      child: Container(
        key: const ValueKey('dice-outcome'),
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.7)),
          color: isSuccess == null ? null : color.withValues(alpha: 0.12),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  targetText,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: color, fontSize: 8),
                ),
                const SizedBox(height: 2),
                Text(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
