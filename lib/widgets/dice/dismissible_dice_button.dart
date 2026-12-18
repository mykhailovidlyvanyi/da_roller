//lib/widgets/dice/dismissible_dice_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

// A button of the dice panel about the last roll: a small label over [child].
// The small x in its corner puts it away.
class DismissibleDiceButton extends StatelessWidget {
  final String label;
  final Widget child;
  final Color color;

  // A brighter fill, for a button whose panel is open.
  final bool isOpen;

  final String tooltip;
  final VoidCallback? onPressed;

  // Null hides the x.
  final String dismissTooltip;
  final VoidCallback? onDismiss;

  // The x sits with its centre on the top right corner of the button, its
  // bottom left quarter over the button. The rest of it needs room at the
  // top and the right of the button.
  static const double _dismissSize = 16;
  static const double _dismissRoom = _dismissSize / 2;

  const DismissibleDiceButton({
    super.key,
    required this.label,
    required this.child,
    required this.color,
    this.isOpen = false,
    required this.tooltip,
    required this.onPressed,
    required this.dismissTooltip,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Ink(
          width: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: color.withValues(alpha: isOpen ? 1 : 0.7),
            ),
            color: color.withValues(alpha: isOpen ? 0.3 : 0.12),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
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
    );

    final main = onPressed == null
        ? button
        : Tooltip(message: tooltip, child: button);

    final onDismiss = this.onDismiss;

    if (onDismiss == null) return main;

    // Centred, so the x stays next to the button however wide the slot is.
    return Center(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: _dismissRoom,
              right: _dismissRoom,
            ),
            child: main,
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Tooltip(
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
            ),
          ),
        ],
      ),
    );
  }
}
