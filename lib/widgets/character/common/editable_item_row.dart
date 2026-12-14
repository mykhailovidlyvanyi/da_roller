//lib/widgets/character/common/editable_item_row.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';

class EditableItemRow extends StatelessWidget {
  final List<Widget> cells;
  final String details;
  final String emptyDetailsText;

  /// Null for details the player cannot edit.
  final VoidCallback? onDetailsTap;
  final double detailsHeight;

  const EditableItemRow({
    super.key,
    required this.cells,
    required this.details,
    required this.emptyDetailsText,
    this.onDetailsTap,
    this.detailsHeight = 20,
  });

  @override
  Widget build(BuildContext context) {
    final hasDetails = details.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(children: cells),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetailsTap,
            child: Container(
              width: double.infinity,
              height: detailsHeight,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: ContainedScroll(
                child: SingleChildScrollView(
                  child: Text(
                    hasDetails ? details : emptyDetailsText,
                    style: TextStyle(
                      color: hasDetails ? AppColors.muted : AppColors.faint,
                      fontSize: 11,
                    ),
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
