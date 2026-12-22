//lib/widgets/common/rising_drawer.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/common/raised_panel.dart';

// A panel that slides up out of an edge below it, such as the top edge of the
// dice panel or a tab under the battle map. Place it with its bottom on that
// edge. A null child closes it: it slides back down showing its last child,
// which takes no focus then, and after that takes no room.
class RisingDrawer extends StatefulWidget {
  static const defaultDuration = Duration(milliseconds: 250);

  final Widget? child;

  // Space between the panel and the left and right sides of the drawer.
  // Keep it at least RaisedPanel.shadowRoom wide, or the shadow is cut at the
  // sides.
  final double left;
  final double right;

  final Duration duration;

  const RisingDrawer({
    super.key,
    this.child,
    this.left = RaisedPanel.shadowRoom,
    this.right = RaisedPanel.shadowRoom,
    this.duration = defaultDuration,
  });

  @override
  State<RisingDrawer> createState() => _RisingDrawerState();
}

class _RisingDrawerState extends State<RisingDrawer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final _offset = Tween(begin: const Offset(0, 1), end: Offset.zero)
      .animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        ),
      );

  // The child shown while the drawer slides back down.
  Widget? _shownChild;

  @override
  void initState() {
    super.initState();
    _shownChild = widget.child;
    _controller.addStatusListener(_onStatusChanged);
    if (widget.child != null) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant RisingDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);

    _controller.duration = widget.duration;

    if (widget.child != null) {
      _shownChild = widget.child;
      _controller.forward();
    } else if (oldWidget.child != null) {
      _controller.reverse();
    }
  }

  // Drops the last child once the drawer is fully closed.
  void _onStatusChanged(AnimationStatus status) {
    if (status.isDismissed && widget.child == null) {
      setState(() {
        _shownChild = null;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = _shownChild;

    if (child == null) return const SizedBox.shrink();

    // The clip hides the part of the panel still below the edge. The padding
    // leaves room inside it for the panel's shadow.
    return ClipRect(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          widget.left,
          RaisedPanel.shadowRoom,
          widget.right,
          0,
        ),
        child: ExcludeFocus(
          excluding: widget.child == null,
          child: SlideTransition(position: _offset, child: child),
        ),
      ),
    );
  }
}
