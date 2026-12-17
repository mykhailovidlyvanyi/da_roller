//lib/widgets/character/common/fold_toggle.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// Arrow button that folds and unfolds the rows under it.
class FoldToggle extends StatelessWidget {
  final bool expanded;
  final VoidCallback onPressed;

  const FoldToggle({
    super.key,
    required this.expanded,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return IconButton(
      onPressed: onPressed,
      tooltip: expanded ? l10n.collapse : l10n.expand,
      icon: Icon(
        expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
        color: AppColors.muted,
        size: 20,
      ),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    );
  }
}
