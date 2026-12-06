//lib/widgets/dice/stunts/dice_stunts.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

class DiceStunts extends StatelessWidget {
  final bool hasStunts;
  final int? stuntCount;
  final bool isAttackRoll;
  final bool isRolling;

  const DiceStunts({
    super.key,
    required this.hasStunts,
    required this.stuntCount,
    required this.isAttackRoll,
    required this.isRolling,
  });

  @override
  Widget build(BuildContext context) {
    if (!isAttackRoll || isRolling || !hasStunts || stuntCount == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: 56,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.stunts,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.amberAccent, fontSize: 8),
          ),
          const SizedBox(height: 2),
          Text(
            stuntCount.toString(),
            style: const TextStyle(
              color: Colors.amberAccent,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
