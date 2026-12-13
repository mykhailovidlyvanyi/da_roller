//lib/widgets/character/combat/dying_rounds_card.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

/// Rounds a dying character has left: one checkbox per round. Checking a box
/// marks every round up to it as passed, unchecking it takes that round and
/// those after it back.
class DyingRoundsCard extends StatelessWidget {
  final int rounds;
  final int roundsPassed;
  final ValueChanged<int> onRoundsPassedChanged;

  const DyingRoundsCard({
    super.key,
    required this.rounds,
    required this.roundsPassed,
    required this.onRoundsPassedChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOver = roundsPassed >= rounds;

    return Container(
      key: const ValueKey('dying_rounds_card'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.dyingSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.dying.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.dyingRounds,
            style: const TextStyle(
              color: AppColors.dying,
              fontSize: 9,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            children: [
              for (var i = 0; i < rounds; i++)
                Checkbox(
                  key: ValueKey('dying_round_$i'),
                  value: i < roundsPassed,
                  onChanged: (_) =>
                      onRoundsPassedChanged(i < roundsPassed ? i : i + 1),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: const VisualDensity(
                    horizontal: VisualDensity.minimumDensity,
                    vertical: VisualDensity.minimumDensity,
                  ),
                  activeColor: AppColors.dying,
                  side: const BorderSide(color: AppColors.faint),
                  semanticLabel: l10n.dyingRound(i + 1),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isOver ? l10n.dyingRoundsOver : l10n.dyingRoundsHint,
            style: TextStyle(
              color: isOver ? AppColors.dying : AppColors.muted,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
