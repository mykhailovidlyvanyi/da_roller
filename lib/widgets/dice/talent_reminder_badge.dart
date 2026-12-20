//lib/widgets/dice/talent_reminder_badge.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/talents/talent_reminder_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/common/tap_tooltip.dart';
import 'package:da_roller/widgets/dice/outcome/dice_outcome.dart';

// The block of the dice panel that reminds of a talent after a test. A hover
// or a tap tells what the talent gives.
class TalentReminderBadge extends StatelessWidget {
  static const double width = 72;

  final TalentReminder reminder;

  const TalentReminderBadge({super.key, required this.reminder});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isLore = reminder.talentId == TalentReminderService.loreId;
    final name = getTalentName(
      'talent.${reminder.talentId}.name',
      languageCode,
    );
    final rank = getTalentLevelName(TalentLevel.novice, languageCode);

    return TapTooltip(
      message: [
        [
          '$name ($rank)',
          if (reminder.focusId case final focusId?)
            l10n.rerollOnlyForFocus(
              getCharacterFocusName(focusId, languageCode),
            ),
        ].join(', '),
        isLore ? l10n.talentReminderLore : l10n.talentReminderContacts,
      ].join('\n'),
      child: Container(
        key: const ValueKey('talent-reminder'),
        width: width,
        height: DiceOutcome.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.diceSum.withValues(alpha: 0.7)),
          color: AppColors.diceSum.withValues(alpha: 0.12),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLore ? Icons.lightbulb_outline : Icons.people_outline,
                  size: 16,
                  color: AppColors.diceSum,
                ),
                const SizedBox(width: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.diceSum,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
