//lib/widgets/character/weapons/reload_cost_cell.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/weapons/reload_cost.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/common/tap_tooltip.dart';

/// What a weapon costs to reload. A cost lowered by a talent has an "i" that
/// names the talent and the usual cost.
class ReloadCostCell extends StatelessWidget {
  /// Null for a weapon that needs no reloading.
  final ReloadCost? reloadCost;
  final int flex;

  /// Null for a weapon the player cannot edit.
  final VoidCallback? onTap;

  const ReloadCostCell({
    super.key,
    required this.reloadCost,
    required this.flex,
    this.onTap,
  });

  static String _label(ActionCost cost, AppLocalizations l10n) =>
      switch (cost) {
        ActionCost.major => l10n.majorAction,
        ActionCost.minor => l10n.minorAction,
        ActionCost.free => l10n.freeAction,
      };

  // Narrower than this, the "i" does not fit beside the text.
  static const double _minWidthForInfoBeside = 70;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reloadCost = this.reloadCost;
    final talentId = reloadCost?.talentId;
    final talentLevel = reloadCost?.talentLevel;
    final languageCode = Localizations.localeOf(context).languageCode;

    final label = reloadCost == null
        ? l10n.notApplicable
        : _label(reloadCost.cost, l10n);

    Widget text({Widget? info}) => Text.rich(
      TextSpan(
        text: label,
        children: [
          if (info != null) ...[
            const TextSpan(text: ' '),
            WidgetSpan(alignment: PlaceholderAlignment.middle, child: info),
          ],
        ],
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.foreground,
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w500,
      ),
    );

    final Widget content;
    if (reloadCost == null || talentId == null || talentLevel == null) {
      content = text();
    } else {
      final info = TapTooltip(
        message:
            '${getTalentName('talent.$talentId.name', languageCode)} '
            '(${getTalentLevelName(talentLevel, languageCode)})\n'
            '${l10n.usualReloadCost(_label(reloadCost.baseCost, l10n))}',
        child: const Icon(
          Icons.info_outline,
          size: 18,
          color: AppColors.gainable,
        ),
      );

      content = LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth >= _minWidthForInfoBeside
            ? text(info: info)
            : Column(mainAxisSize: MainAxisSize.min, children: [info, text()]),
      );
    }

    return Expanded(
      flex: flex,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // No space at the sides, so that a long word still fits in a line.
        child: content,
      ),
    );
  }
}
