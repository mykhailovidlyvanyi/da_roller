//lib/widgets/battle_map/roll_panels.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/dice/history/roll_history_drawer.dart';
import 'package:da_roller/widgets/common/side_drawer.dart';

// The panels with the rolls that are awaited, one under the other, over the battle map
// as over the sheets. They move aside with the roll history, as far as there is room.
class RollPanels extends StatelessWidget {
  final bool isHistoryOpen;

  // At the top over the battle map, as the buttons of the turn are under it.
  final bool isAtTop;

  // As wide as [panelWidth] each.
  final double panelWidth;
  final List<Widget> children;

  const RollPanels({
    super.key,
    required this.isHistoryOpen,
    required this.isAtTop,
    required this.panelWidth,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => AnimatedPadding(
      duration: SideDrawer.duration,
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(
        right: max(
          0,
          min(
            RollHistoryDrawer.widthIn(
                  constraints.maxWidth,
                  isOpen: isHistoryOpen,
                ) +
                12,
            constraints.maxWidth - panelWidth,
          ),
        ),
      ),
      child: Align(
        alignment: isAtTop ? Alignment.topRight : Alignment.bottomRight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [for (final child in children) Flexible(child: child)],
        ),
      ),
    ),
  );
}
