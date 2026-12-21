//lib/widgets/battle_map/battle_map_button.dart

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

// Opens the battle map in place of the sheet. The map is not ready for
// players yet, so only debug builds have the button.
class BattleMapButton extends StatelessWidget {
  final VoidCallback onPressed;

  const BattleMapButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.hexagon_outlined),
      tooltip: context.l10n.battleMap,
    );
  }
}
