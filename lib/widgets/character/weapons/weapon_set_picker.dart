//lib/widgets/character/weapons/weapon_set_picker.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

/// What the character holds now: the weapons and the shield of both hands, or
/// the bow. A tap changes it without taking an action of the turn, for an NPC
/// and for a hero out of combat.
class WeaponSetPicker extends StatelessWidget {
  final String handsLabel;
  final String bowLabel;
  final bool isBowInHands;
  final ValueChanged<bool> onChanged;

  const WeaponSetPicker({
    super.key,
    required this.handsLabel,
    required this.bowLabel,
    required this.isBowInHands,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          context.l10n.inHands,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        _choice(
          key: 'weapon-set-hands',
          label: handsLabel,
          isSelected: !isBowInHands,
          value: false,
        ),
        _choice(
          key: 'weapon-set-bow',
          label: bowLabel,
          isSelected: isBowInHands,
          value: true,
        ),
      ],
    );
  }

  Widget _choice({
    required String key,
    required String label,
    required bool isSelected,
    required bool value,
  }) {
    return ChoiceChip(
      key: ValueKey(key),
      label: Text(label, overflow: TextOverflow.ellipsis),
      selected: isSelected,
      onSelected: (_) {
        if (!isSelected) onChanged(value);
      },
    );
  }
}
