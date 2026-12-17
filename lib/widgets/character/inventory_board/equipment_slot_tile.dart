//lib/widgets/character/inventory_board/equipment_slot_tile.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/inventory_board/item_stat.dart';

/// How a slot answers to the item being dragged.
enum SlotDrop { none, accepts, refuses }

/// One slot of the hero: what it is for, the item in it and the button that
/// takes the item off.
class EquipmentSlotTile extends StatelessWidget {
  static const double height = 110;

  final String label;
  final IconData icon;

  // The off hand is the mirror image of the main one.
  final bool isIconMirrored;

  /// Name of the item, or null for an empty slot.
  final String? itemName;

  /// What the slot is left with when the dragged item goes to another one.
  final String? newItemName;

  /// The main numbers of the item, such as its damage.
  final List<String> stats;

  /// Those of the dragged item while it can go here, or of [newItemName]. Shown
  /// under [stats].
  final List<ComparedStat> newStats;

  /// Whether [stats] go away with the item instead of changing to [newStats],
  /// such as the Defence of a shield when a weapon takes its place.
  final bool losesStats;

  /// How many pieces of ammunition there are. Null for other items.
  final int? quantity;

  /// Called with 1 or -1.
  final ValueChanged<int>? onQuantityChanged;

  /// Why the dragged item cannot go here, or what is wrong with the item in
  /// the slot.
  final String? warning;

  /// Whether the item is in use now: false for the set put away.
  final bool isActive;

  final SlotDrop drop;

  /// Whether the dragged item is right above the slot.
  final bool isHovered;

  /// Takes the set of the slot in the hands. Null when it is there already.
  final VoidCallback? onDraw;

  /// Null for an empty slot, also when [itemName] is the Fist of an empty hand.
  final VoidCallback? onUnequip;

  /// Opens the editor of the item. Null for an empty slot.
  final VoidCallback? onEdit;

  const EquipmentSlotTile({
    super.key,
    required this.label,
    required this.icon,
    this.isIconMirrored = false,
    required this.itemName,
    this.newItemName,
    this.stats = const [],
    this.newStats = const [],
    this.losesStats = false,
    this.quantity,
    this.onQuantityChanged,
    this.warning,
    this.isActive = true,
    this.drop = SlotDrop.none,
    this.isHovered = false,
    this.onDraw,
    this.onUnequip,
    this.onEdit,
  });

  Color get _borderColor => switch (drop) {
    SlotDrop.accepts => AppColors.action,
    SlotDrop.refuses => AppColors.border,
    SlotDrop.none =>
      isActive && onUnequip != null ? AppColors.selected : AppColors.border,
  };

  static const String _separator = ' · ';

