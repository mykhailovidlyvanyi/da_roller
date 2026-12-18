//lib/widgets/character/actions_section/guard_up_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// Takes Guard Up with a bonus of [amount], 1 or 2: "+1 Defence / -1 Tests",
// each name under its number. Looks as CaptionedIconButton does, but with two
// icons. Grey when it cannot be pressed, or when [looksDisabled]: then it still
// works.
class GuardUpButton extends StatelessWidget {
  final int amount;
  final String tooltip;
  final bool looksDisabled;
  final VoidCallback? onPressed;

  const GuardUpButton({
    super.key,
    required this.amount,
    required this.tooltip,
    this.looksDisabled = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isGrey = onPressed == null || looksDisabled;

    Widget part(IconData icon, String name, Color color) {
      final shownColor = isGrey ? AppColors.disabled : color;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: shownColor),
          Text(name, style: TextStyle(color: shownColor, fontSize: 10)),
        ],
      );
    }

    return Tooltip(
      message: tooltip,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.action,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          minimumSize: const Size(0, 40),
          // Large system text gets smaller, so the name of the action keeps
          // its room.
          maximumSize: const Size(96, double.infinity),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              part(
                amount == 1 ? Icons.exposure_plus_1 : Icons.exposure_plus_2,
                l10n.defence,
                AppColors.action,
              ),
              const Text(
                '/',
                style: TextStyle(color: AppColors.faint, fontSize: 10),
              ),
              part(
                amount == 1 ? Icons.exposure_minus_1 : Icons.exposure_minus_2,
                l10n.testsShort,
                AppColors.error,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
