//lib/widgets/character/inventory_board/item_draggable.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/widgets/common/adaptive_draggable.dart';

/// An item on its way between the table and the hero. [from] is null for one
/// from the table.
typedef DraggedItem = ({Object item, EquipmentSlot? from});

/// Makes [child] an item that can be dragged, see [AdaptiveDraggable].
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
  Widget build(BuildContext context) => AdaptiveDraggable<DraggedItem>(
    data: data,
    feedback: DragLabel(name),
    onDragStarted: onDragStarted,
    onDragCanceled: onDragCanceled,
    child: child,
  );
}
