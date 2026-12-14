//lib/widgets/dice/stunts/dice_stunts.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

// Stunt points of the last roll that could generate them, kept through
// later rolls that cannot, such as damage. Tapping it opens the stunts
// panel, or closes it when it is open. The small x in its corner drops the
// stunt points.
class DiceStunts extends StatelessWidget {
  // Null hides the button.
  final int? stuntPoints;

  // Whether the stunts panel is open: the button is filled brighter and
  // offers to close it.
  final bool isOpen;

  final VoidCallback? onPressed;

  // Drops the stunt points. Null hides the x.
  final VoidCallback? onDismiss;

  // The x sits with its centre on the top right corner of the button, its
  // bottom left quarter over the button. The rest of it needs room at the
  // top and the right of the button.
  static const double _dismissSize = 16;
  static const double _dismissRoom = _dismissSize / 2;

  const DiceStunts({
    super.key,
    required this.stuntPoints,
    this.isOpen = false,
    this.onPressed,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final stuntPoints = this.stuntPoints;

    if (stuntPoints == null) return const SizedBox.shrink();

    const color = AppColors.stunt;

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
                    context.l10n.stunts,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: color, fontSize: 8),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stuntPoints.toString(),
                    style: const TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final toggle = onPressed == null
        ? button
        : Tooltip(
            message: isOpen
                ? context.l10n.closeStunts
                : context.l10n.showStunts,
            child: button,
          );

    final onDismiss = this.onDismiss;

    if (onDismiss == null) return toggle;

    // Centred, so the x stays next to the button however wide the slot is.
    return Center(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: _dismissRoom,
              right: _dismissRoom,
            ),
            child: toggle,
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Tooltip(
              message: context.l10n.dismissStunts,
              child: Material(
                color: AppColors.surfaceRaised,
                shape: const CircleBorder(side: BorderSide(color: color)),
                child: InkWell(
                  onTap: onDismiss,
                  customBorder: const CircleBorder(),
                  child: const SizedBox.square(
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
