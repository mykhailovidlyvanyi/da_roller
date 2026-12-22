//lib/widgets/dice/history/roll_history_drawer.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/widgets/common/side_drawer.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';

// The roll history in a SideDrawer at the right edge of the space it is
// given. The space beside it stays free, so the dice can be rolled and the
// rolls seen as they come in.
class RollHistoryDrawer extends StatelessWidget {
  static const _maxPanelWidth = 420.0;

  final bool isOpen;
  final VoidCallback onToggle;

  // Tells when [entriesOf] changes.
  final Listenable history;

  // Oldest first, see RollHistoryPanel.
  final List<HistoryEntry> Function() entriesOf;
  final bool showsHiddenTargetNumbers;

  const RollHistoryDrawer({
    super.key,
    required this.isOpen,
    required this.onToggle,
    required this.history,
    required this.entriesOf,
    this.showsHiddenTargetNumbers = false,
  });

  // The width the drawer takes in a space [maxWidth] wide, with its handle.
  static double widthIn(double maxWidth, {required bool isOpen}) =>
      SideDrawer.handleSize.width + (isOpen ? _panelWidthIn(maxWidth) : 0);

  // Narrower than the space, so the handle fits beside it.
  static double _panelWidthIn(double maxWidth) =>
      max(0, min(_maxPanelWidth, maxWidth - SideDrawer.handleSize.width));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.centerRight,
        child: SideDrawer(
          side: DrawerSide.right,
          isHandleAtBottom: true,
          isOpen: isOpen,
          onToggle: onToggle,
          hideTooltip: l10n.hideRollHistory,
          showTooltip: l10n.showRollHistory,
          child: SizedBox(
            width: _panelWidthIn(constraints.maxWidth),
            child: ListenableBuilder(
              listenable: history,
              builder: (context, _) => RollHistoryPanel(
                entries: entriesOf(),
                showsHiddenTargetNumbers: showsHiddenTargetNumbers,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
