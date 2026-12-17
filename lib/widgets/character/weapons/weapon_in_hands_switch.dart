//lib/widgets/character/weapons/weapon_in_hands_switch.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

/// Says that [weapon] is in the hands, or offers to change to it. The change
/// takes no action of the turn, for an NPC and for a hero out of combat.
class WeaponInHandsSwitch extends StatelessWidget {
  final String weapon;
  final bool isInHands;
  final VoidCallback onSwitch;

  const WeaponInHandsSwitch({
    super.key,
    required this.weapon,
    required this.isInHands,
    required this.onSwitch,
  });

  // The same in both states, so a switch does not move the sheet.
  static const double _height = 36;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SizedBox(
      height: _height,
      child: isInHands
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.back_hand, size: 16, color: AppColors.muted),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.weaponInHands(weapon),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : OutlinedButton.icon(
              onPressed: onSwitch,
              icon: const Icon(Icons.sync, size: 16),
              label: Text(
                l10n.switchToWeapon(weapon),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColors.action,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(fontSize: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
    );
  }
}
