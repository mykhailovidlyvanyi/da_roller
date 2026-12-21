//lib/widgets/dice/dice_block.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/widgets/common/tap_tooltip.dart';

// A block of the dice panel about the last roll: [child] under an optional
// small label. The small x in its corner puts it away.
//
// With onPressed it is a button and a hover shows the tooltip. Without it a tap
// shows the tooltip too.
class DiceBlock extends StatelessWidget {
  // The size of every block, with the room for the x.
  static const double width = 72;
  static const double height = 40;

  final String? label;
  final Widget child;
  final Color color;

  // False leaves only the border, for a block that waits for its result.
  final bool isFilled;

  // A brighter fill, for a button whose panel is open.
  final bool isOpen;

  final String? tooltip;
  final VoidCallback? onPressed;

  // Null hides the x.
  final String dismissTooltip;
  final VoidCallback? onDismiss;

  // The x sits with its centre on the top right corner of the frame, its
  // bottom left quarter over the frame. The rest of it needs room at the top
  // and the right of the frame.
  static const double _dismissSize = 16;
  static const double _dismissRoom = _dismissSize / 2;

  const DiceBlock({
    super.key,
    this.label,
    required this.child,
    required this.color,
    this.isFilled = true,
    this.isOpen = false,
    required this.tooltip,
    this.onPressed,
    required this.dismissTooltip,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            top: _dismissRoom,
            right: _dismissRoom,
            child: _withTooltip(_buildFrame()),
          ),
          if (onDismiss != null)
            Positioned(top: 0, right: 0, child: _buildDismiss()),
        ],
      ),
    );
  }

  Widget _withTooltip(Widget frame) {
    final tooltip = this.tooltip;

    if (tooltip == null) return frame;

    return onPressed == null
        ? TapTooltip(message: tooltip, child: frame)
        : Tooltip(message: tooltip, child: frame);
  }

  Widget _buildFrame() {
    final label = this.label;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: color.withValues(alpha: isOpen ? 1 : 0.7),
            ),
            color: isFilled
                ? color.withValues(alpha: isOpen ? 0.3 : 0.12)
                : null,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: label == null
                    ? child
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: color, fontSize: 8),
                          ),
                          const SizedBox(height: 2),
                          child,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDismiss() {
    return Tooltip(
      message: dismissTooltip,
      child: Material(
        color: AppColors.surfaceRaised,
        shape: CircleBorder(side: BorderSide(color: color)),
        child: InkWell(
          onTap: onDismiss,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: _dismissSize,
            child: Icon(Icons.close, size: 11, color: color),
          ),
        ),
      ),
    );
  }
}
