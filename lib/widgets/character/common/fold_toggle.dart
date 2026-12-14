//lib/widgets/character/common/fold_toggle.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';

// Arrow button in a table header that folds and unfolds the table rows.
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

// Keeps whether a table is unfolded, for tables whose widget has no state
// of its own. Starts unfolded.
class Foldable extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    bool expanded,
    VoidCallback toggle,
  )
  builder;

  const Foldable({super.key, required this.builder});

  @override
  State<Foldable> createState() => _FoldableState();
}

class _FoldableState extends State<Foldable> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      _expanded,
      () => setState(() => _expanded = !_expanded),
    );
  }
}

// The only row of a folded table: the title on the left, the arrow that
// unfolds the table on the right.
class FoldedTableHeader extends StatelessWidget {
  final String title;
  final VoidCallback onUnfold;

  const FoldedTableHeader({
    super.key,
    required this.title,
    required this.onUnfold,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FoldToggle(expanded: false, onPressed: onUnfold),
        ],
      ),
    );
  }
}
