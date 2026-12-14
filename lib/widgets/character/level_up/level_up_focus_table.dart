//lib/widgets/character/level_up/level_up_focus_table.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/services/character_level_service.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';

// The focuses a level may give as a table: a column for each attribute of
// the level, with the attribute name in the header and its focuses below.
// A tap on a focus chooses it, a tap on the chosen focus returns it.
//
// Too narrow a screen scrolls the table sideways.
class LevelUpFocusTable extends StatelessWidget {
  static const double _minColumnWidth = 140;

  // Uppercase, as CharacterAttribute.name. Every one gets a column, even
  // without focuses.
  final List<String> attributeNames;

  final List<LevelUpFocusOption> options;
  final String? selectedFocusId;

  // Null disables the table, for example while the dice roll.
  final ValueChanged<String?>? onChanged;

  // Tells why the table is disabled when onChanged is null.
  final String? disabledTooltip;

  const LevelUpFocusTable({
    super.key,
    required this.attributeNames,
    required this.options,
    required this.selectedFocusId,
    required this.onChanged,
    this.disabledTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final columns = [
      for (final name in attributeNames)
        options.where((option) => option.attributeName == name).toList(),
    ];
    final rowCount = columns.fold<int>(
      0,
      (count, column) => column.length > count ? column.length : count,
    );

    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      border: TableBorder.all(color: AppColors.hairline),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppColors.hairline),
          children: [
            for (final name in attributeNames)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  getAttributeName(name, languageCode),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        for (var row = 0; row < rowCount; row++)
          TableRow(
            children: [
              for (final column in columns)
                row < column.length
                    ? _FocusCell(
                        option: column[row],
                        isSelected: column[row].focusId == selectedFocusId,
                        languageCode: languageCode,
                        onChanged: onChanged,
                        disabledTooltip: disabledTooltip,
                      )
                    : const SizedBox.shrink(),
            ],
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = _minColumnWidth * attributeNames.length;

        if (constraints.maxWidth >= minWidth) return table;

        return ContainedScroll(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: minWidth, child: table),
          ),
        );
      },
    );
  }
}

class _FocusCell extends StatelessWidget {
  final LevelUpFocusOption option;
  final bool isSelected;
  final String languageCode;
  final ValueChanged<String?>? onChanged;
  final String? disabledTooltip;

  const _FocusCell({
    required this.option,
    required this.isSelected,
    required this.languageCode,
    required this.onChanged,
    required this.disabledTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final bonus = option.isImprovement
        ? '+${CharacterFocusAssignment.baseBonus} → '
              '+${CharacterFocusAssignment.improvedBonus}'
        : '+${CharacterFocusAssignment.baseBonus}';

    final tooltip = onChanged == null ? disabledTooltip : null;

    final cell = Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: isSelected
            ? AppColors.levelUpSelection.withValues(alpha: 0.2)
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isSelected ? AppColors.levelUpSelection : AppColors.disabled,
          ),
        ),
        child: InkWell(
          key: ValueKey('level-up-focus-${option.focusId}'),
          borderRadius: BorderRadius.circular(6),
          onTap: onChanged == null
              ? null
              : () => onChanged(isSelected ? null : option.focusId),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                if (isSelected) ...[
                  const Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.levelUpSelection,
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    getCharacterFocusName(option.focusId, languageCode),
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : null,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  bonus,
                  style: TextStyle(
                    fontSize: 12,
                    color: option.isImprovement
                        ? AppColors.levelUpSelection
                        : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return cell;

    return Tooltip(message: tooltip, child: cell);
  }
}
