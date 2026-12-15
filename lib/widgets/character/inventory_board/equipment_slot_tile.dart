//lib/widgets/character/inventory_board/equipment_slot_tile.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

/// How a slot answers to the item being dragged.
enum SlotDrop { none, accepts, refuses }

/// One slot of the hero: what it is for, the item in it and the button that
/// takes the item off.
class EquipmentSlotTile extends StatelessWidget {
  static const double height = 96;

  final String label;
  final IconData icon;

  // The off hand is the mirror image of the main one.
  final bool isIconMirrored;

  /// Name of the item, or null for an empty slot.
  final String? itemName;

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
  final VoidCallback? onUnequip;

  const EquipmentSlotTile({
    super.key,
    required this.label,
    required this.icon,
    this.isIconMirrored = false,
    required this.itemName,
    this.warning,
    this.isActive = true,
    this.drop = SlotDrop.none,
    this.isHovered = false,
    this.onDraw,
    this.onUnequip,
  });

  Color get _borderColor => switch (drop) {
    SlotDrop.accepts => AppColors.action,
    SlotDrop.refuses => AppColors.border,
    SlotDrop.none =>
      isActive && itemName != null ? AppColors.selected : AppColors.border,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itemName = this.itemName;
    final warning = this.warning;
    final onUnequip = this.onUnequip;
    final isDimmed =
        (drop == SlotDrop.refuses && warning == null) ||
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
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            warning != null && drop == SlotDrop.refuses
                                ? warning
                                : itemName ?? l10n.emptySlot,
                            maxLines: 3,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: warning != null
                                  ? AppColors.warning
                                  : (itemName == null
                                        ? AppColors.faint
                                        : AppColors.foreground),
                              fontSize: warning != null ? 10 : 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (itemName != null && onUnequip != null)
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  tooltip: l10n.unequip,
                  onPressed: onUnequip,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 28,
                  ),
                  icon: const Icon(
                    Icons.close,
                    size: 14,
                    color: AppColors.actionUndo,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final tooltip = [
      ?itemName,
      ?warning,
      if (onDraw != null) l10n.takeInHands,
    ].join('\n');

    return SizedBox(
      height: height,
      child: tooltip.isEmpty
          ? content
          : Tooltip(message: tooltip, child: content),
    );
  }
}
