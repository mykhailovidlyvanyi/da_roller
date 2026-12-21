//lib/widgets/dice/stunts/dice_stunts.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/dice/dice_block.dart';

// Stunt points of the last roll that could generate them, kept through
// later rolls that cannot, such as damage. Tapping it opens the stunts
// panel, or closes it when it is open. The small x in its corner drops the
// stunt points.
class DiceStunts extends StatelessWidget {
  // Null hides the button.
  final int? stuntPoints;

  // Whether the stunts panel is open: the button is filled brighter and
  // offers to close it.
  final bool isOpen;

  final VoidCallback? onPressed;

  // Drops the stunt points. Null hides the x.
  final VoidCallback? onDismiss;

  const DiceStunts({
    super.key,
    required this.stuntPoints,
    this.isOpen = false,
    this.onPressed,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final stuntPoints = this.stuntPoints;

    if (stuntPoints == null) return const SizedBox.shrink();

    const color = AppColors.stunt;
    final l10n = context.l10n;

    return DiceBlock(
      label: l10n.stunts,
      color: color,
      isOpen: isOpen,
      tooltip: switch (isOpen) {
        _ when onPressed == null => null,
        true => l10n.closeStunts,
        false => l10n.showStunts,
      },
      onPressed: onPressed,
      dismissTooltip: l10n.dismissStunts,
      onDismiss: onDismiss,
      child: Text(
        stuntPoints.toString(),
        style: const TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
