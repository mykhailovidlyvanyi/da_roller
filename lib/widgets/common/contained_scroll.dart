//lib/widgets/common/contained_scroll.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

// Keeps one mouse wheel or trackpad gesture inside a nested scrollable,
// the way browsers do. By default a scrollable that reached its edge lets
// the rest of the gesture (e.g. trackpad momentum) pass to the scrollable
// around it, so the page starts scrolling.
// Here a gesture that starts while the block can still move in its direction
// stays in the block to its end. A new gesture that starts at the block's
// edge, pointing past it, scrolls the page.
// Wheel events have no start or end on the web, so a pause between events
// marks a new gesture.
// Wrap the scrollable itself: the scrollable gets each event first and only
// events it cannot use reach here.
class ContainedScroll extends StatefulWidget {
  static const Duration gesturePause = Duration(milliseconds: 300);

  final Widget child;

  const ContainedScroll({super.key, required this.child});

  @override
  State<ContainedScroll> createState() => _ContainedScrollState();
}

class _ContainedScrollState extends State<ContainedScroll> {
  ScrollMetrics? _metrics;
  Duration? _lastEventTime;
  bool _gestureInBlock = false;

  bool _onScrollNotification(Notification notification) {
    if (notification is ScrollNotification && notification.depth == 0) {
      _metrics = notification.metrics;
    } else if (notification is ScrollMetricsNotification &&
        notification.depth == 0) {
      _metrics = notification.metrics;
    }
    return false;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    final metrics = _metrics;
    if (event is! PointerScrollEvent || metrics == null) return;

    final delta = _deltaAlongAxis(event, metrics);
    if (delta == 0) return;

    final lastEventTime = _lastEventTime;
    _lastEventTime = event.timeStamp;

    final isNewGesture =
        lastEventTime == null ||
        event.timeStamp - lastEventTime > ContainedScroll.gesturePause;
    if (isNewGesture) _gestureInBlock = _canMove(metrics, delta);

    if (_gestureInBlock) {
      GestureBinding.instance.pointerSignalResolver.register(event, (_) {});
    }
  }

  bool _canMove(ScrollMetrics metrics, double delta) {
    return delta > 0
        ? metrics.pixels < metrics.maxScrollExtent
        : metrics.pixels > metrics.minScrollExtent;
  }

  // Mirrors how Scrollable reads the wheel: a held axis modifier (Shift)
  // turns a mouse wheel's vertical delta into a horizontal one, and a
  // reversed scrollable moves against the wheel.
  double _deltaAlongAxis(PointerScrollEvent event, ScrollMetrics metrics) {
    final modifiers = ScrollConfiguration.of(context).pointerAxisModifiers;
    final flipAxes =
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.logicalKeysPressed.any(modifiers.contains);
    final wheelAxis = flipAxes ? flipAxis(metrics.axis) : metrics.axis;

    final delta = switch (wheelAxis) {
      Axis.horizontal => event.scrollDelta.dx,
      Axis.vertical => event.scrollDelta.dy,
    };

    return axisDirectionIsReversed(metrics.axisDirection) ? -delta : delta;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _onPointerSignal,
      child: NotificationListener<Notification>(
        onNotification: _onScrollNotification,
        child: widget.child,
      ),
    );
  }
}
