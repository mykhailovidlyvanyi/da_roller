//lib/widgets/battle_map/battle_map_action_tabs.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/actions_section/actions_section.dart';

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
// stay in. A lowered panel takes no room, so the field under it stays free.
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
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          for (final cost in BattleMapActionTabs.costs)
            Positioned(
              left: BattleMapActionTabs.leftOf(cost)
                  .clamp(0, max(0, constraints.maxWidth - width)),
              top: 0,
              bottom: 0,
              width: width,
              // No higher than the space, so a long list scrolls.
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _Panel(
                  key: ValueKey('map-actions-panel-${cost.name}'),
                  isOpened: opened == cost,
                  child: panelOf(cost),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Panel extends StatefulWidget {
  final bool isOpened;
  final Widget child;

  const _Panel({super.key, required this.isOpened, required this.child});

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  // Whether the panel is up or on its way down. Once down, its content is
  // gone: no one sees it, and it would be found where it is not.
  late bool _hasContent = widget.isOpened;

  @override
  void didUpdateWidget(covariant _Panel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpened) _hasContent = true;
  }

  @override
  Widget build(BuildContext context) {
    final isOpened = widget.isOpened;

    return ClipRect(
      // The top edge rises with the panel, the rest is still in the tab.
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: isOpened ? 1 : 0,
        duration: BattleMapActionTabs.duration,
        curve: Curves.easeOutCubic,
        onEnd: () {
          if (!widget.isOpened) setState(() => _hasContent = false);
        },
        child: _hasContent
            ? ExcludeFocus(
                excluding: !isOpened,
                // The list has its own frame, as on the sheet.
                child: SingleChildScrollView(
                  primary: false,
                  child: widget.child,
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}
