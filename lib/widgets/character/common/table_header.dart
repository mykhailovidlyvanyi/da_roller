//lib/widgets/character/common/table_header.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/widgets/character/common/header_cell.dart';

class TableHeader extends StatelessWidget {
  final String title;
  final bool showUnequip;
  final VoidCallback? onUnequip;

  // Shown at the right end of the header, such as a fold arrow.
  final Widget? trailing;
  const TableHeader({
    super.key,
    required this.title,
    this.showUnequip = false,
    this.onUnequip,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Center(
              child: showUnequip
                  ? TextButton(
                      onPressed: onUnequip,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.muted,
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                      child: Text(l10n.unequip),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          Expanded(
            flex: 3,
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          HeaderCell(text: l10n.attack.toUpperCase(), flex: 2),
          HeaderCell(text: l10n.damage.toUpperCase(), flex: 2),
          Expanded(
            flex: 3,
            child: Align(alignment: Alignment.centerRight, child: trailing),
          ),
        ],
      ),
    );
  }
}
