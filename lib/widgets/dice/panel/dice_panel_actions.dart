//lib/widgets/dice/panel/dice_panel_actions.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

class DicePanelActions extends StatelessWidget {
  final bool isRolling;
  final VoidCallback onOpenSkinSelection;
  final VoidCallback onRollAll;

  const DicePanelActions({
    super.key,
    required this.isRolling,
    required this.onOpenSkinSelection,
    required this.onRollAll,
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
            color: Colors.white70,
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
            color: Colors.white,
            size: 20,
          ),
          tooltip: context.l10n.rollAll,
        ),
      ],
    );
  }
}
