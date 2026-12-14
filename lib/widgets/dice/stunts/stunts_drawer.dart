//lib/widgets/dice/stunts/stunts_drawer.dart

import 'package:material_ui/material_ui.dart';

// A panel that slides up out of the top edge of the dice panel. Place it
// with its bottom on that edge. A null child closes it: it slides back down
// showing its last child, then takes no room.
class StuntsDrawer extends StatefulWidget {
  static const duration = Duration(milliseconds: 250);

  // Room above the panel, and by default at its sides, for its shadow.
  static const shadowRoom = 24.0;

  final Widget? child;

  // Space between the panel and the left and right sides of the drawer.
  // Keep it at least shadowRoom wide, or the shadow is cut at the sides.
  final double left;
  final double right;

  const StuntsDrawer({
    super.key,
    this.child,
    this.left = shadowRoom,
    this.right = shadowRoom,
  });

  @override
  State<StuntsDrawer> createState() => _StuntsDrawerState();
}

class _StuntsDrawerState extends State<StuntsDrawer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: StuntsDrawer.duration,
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
  void didUpdateWidget(covariant StuntsDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);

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

    // The clip hides the part of the panel still below the dice panel's
    // edge. The padding leaves room inside it for the panel's shadow.
    return ClipRect(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          widget.left,
          StuntsDrawer.shadowRoom,
          widget.right,
          0,
        ),
        child: SlideTransition(position: _offset, child: child),
      ),
    );
  }
}
