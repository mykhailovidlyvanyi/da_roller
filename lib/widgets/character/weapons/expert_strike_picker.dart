//lib/widgets/character/weapons/expert_strike_picker.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/services/expert_strike_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/common/tap_tooltip.dart';

// How much a warrior's Expert Strike moves between the attack and the damage
// roll of melee attacks. It stays as set: the damage is rolled after the
// attack.
class ExpertStrikePicker extends StatelessWidget {
  // Added to damage and taken off the attack, or the other way round below 0.
  final int value;
  final ValueChanged<int> onChanged;

  const ExpertStrikePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    const powerId = ExpertStrikeService.powerId;

    return Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TapTooltip(
          message: getClassPowerDescription(powerId, languageCode),
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              getClassPowerName(powerId, languageCode),
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        _button(
          key: 'expert-strike-attack',
          tooltip: value > -ExpertStrikeService.maxValue
              ? l10n.expertStrikeMoreAttack
              : '${l10n.expertStrikeMoreAttack}\n${l10n.expertStrikeLimit}',
          icon: Icons.remove,
          onPressed: value > -ExpertStrikeService.maxValue
              ? () => onChanged(value - 1)
              : null,
        ),
        SizedBox(
          width: 150,
          child: Text(
            value == 0
                ? l10n.expertStrikeOff
                : l10n.expertStrikeValue(
                    formatSignedModifier(-value),
                    formatSignedModifier(value),
                  ),
            key: const ValueKey('expert-strike-value'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: value == 0 ? AppColors.muted : AppColors.action,
              fontSize: 12,
            ),
          ),
        ),
        _button(
          key: 'expert-strike-damage',
          tooltip: value < ExpertStrikeService.maxValue
              ? l10n.expertStrikeMoreDamage
              : '${l10n.expertStrikeMoreDamage}\n${l10n.expertStrikeLimit}',
          icon: Icons.add,
          onPressed: value < ExpertStrikeService.maxValue
              ? () => onChanged(value + 1)
              : null,
        ),
      ],
    );
  }

  Widget _button({
    required String key,
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      key: ValueKey(key),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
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
