//lib/widgets/character/common/captioned_icon_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

// An icon with a short name under it and a tooltip that tells more. Grey when
// it cannot be pressed, or when [looksDisabled]: then it still works.
class CaptionedIconButton extends StatelessWidget {
  // The same for every button, so those of a list line up.
  static const double width = 56;

  final IconData icon;
  final String caption;
  final String tooltip;
  final Color color;
  final bool looksDisabled;
  final VoidCallback? onPressed;

  const CaptionedIconButton({
    super.key,
    required this.icon,
    required this.caption,
    required this.tooltip,
    required this.color,
    this.looksDisabled = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final shownColor = onPressed == null || looksDisabled
        ? AppColors.disabled
        : color;

    return Tooltip(
      message: tooltip,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: shownColor,
          disabledForegroundColor: shownColor,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          minimumSize: const Size(width, 40),
          maximumSize: const Size(width, double.infinity),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: shownColor),
            // A long name or large system text gets smaller, not cut.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                caption,
                maxLines: 1,
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
