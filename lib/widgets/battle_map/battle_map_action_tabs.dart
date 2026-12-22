//lib/widgets/battle_map/battle_map_action_tabs.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/actions_section/actions_section.dart';
import 'package:da_roller/widgets/common/raised_panel.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';

// The tabs of the major, minor and free actions under the battle map, and
// their panels over its bottom edge: the lists of the sheet. A tap on a tab
// raises its panel out of it and lowers any other, a tap again lowers it back.
// The tabs and the panels are apart, as the panels lie over the field and the
// tabs beside it. A panel is wider than its tab and stands on it with the
// same left edge.
abstract final class BattleMapActionTabs {
  static const costs = [ActionCost.major, ActionCost.minor, ActionCost.free];
  static const tabWidth = 150.0;
  static const spacing = 8.0;
  static const duration = Duration(milliseconds: 220);

  static const _radius = Radius.circular(8);

  // Where the tab of [cost] starts in the row of the tabs.
  static double leftOf(ActionCost cost) =>
      costs.indexOf(cost) * (tabWidth + spacing);

  static BoxDecoration _decoration(BorderRadius radius) => BoxDecoration(
    color: AppColors.surface,
    borderRadius: radius,
    border: Border.all(color: AppColors.border),
  );
}

// The row of the tabs. The arrow of a tab shows where its panel goes next.
class BattleMapActionTabRow extends StatelessWidget {
  final ActionCost? opened;
  final ValueChanged<ActionCost> onToggle;

  const BattleMapActionTabRow({
    super.key,
    required this.opened,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: BattleMapActionTabs.spacing,
      children: [
        for (final cost in BattleMapActionTabs.costs)
          _buildTab(context, cost, isOpened: opened == cost),
      ],
    );
  }

  Widget _buildTab(
    BuildContext context,
    ActionCost cost, {
    required bool isOpened,
  }) {
    const radius = BattleMapActionTabs._radius;
    final borderRadius = BorderRadius.only(
      // Square on top under a raised panel, so the two are one block.
      topLeft: isOpened ? Radius.zero : radius,
      topRight: isOpened ? Radius.zero : radius,
      bottomLeft: radius,
      bottomRight: radius,
    );

    return SizedBox(
      width: BattleMapActionTabs.tabWidth,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('map-actions-tab-${cost.name}'),
          borderRadius: borderRadius,
          onTap: () => onToggle(cost),
          child: Ink(
            decoration: BattleMapActionTabs._decoration(borderRadius),
            padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ActionsSection.titleOf(context.l10n, cost).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isOpened ? 0.5 : 0,
                  duration: BattleMapActionTabs.duration,
                  child: const Icon(
                    Icons.keyboard_arrow_up,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The panels, each over its tab, standing on the bottom edge of the space
// they are given and no higher than it. One near the right edge moves left to
// stay in. A panel rises in a RisingDrawer, as the stunts do over the dice
// panel, with the same shadow. A lowered panel takes no room, so the field
// under it stays free.
class BattleMapActionPanels extends StatelessWidget {
  final double width;
  final ActionCost? opened;
  final Widget Function(ActionCost cost) panelOf;

  const BattleMapActionPanels({
    super.key,
    required this.width,
    required this.opened,
    required this.panelOf,
  });

  @override
  Widget build(BuildContext context) {
    const room = RaisedPanel.shadowRoom;

    return LayoutBuilder(
      // The drawers reach out of the space by the room of the shadow.
      builder: (context, constraints) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final cost in BattleMapActionTabs.costs)
            Positioned(
              left:
                  BattleMapActionTabs.leftOf(cost)
                      .clamp(0, max(0, constraints.maxWidth - width)) -
                  room,
              top: -room,
              bottom: 0,
              width: width + room * 2,
              // No higher than the space, so a long list scrolls.
              child: Align(
                alignment: Alignment.bottomCenter,
                child: RisingDrawer(
                  duration: BattleMapActionTabs.duration,
                  child: opened == cost
                      ? DecoratedBox(
                          key: ValueKey('map-actions-panel-${cost.name}'),
                          // The list has its own frame, as on the sheet.
                          decoration: BoxDecoration(
                            borderRadius: ActionsSection.listRadius,
                            boxShadow: RaisedPanel.shadow,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: SingleChildScrollView(
                              primary: false,
                              child: panelOf(cost),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
