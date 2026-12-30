//lib/widgets/common/adaptive_draggable.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

/// Makes [child] draggable: at once with a mouse, after a long press on a touch
/// screen, where a plain drag scrolls what it is in.
class AdaptiveDraggable<T extends Object> extends StatelessWidget {
  final T data;

  /// What is seen under the pointer, see [DragLabel].
  final Widget feedback;
  final VoidCallback? onDragStarted;

  /// Called when it is dropped where nothing accepts it, even if the widget was
  /// scrolled away meanwhile.
  final VoidCallback? onDragCanceled;
  final Widget child;

  const AdaptiveDraggable({
    super.key,
    required this.data,
    required this.feedback,
    this.onDragStarted,
    this.onDragCanceled,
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
    final whenDragging = Opacity(opacity: 0.4, child: child);

    if (isTouch) {
      return LongPressDraggable<T>(
        data: data,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback,
        childWhenDragging: whenDragging,
        onDragStarted: onDragStarted,
        onDraggableCanceled: (_, _) => onDragCanceled?.call(),
        child: child,
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: Draggable<T>(
        data: data,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback,
        childWhenDragging: whenDragging,
        onDragStarted: onDragStarted,
        onDraggableCanceled: (_, _) => onDragCanceled?.call(),
        child: child,
      ),
    );
  }
}

/// The name of what is dragged. It lies under the pointer, so it does not hide the
/// place it is over.
class DragLabel extends StatelessWidget {
  final String name;

  const DragLabel(this.name, {super.key});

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
