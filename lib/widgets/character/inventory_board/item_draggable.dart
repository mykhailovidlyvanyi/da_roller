//lib/widgets/character/inventory_board/item_draggable.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/theme/app_colors.dart';

/// An item on its way between the table and the hero. [from] is null for one
/// from the table.
typedef DraggedItem = ({Object item, EquipmentSlot? from});

/// Makes [child] draggable: at once with a mouse, after a long press on a touch
/// screen, where a plain drag scrolls the sheet.
class ItemDraggable extends StatelessWidget {
  final DraggedItem data;
  final String name;
  final VoidCallback onDragStarted;

  /// Called when the item is dropped where nothing accepts it, even if the
  /// widget was scrolled away meanwhile.
  final VoidCallback onDragCanceled;
  final Widget child;

  const ItemDraggable({
    super.key,
    required this.data,
    required this.name,
    required this.onDragStarted,
    required this.onDragCanceled,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isTouch = switch (Theme.of(context).platform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => true,
      _ => false,
    };
    final feedback = _Feedback(name: name);
    final whenDragging = Opacity(opacity: 0.4, child: child);

    if (isTouch) {
      return LongPressDraggable<DraggedItem>(
        data: data,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback,
        childWhenDragging: whenDragging,
        onDragStarted: onDragStarted,
        onDraggableCanceled: (_, _) => onDragCanceled(),
        child: child,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: Draggable<DraggedItem>(
        data: data,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback,
        childWhenDragging: whenDragging,
        onDragStarted: onDragStarted,
        onDraggableCanceled: (_, _) => onDragCanceled(),
        child: child,
      ),
    );
  }
}

// Lies under the pointer, so it does not hide the slot it is over.
class _Feedback extends StatelessWidget {
  final String name;

  const _Feedback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(12, 8),
      child: Material(
        color: AppColors.surfaceRaised,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.action),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            name,
            style: const TextStyle(color: AppColors.foreground, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
