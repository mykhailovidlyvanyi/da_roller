//lib/widgets/character/spells/spell_power_stepper.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';

// "-" and "+" around what the power step of a scaled spell gives, such as 3
// hours. "-" is disabled at the weakest version, "+" at the strongest one or
// when Mana does not pay for more.
class SpellPowerStepper extends StatelessWidget {
  final Spell spell;
  final SpellCasting casting;

  // Start of the keys, so the steppers of a spell can be in several places.
  final String keyPrefix;

  final MainAxisAlignment alignment;

  const SpellPowerStepper({
    super.key,
    required this.spell,
    required this.casting,
    required this.keyPrefix,
    this.alignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stepCost = spell.scaling!.stepCost;
    final step = casting.stepOf(spell);
    final canWeaken = step > 0;
    final canStrengthen = casting.canStrengthen(spell);
    final isAtLimit = spell.maxStep != null && step >= spell.maxStep!;

    return Row(
      mainAxisAlignment: alignment,
      children: [
        _button(
          key: '$keyPrefix-weaken-${spell.id}',
          icon: Icons.remove,
          tooltip: canWeaken ? l10n.spellWeaken(stepCost) : l10n.spellWeakest,
          onPressed: canWeaken
              ? () => casting.onStepChanged(spell, step - 1)
              : null,
        ),
        Flexible(
          child: Text(
            _label(l10n, step),
            key: ValueKey('$keyPrefix-step-${spell.id}'),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(color: AppColors.foreground, fontSize: 12),
          ),
        ),
        _button(
          key: '$keyPrefix-strengthen-${spell.id}',
          icon: Icons.add,
          tooltip: canStrengthen
              ? l10n.spellStrengthen(stepCost)
              : isAtLimit
              ? l10n.spellStrongest
              : l10n.spellNotEnoughManaToStrengthen,
          onPressed: canStrengthen
              ? () => casting.onStepChanged(spell, step + 1)
              : null,
        ),
      ],
    );
  }

  String _label(AppLocalizations l10n, int step) {
    final amount = spell.amountAt(step);
    final unit = spell.scaling?.unit;

    if (amount == null || unit == null) return l10n.spellPowerStep(step + 1);

    final text = switch (unit) {
      SpellScalingUnit.round => l10n.spellRounds(amount),
      SpellScalingUnit.minute => l10n.spellMinutes(amount),
      SpellScalingUnit.hour => l10n.spellHours(amount),
      SpellScalingUnit.target => l10n.spellTargets(amount),
    };

    // Without a base amount the units are added to what an attribute gives.
    return spell.scaling!.baseAmount == null ? '+$text' : text;
  }

  Widget _button({
    required String key,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      key: ValueKey(key),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 16,
        color: onPressed == null ? AppColors.disabled : AppColors.action,
      ),
    );
  }
}
