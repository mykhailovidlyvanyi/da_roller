//lib/widgets/dice/panel/dice_panel_actions.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

class DicePanelActions extends StatelessWidget {
  final bool isRolling;
  final VoidCallback onOpenSkinSelection;
  final VoidCallback onRollAll;

  // Opens or closes the roll history of the character. Without it the button is not
  // shown, as when the dice are rolled without a character.
  final VoidCallback? onToggleHistory;

  const DicePanelActions({
    super.key,
    required this.isRolling,
    required this.onOpenSkinSelection,
    required this.onRollAll,
    this.onToggleHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          onPressed: isRolling ? null : onOpenSkinSelection,
          icon: const Icon(
            Icons.palette_outlined,
            color: AppColors.secondary,
            size: 20,
          ),
          tooltip: context.l10n.diceSkins,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          onPressed: isRolling ? null : onRollAll,
          icon: const Icon(
            Icons.casino_outlined,
            color: AppColors.foreground,
            size: 20,
          ),
          tooltip: context.l10n.rollAll,
        ),
        if (onToggleHistory != null)
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            onPressed: onToggleHistory,
            icon: const Icon(
              Icons.history,
              color: AppColors.secondary,
              size: 20,
            ),
            tooltip: context.l10n.rollHistory,
          ),
      ],
    );
  }
}
