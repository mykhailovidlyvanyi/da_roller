//lib/widgets/common/side_drawer.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/common/raised_panel.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';

// The edge of the screen a SideDrawer slides behind.
enum DrawerSide { left, right }

// A panel at the left or right edge that slides out of sight behind it and
// back, with the motion of the RisingDrawer. Its handle, a small tab with an
// arrow on the inner side of the panel, always stays in sight. Both have one
// outline and one shadow, that of the RaisedPanel. A hidden panel keeps its
// state, such as its scroll. Place it at its edge over what it covers: the
// panel starts a little below the top, so its shadow has room there, and goes
// down to the bottom. Only the panel and the handle take taps.
class SideDrawer extends StatefulWidget {
  static const duration = RisingDrawer.defaultDuration;
  static const handleSize = Size(28, 56);

  // Between the top of the space and the panel.
  static const topGap = 16.0;

  // Between the handle and the end of the panel it is at.
  static const handleInset = 16.0;

  final DrawerSide side;

  // The handle is at the bottom of the panel, not at its top.
  final bool isHandleAtBottom;
  final bool isOpen;
  final VoidCallback onToggle;
  final Widget child;

  // The tooltips of the handle while the panel is shown and while it is not:
  // they name the panel.
  final String hideTooltip;
  final String showTooltip;

  const SideDrawer({
    super.key,
    required this.side,
    this.isHandleAtBottom = false,
    required this.isOpen,
    required this.onToggle,
    required this.hideTooltip,
    required this.showTooltip,
    required this.child,
  });

  @override
  State<SideDrawer> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SideDrawer.duration,
    value: widget.isOpen ? 1 : 0,
  );

  late final _shown = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  bool get _isLeft => widget.side == DrawerSide.left;

  @override
  void didUpdateWidget(covariant SideDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen == widget.isOpen) return;

    widget.isOpen ? _controller.forward() : _controller.reverse();
  }

  @override
  void dispose() {
    _shown.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final panel = _buildPanel();
    final handle = Align(
      alignment: widget.isHandleAtBottom
          ? Alignment.bottomCenter
          : Alignment.topCenter,
      widthFactor: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SideDrawer.handleInset),
        child: _buildHandle(),
      ),
    );

    final shape = _SideDrawerShape(
      isLeft: _isLeft,
      isHandleAtBottom: widget.isHandleAtBottom,
    );

    return Padding(
      padding: const EdgeInsets.only(top: SideDrawer.topGap),
      child: CustomPaint(
        painter: _SideDrawerShadowPainter(shape),
        foregroundPainter: _SideDrawerOutlinePainter(shape),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _isLeft ? [panel, handle] : [handle, panel],
        ),
      ),
    );
  }

  Widget _buildPanel() {
    return SizeTransition(
      axis: Axis.horizontal,
      // Holds on to the inner side of the panel, so it slides and does not
      // shrink.
      alignment: _isLeft ? Alignment.centerRight : Alignment.centerLeft,
      sizeFactor: _shown,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Visibility(
          visible: !_controller.isDismissed,
          maintainState: true,
          child: child!,
        ),
        child: ExcludeFocus(
          excluding: !widget.isOpen,
          child: ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: _isLeft ? Radius.zero : _SideDrawerShape.radius,
              topRight: _isLeft ? _SideDrawerShape.radius : Radius.zero,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    final borderRadius = _isLeft
        ? const BorderRadius.horizontal(right: _SideDrawerShape.radius)
        : const BorderRadius.horizontal(left: _SideDrawerShape.radius);

    return Tooltip(
      message: widget.isOpen ? widget.hideTooltip : widget.showTooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: widget.onToggle,
          child: SizedBox.fromSize(
            size: SideDrawer.handleSize,
            child: RotationTransition(
              // Points where the panel goes next.
              turns: Tween(
                begin: _isLeft ? 0.5 : 0.0,
                end: _isLeft ? 0.0 : 0.5,
              ).animate(_shown),
              child: const Icon(Icons.chevron_left, color: AppColors.secondary),
            ),
          ),
        ),
      ),
    );
  }
}

// Where the panel and the handle are in a drawer of a given size, whatever
// part of the panel is in sight.
@immutable
class _SideDrawerShape {
  static const radius = Radius.circular(8);

  final bool isLeft;
  final bool isHandleAtBottom;

  const _SideDrawerShape({
    required this.isLeft,
    required this.isHandleAtBottom,
  });

  double _panelWidth(Size size) => size.width - SideDrawer.handleSize.width;

  // The part of the panel in sight, larger by [spread] at the top and on the
  // inner side, and by [outside] past the edge of the screen and the bottom.
  // Null when the panel is hidden.
  RRect? panel(Size size, {double spread = 0, double outside = 0}) {
    final width = _panelWidth(size);
    if (width <= 0) return null;

    // No wider than the panel, so the shadow fades out with it.
    final inner = width + min(spread, width);

    return RRect.fromLTRBAndCorners(
      isLeft ? -outside : size.width - inner,
      -spread,
      isLeft ? inner : size.width + outside,
      size.height + outside,
      topLeft: isLeft ? Radius.zero : radius,
      topRight: isLeft ? radius : Radius.zero,
    );
  }

  RRect handle(Size size) {
    const handleSize = SideDrawer.handleSize;
    final left = isLeft ? _panelWidth(size) : 0.0;
    final top = isHandleAtBottom
        ? size.height - SideDrawer.handleInset - handleSize.height
        : SideDrawer.handleInset;

    return RRect.fromRectAndCorners(
      Offset(left, top) & handleSize,
      topLeft: isLeft ? Radius.zero : radius,
      bottomLeft: isLeft ? Radius.zero : radius,
      topRight: isLeft ? radius : Radius.zero,
      bottomRight: isLeft ? radius : Radius.zero,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _SideDrawerShape &&
      other.isLeft == isLeft &&
      other.isHandleAtBottom == isHandleAtBottom;

  @override
  int get hashCode => Object.hash(isLeft, isHandleAtBottom);
}

// One shadow under both, so the panel throws none on its handle.
class _SideDrawerShadowPainter extends CustomPainter {
  final _SideDrawerShape shape;

  const _SideDrawerShadowPainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    for (final shadow in RaisedPanel.shadow) {
      final spread = shadow.spreadRadius;
      final handle = Path()..addRRect(shape.handle(size).inflate(spread));
      final panel = shape.panel(size, spread: spread);

      canvas.drawPath(
        panel == null
            ? handle
            : Path.combine(
                PathOperation.union,
                handle,
                Path()..addRRect(panel),
              ),
        shadow.toPaint(),
      );
    }
  }

  // The space beside the handle lets the taps through.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_SideDrawerShadowPainter oldDelegate) =>
      oldDelegate.shape != shape;
}

class _SideDrawerOutlinePainter extends CustomPainter {
  final _SideDrawerShape shape;

  const _SideDrawerOutlinePainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    final handle = Path()..addRRect(shape.handle(size).deflate(0.5));
    // No line along the edge of the screen and the bottom.
    final panel = shape.panel(size, spread: -0.5, outside: 1);

    // The handle ends half a line short of the panel, so it is drawn a line
    // into it for the two to be one.
    final joined = handle.shift(Offset(shape.isLeft ? -1 : 1, 0));

    canvas.drawPath(
      panel == null
          ? handle
          : Path.combine(
              PathOperation.union,
              Path.combine(PathOperation.union, handle, joined),
              Path()..addRRect(panel),
            ),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.border,
    );
  }

  // The outline is over the panel but takes no taps from it.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_SideDrawerOutlinePainter oldDelegate) =>
      oldDelegate.shape != shape;
}
