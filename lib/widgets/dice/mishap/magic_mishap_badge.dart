//lib/widgets/dice/mishap/magic_mishap_badge.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/dice/dice_block.dart';

// The block of the dice panel that says a magic mishap is being handled.
class MagicMishapBadge extends StatelessWidget {
  // Puts away only the block: the mishap is still to be handled.
  final VoidCallback? onDismiss;

  const MagicMishapBadge({super.key, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DiceBlock(
      key: const ValueKey('magic-mishap-badge'),
      color: AppColors.mishap,
      tooltip: l10n.magicMishapBadgeTooltip,
      dismissTooltip: l10n.dismissMagicMishapBadge,
      onDismiss: onDismiss,
      child: Text(
        l10n.magicMishapBadge,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.mishap,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          height: 1.1,
        ),
      ),
    );
  }
}