  // One line of small text, made smaller still when it does not fit.
  Widget _line(List<InlineSpan> spans) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      style: const TextStyle(color: AppColors.muted, fontSize: 11),
    ),
  );

  // An icon, as not every font has the arrow character.
  static const InlineSpan _arrow = WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: Padding(
      padding: EdgeInsets.only(right: 2),
      child: Icon(Icons.arrow_forward, size: 11, color: AppColors.muted),
    ),
  );

  List<InlineSpan> get _newStats => [
    if (stats.isNotEmpty) _arrow,
    for (final (index, stat) in newStats.indexed) ...[
      if (index > 0) const TextSpan(text: _separator),
      TextSpan(
        text: stat.text,
        style: TextStyle(
          color: switch (stat.change) {
            > 0 => AppColors.action,
            < 0 => AppColors.error,
            _ => AppColors.foreground,
          },
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  ];

  Widget _buildQuantity(AppLocalizations l10n, int quantity) {
    Widget button(String key, String tooltip, IconData icon, int change) {
      final isOff = quantity + change < 0;

      return IconButton(
        key: ValueKey(key),
        tooltip: tooltip,
        onPressed: isOff ? null : () => onQuantityChanged?.call(change),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 28, height: 26),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(
          icon,
          size: 16,
          color: isOff ? AppColors.disabled : AppColors.action,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        button('ammunition-less', l10n.oneLess, Icons.remove, -1),
        Flexible(
          child: _line([
            TextSpan(
              text: '$quantity',
              style: TextStyle(
                color: quantity == 0 ? AppColors.error : AppColors.foreground,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ]),
        ),
        button('ammunition-more', l10n.oneMore, Icons.add, 1),
      ],
    );
  }

  Widget _cornerButton({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.compact,
    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
    icon: Icon(icon, size: 14, color: color),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itemName = this.itemName;
    final warning = this.warning;
    final quantity = this.quantity;
    // Why the dragged item cannot go here takes the place of everything else.
    final refusal = drop == SlotDrop.refuses ? warning : null;
    final onUnequip = this.onUnequip;
    final isDimmed =
        (drop == SlotDrop.refuses &&
            warning == null &&
            newStats.isEmpty &&
            !losesStats) ||
        (drop == SlotDrop.none && !isActive);

    final content = Material(
      color: isHovered ? AppColors.border : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: _borderColor,
          width: drop == SlotDrop.accepts ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDraw,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Opacity(
                  opacity: isDimmed ? 0.5 : 1,
                  child: Column(
                    children: [
                      Transform.flip(
                        flipX: isIconMirrored,
                        child: Icon(icon, size: 18, color: AppColors.muted),
                      ),
                      const SizedBox(height: 2),
                      _line([
                        TextSpan(
                          text: refusal == null ? warning ?? label : label,
                          style: TextStyle(
                            color: refusal == null && warning != null
                                ? AppColors.warning
                                : AppColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ]),
                      Expanded(
                        child: Center(
                          child: Text.rich(
                            TextSpan(
                              text: refusal ?? itemName ?? l10n.emptySlot,
                              children: [
                                if (newItemName case final newName?) ...[
                                  const TextSpan(text: ' '),
                                  _arrow,
                                  TextSpan(text: newName),
                                ],
                              ],
                            ),
                            maxLines: newStats.isEmpty || newItemName != null
                                ? 3
                                : 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: refusal != null
                                  ? AppColors.warning
                                  : itemName == null
                                  ? AppColors.faint
                                  : onUnequip == null
                                  ? AppColors.secondary
                                  : AppColors.foreground,
                              fontSize: refusal != null
                                  ? 10
                                  : newItemName != null
                                  ? 11
                                  : 12,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                      if (refusal == null) ...[
                        if (stats.isNotEmpty)
                          _line([
                            TextSpan(
                              text: stats.join(_separator),
                              style: losesStats
                                  ? const TextStyle(
                                      color: AppColors.error,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: AppColors.error,
                                    )
                                  : TextStyle(
                                      color: newStats.isEmpty
                                          ? AppColors.secondary
                                          : AppColors.muted,
                                    ),
                            ),
                          ]),
                        if (newStats.isNotEmpty) _line(_newStats),
                        if (quantity != null) _buildQuantity(l10n, quantity),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (itemName != null && onUnequip != null)
              Positioned(
                top: 0,
                right: 0,
                child: _cornerButton(
                  tooltip: l10n.unequip,
                  icon: Icons.close,
                  color: AppColors.actionUndo,
                  onPressed: onUnequip,
                ),
              ),
            if (onEdit case final onEdit?)
              Positioned(
                top: 0,
                left: 0,
                child: _cornerButton(
                  tooltip: l10n.editItem,
                  icon: Icons.edit_outlined,
                  color: AppColors.muted,
                  onPressed: onEdit,
                ),
              ),
          ],
        ),
      ),
    );

    final tooltip = [
      ?itemName,
      if (stats.isNotEmpty) stats.join(_separator),
      ?warning,
      if (onDraw != null) l10n.takeInHands,
    ].join('\n');

    return SizedBox(
      height: height,
      child: tooltip.isEmpty
          ? content
          : Tooltip(
              message: tooltip,
              // A long press drags the item instead.
              triggerMode: TooltipTriggerMode.manual,
              child: content,
            ),
    );
  }
}
