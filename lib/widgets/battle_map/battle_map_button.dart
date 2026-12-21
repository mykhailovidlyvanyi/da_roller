//lib/widgets/battle_map/battle_map_button.dart

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

// Opens the battle map over the current screen. The map is not ready for
// players yet, so only debug builds have the button.
class BattleMapButton extends StatelessWidget {
  final WidgetBuilder builder;

  const BattleMapButton({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return IconButton(
      onPressed: () =>
          Navigator.of(context).push<void>(MaterialPageRoute(builder: builder)),
      icon: const Icon(Icons.hexagon_outlined),
      tooltip: context.l10n.battleMap,
    );
  }
}
