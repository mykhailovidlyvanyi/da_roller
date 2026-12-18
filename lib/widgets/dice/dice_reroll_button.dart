//lib/widgets/dice/dice_reroll_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/services/reroll_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/dice/dismissible_dice_button.dart';

// Rolls the shown roll again, as a talent allows. The tooltip tells which one
// and when.
class DiceRerollButton extends StatelessWidget {
  final RerollOffer offer;
  final VoidCallback? onPressed;
  final VoidCallback? onDismiss;

  const DiceRerollButton({
    super.key,
    required this.offer,
    required this.onPressed,
    required this.onDismiss,
  });

  String _sourceText(RerollSource source, BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final talent = getTalentName(
      'talent.${source.talentId}.name',
      languageCode,
    );
    final rank = getTalentLevelName(source.level, languageCode);

    return [
      '$talent ($rank)',
      if (source.focusId case final focusId?)
        l10n.rerollOnlyForFocus(getCharacterFocusName(focusId, languageCode)),
      if (source.talentId == RerollService.oratoryId) l10n.rerollOnlyForGroup,
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DismissibleDiceButton(
      label: l10n.reroll,
      color: AppColors.diceSum,
      tooltip: [
        offer.onlyIfFailed ? l10n.rerollFailedTooltip : l10n.rerollTooltip,
        for (final source in offer.sources) _sourceText(source, context),
      ].join('\n'),
      onPressed: onPressed,
      dismissTooltip: l10n.dismissReroll,
      onDismiss: onDismiss,
      child: const Icon(Icons.refresh, size: 16, color: AppColors.diceSum),
    );
  }
}
