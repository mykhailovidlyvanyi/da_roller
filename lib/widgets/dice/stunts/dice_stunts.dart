//lib/widgets/dice/stunts/dice_stunts.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

// Stunt points of the last attack roll. Tapping it opens the stunts table.
class DiceStunts extends StatelessWidget {
  final bool hasStunts;
  final int? stuntCount;
  final bool isAttackRoll;
  final bool isRolling;
  final VoidCallback? onPressed;

  const DiceStunts({
    super.key,
    required this.hasStunts,
    required this.stuntCount,
    required this.isAttackRoll,
    required this.isRolling,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!isAttackRoll || isRolling || !hasStunts || stuntCount == null) {
      return const SizedBox.shrink();
    }

    const color = AppColors.stunt;

    return Tooltip(
      message: context.l10n.showStunts,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(6),
          child: Ink(
            width: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.7)),
              color: color.withValues(alpha: 0.12),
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
                      context.l10n.stunts,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: color, fontSize: 8),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stuntCount.toString(),
                      style: const TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
