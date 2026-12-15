//lib/widgets/character/weapons/weapon_hand_picker.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/widgets/common/tap_tooltip.dart';

/// Two hands to take a melee weapon in: the main hand and the off hand. The
/// hand that holds the weapon is filled. Replaces the equip radio for
/// characters with Dual Weapon Style.
class WeaponHandPicker extends StatelessWidget {
  final MeleeWeapon weapon;
  final bool isInMainHand;
  final bool isInOffHand;
  final VoidCallback onTakeInMainHand;

  /// Takes the weapon in the off hand, or frees it when the weapon is there.
  /// Null for a weapon that never goes in the off hand, such as the Fist.
  final VoidCallback? onToggleOffHand;

  /// Why the weapon cannot go in the off hand, shown as a tooltip.
  final OffHandBlock? offHandBlock;

  const WeaponHandPicker({
    super.key,
    required this.weapon,
    required this.isInMainHand,
    required this.isInOffHand,
    required this.onTakeInMainHand,
    required this.onToggleOffHand,
    required this.offHandBlock,
  });

  String _blockText(AppLocalizations l10n, OffHandBlock block) =>
      switch (block) {
        OffHandBlock.noMainWeapon => l10n.offHandNoMainWeapon,
        OffHandBlock.inMainHand => l10n.offHandInMainHand,
        OffHandBlock.twoHanded => l10n.offHandTwoHanded,
        OffHandBlock.mainTwoHanded => l10n.offHandMainTwoHanded,
        OffHandBlock.notEnoughStrength => l10n.offHandNotEnoughStrength(
          DualWeaponService.requiredStrength(weapon) ?? 0,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onToggleOffHand = this.onToggleOffHand;
    final block = isInOffHand ? null : offHandBlock;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Hand(
            key: ValueKey('main_hand_${weapon.id}'),
            label: l10n.mainHandShort,
            tooltip: isInMainHand ? l10n.mainHand : l10n.takeInMainHand,
            isSelected: isInMainHand,
            onTap: isInMainHand ? null : onTakeInMainHand,
          ),
          if (onToggleOffHand == null)
            const SizedBox(width: _Hand.width)
          else
            _Hand(
              key: ValueKey('off_hand_${weapon.id}'),
              label: l10n.offHandShort,
              tooltip: block != null
                  ? _blockText(l10n, block)
                  : (isInOffHand ? l10n.freeOffHand : l10n.takeInOffHand),
              isSelected: isInOffHand,
              isMirrored: true,
              onTap: block == null ? onToggleOffHand : null,
            ),
        ],
      ),
    );
  }
}

class _Hand extends StatelessWidget {
  static const double width = 44;

  final String label;
  final String tooltip;
  final bool isSelected;

  // The off hand is the mirror image of the main one.
  final bool isMirrored;
  final VoidCallback? onTap;

  const _Hand({
    super.key,
    required this.label,
    required this.tooltip,
    required this.isSelected,
    required this.onTap,
    this.isMirrored = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : (onTap == null ? AppColors.disabled : AppColors.muted);

    final hand = Semantics(
      button: true,
      selected: isSelected,
      enabled: onTap != null,
      child: SizedBox(
        width: width,
        // As high as the roll buttons, so every row has the same layout.
        height: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.flip(
              flipX: isMirrored,
              child: Icon(
                isSelected ? Icons.back_hand : Icons.back_hand_outlined,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
      ),
    );

    // A hand that cannot be used tells why on a tap.
    if (onTap == null) return TapTooltip(message: tooltip, child: hand);

    return Tooltip(
      message: tooltip,
      child: InkResponse(onTap: onTap, radius: 24, child: hand),
    );
  }
}
