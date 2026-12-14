//lib/widgets/dice/results/dice_results.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';

class DiceResults extends StatelessWidget {
  final List<int?> results;
  final int diceCount;
  final int? modifier;
  final String modifierLabel;

  // Shown in its own slot after the modifier. The slot stays empty when
  // null, so the total keeps its place between rolls.
  final int? extraModifier;
  final String extraModifierLabel;

  // Shown in its own slot after the extra modifier, kept empty the same way.
  final int? bonusModifier;
  final String bonusModifierLabel;

  final int? selectedSingleDieIndex;

  const DiceResults({
    super.key,
    required this.results,
    required this.diceCount,
    required this.modifier,
    required this.modifierLabel,
    this.extraModifier,
    this.extraModifierLabel = '',
    this.bonusModifier,
    this.bonusModifierLabel = '',
    required this.selectedSingleDieIndex,
  });

  @override
  Widget build(BuildContext context) {
    const resultItemWidth = 56.0;
    const resultItemHeight = 28.0;
    final l10n = context.l10n;

    final displayDiceCount = diceCount < 3 ? 3 : diceCount;

    final isSingleRoll = selectedSingleDieIndex != null;

    final allDiceRolled = isSingleRoll
        ? selectedSingleDieIndex! < results.length &&
              results[selectedSingleDieIndex!] != null
        : diceCount <= results.length &&
              results.take(diceCount).every((value) => value != null);

    final diceSum = allDiceRolled
        ? isSingleRoll
              ? results[selectedSingleDieIndex!]!
              : results
                    .take(diceCount)
                    .fold<int>(0, (sum, value) => sum + value!)
        : null;

    final total = diceSum != null
        ? diceSum +
              (modifier ?? 0) +
              (extraModifier ?? 0) +
              (bonusModifier ?? 0)
        : null;

    Widget resultItem(String label, int? value, {Color? color}) {
      return SizedBox(
        width: resultItemWidth,
        height: resultItemHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 7),
            ),
            Text(
              value?.toString() ?? '-',
              style: TextStyle(
                color: color ?? AppColors.foreground,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    Widget modifierSlot(String label, int? value, String emptySlotKey) {
      if (value == null) {
        return SizedBox(
          key: ValueKey(emptySlotKey),
          width: resultItemWidth,
          height: resultItemHeight,
        );
      }

      return resultItem(
        label.isEmpty ? l10n.modifier : label,
        value,
        color: AppColors.diceModifier,
      );
    }

    Widget totalItem() {
      return SizedBox(
        width: resultItemWidth,
        height: resultItemHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.total,
              style: const TextStyle(color: AppColors.muted, fontSize: 7),
            ),
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.diceTotal, width: 1.5),
              ),
              child: Text(
                total?.toString() ?? '-',
                style: const TextStyle(
                  color: AppColors.diceTotal,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ContainedScroll(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            for (int i = 0; i < displayDiceCount; i++)
              resultItem(
                i == 2 ? l10n.dragonDie : l10n.dieNumber(i + 1),
                i < diceCount && i < results.length ? results[i] : null,
                color: i == 2 ? AppColors.diceDragon : null,
              ),
            resultItem(l10n.diceSumLabel, diceSum, color: AppColors.diceSum),
            resultItem(
              modifierLabel.isEmpty ? l10n.modifier : modifierLabel,
              modifier,
              color: AppColors.diceModifier,
            ),
            modifierSlot(
              extraModifierLabel,
              extraModifier,
              'extraModifierSlot',
            ),
            modifierSlot(
              bonusModifierLabel,
              bonusModifier,
              'bonusModifierSlot',
            ),
            totalItem(),
          ],
        ),
      ),
    );
  }
}
