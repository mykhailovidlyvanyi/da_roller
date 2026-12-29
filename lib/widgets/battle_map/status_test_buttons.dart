//lib/widgets/battle_map/status_test_buttons.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/theme/app_colors.dart';

// TODO: Remove. Temporary buttons to see the bars of the status card move, so
// their labels are not translated.
class StatusTestButtons extends StatelessWidget {
  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onChanged;

  // Whether a spell keeps Health from coming back.
  final bool isHealingForbidden;

  const StatusTestButtons({
    super.key,
    required this.combat,
    required this.onChanged,
    this.isHealingForbidden = false,
  });

  static const int _amount = 10;

  @override
  Widget build(BuildContext context) {
    final hasMana = combat.maxMana != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        _row([
          _button(
            '-$_amount HP',
            AppColors.health,
            () => combat.takeDamage(_amount),
          ),
          _button(
            '+$_amount HP',
            AppColors.health,
            isHealingForbidden ? null : () => combat.heal(_amount),
          ),
          _button(
            '+$_amount bonus HP',
            AppColors.health,
            () => combat.bonusHealth += _amount,
          ),
        ]),
        _row([
          _button(
            '-$_amount MP',
            AppColors.mana,
            hasMana
                ? () => combat.spendMana(min(_amount, combat.availableMana))
                : null,
          ),
          _button(
            '+$_amount MP',
            AppColors.mana,
            hasMana ? () => combat.restoreMana(_amount) : null,
          ),
          _button(
            '+$_amount bonus MP',
            AppColors.mana,
            hasMana ? () => combat.bonusMana += _amount : null,
          ),
        ]),
      ],
    );
  }

  Widget _row(List<Widget> buttons) =>
      Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: buttons);

  Widget _button(String label, Color color, VoidCallback? change) {
    return FilledButton(
      onPressed: change == null
          ? null
          : () {
              change();
              onChanged(combat);
            },
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.surfaceRaised,
        disabledBackgroundColor: AppColors.surface,
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 32),
      ),
      child: Text(label),
    );
  }
}
