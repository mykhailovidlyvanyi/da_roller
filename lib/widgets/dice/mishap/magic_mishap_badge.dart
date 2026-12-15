//lib/widgets/dice/mishap/magic_mishap_badge.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/dice/outcome/dice_outcome.dart';

// The block of the dice panel that says a magic mishap is being handled.
// The size of the success or failure block, in the mishap color.
class MagicMishapBadge extends StatelessWidget {
  const MagicMishapBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.magicMishapBadgeTooltip,
      child: Container(
        key: const ValueKey('magic-mishap-badge'),
        width: DiceOutcome.width,
        height: DiceOutcome.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.mishap.withValues(alpha: 0.7)),
          color: AppColors.mishap.withValues(alpha: 0.16),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
          ),
        ),
      ),
    );
  }
}
