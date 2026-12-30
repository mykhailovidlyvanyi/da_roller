//lib/widgets/common/adaptive_draggable.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

/// Makes [child] draggable: with a mouse once it has moved far enough not to be a click,
/// with a finger or a stylus after a long press, as a plain drag of theirs scrolls what it
/// is in. The pointer tells which, not the platform: a computer may have a touch screen.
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
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: _PointerDraggable<T>(
      data: data,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: feedback,
      childWhenDragging: Opacity(opacity: 0.4, child: child),
      onDragStarted: onDragStarted,
      onDraggableCanceled: (_, _) => onDragCanceled?.call(),
      child: child,
    ),
  );
}

class _PointerDraggable<T extends Object> extends Draggable<T> {
  const _PointerDraggable({
    super.key,
    required super.data,
    required super.dragAnchorStrategy,
    required super.feedback,
    required super.childWhenDragging,
    required super.onDragStarted,
    required super.onDraggableCanceled,
    required super.child,
  });

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) {
    final recognizer = _PointerDragRecognizer();
    return recognizer
      ..onStart = (position) {
        final drag = onStart(position);
        // The finger feels that the hold is over, as with LongPressDraggable.
        if (drag != null && recognizer.isHeld) HapticFeedback.selectionClick();
        return drag;
      };
  }
}

/// Waits for a hold, but for a mouse or a trackpad only for some way.
class _PointerDragRecognizer extends DelayedMultiDragGestureRecognizer {
  /// Whether the last pointer has to be held.
  bool isHeld = false;

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) {
    isHeld = switch (event.kind) {
      PointerDeviceKind.mouse || PointerDeviceKind.trackpad => false,
      _ => true,
    };
    return isHeld
        ? super.createNewPointerState(event)
        : _MouseDragState(event.position, event.kind, gestureSettings);
  }
}

class _MouseDragState extends MultiDragPointerState {
  /// How far the mouse may move in a click. The library takes a drag after 1 pixel.
  static const double _clickSlop = 8;

  GestureMultiDragStartCallback? _starter;

  _MouseDragState(super.initialPosition, super.kind, super.gestureSettings);

  bool get _isFarEnough => pendingDelta!.distance > _clickSlop;

  @override
  void checkForResolutionAfterMove() {
    if (!_isFarEnough) return;

    if (_starter case final starter?) {
      _starter = null;
      starter(initialPosition);
    } else {
      resolve(GestureDisposition.accepted);
    }
  }

  // Comes at once when nothing else under the mouse waits for a gesture.
  @override
  void accepted(GestureMultiDragStartCallback starter) {
    if (_isFarEnough) {
      starter(initialPosition);
    } else {
      _starter = starter;
    }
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
