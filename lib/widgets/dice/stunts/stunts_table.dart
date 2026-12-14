//lib/widgets/dice/stunts/stunts_table.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/stunts/stunt.dart';

// Table of stunts with their costs. Stunts that cost more than the rolled
// stunt points are greyed out. Takes only the height its rows need, up to
// the height it is given, and scrolls beyond that.
class StuntsTable extends StatelessWidget {
  final String title;
  final List<Stunt> stunts;
  final int stuntPoints;
  final VoidCallback onClose;

  const StuntsTable({
    super.key,
    required this.title,
    required this.stunts,
    required this.stuntPoints,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    const borderRadius = BorderRadius.vertical(top: Radius.circular(12));

    // A raised surface with an outline in the stunt color and a deep
    // shadow, so the table stands out from the dark sheet behind it.
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: borderRadius,
        border: Border.all(color: AppColors.stunt.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: AppColors.scrim.withValues(alpha: 0.7),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Text(
                    l10n.stuntPoints(stuntPoints),
                    style: const TextStyle(
                      color: AppColors.stunt,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close, color: AppColors.secondary),
                    tooltip: l10n.closeStunts,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: stunts.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.divider),
                itemBuilder: (context, index) => _StuntRow(
                  stunt: stunts[index],
                  isAffordable: stunts[index].isAffordable(stuntPoints),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StuntRow extends StatelessWidget {
  final Stunt stunt;
  final bool isAffordable;

  const _StuntRow({required this.stunt, required this.isAffordable});

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    final costColor = isAffordable ? AppColors.stunt : AppColors.disabled;
    final nameColor = isAffordable ? AppColors.foreground : AppColors.faint;
    final descriptionColor = isAffordable
        ? AppColors.secondary
        : AppColors.disabled;

    return Padding(
      key: ValueKey('stunt_${stunt.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: costColor),
            ),
            child: Text(
              stunt.costLabel,
              style: TextStyle(
                color: costColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getStuntText(stunt.nameId, languageCode).toUpperCase(),
                  style: TextStyle(
                    color: nameColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  getStuntText(stunt.descriptionId, languageCode),
                  style: TextStyle(color: descriptionColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
