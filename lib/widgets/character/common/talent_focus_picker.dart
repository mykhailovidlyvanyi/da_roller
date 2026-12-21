//lib/widgets/character/common/talent_focus_picker.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/services/talents/talent_focus_service.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';

// The choice of the focuses a talent rerolls failed tests with, shown at level
// up and in the dialog of the character sheet.
//
// A focus chosen for the talent before shows checked and disabled.
class TalentFocusPicker extends StatelessWidget {
  final Character character;
  final String talentId;
  final List<String> selectedFocusIds;

  // Gets the focuses chosen after a tap. Null disables every chip, for
  // example while the dice roll.
  final ValueChanged<List<String>>? onChanged;

  // Tells why the chips are disabled when onChanged is null.
  final String? disabledTooltip;

  const TalentFocusPicker({
    super.key,
    required this.character,
    required this.talentId,
    required this.selectedFocusIds,
    required this.onChanged,
    this.disabledTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = TalentFocusService.missingCount(character, talentId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.talentFocusesTitle(count),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        CreationChoiceStatus(
          isSelected: selectedFocusIds.length >= count,
          pendingMessage: l10n.chooseTalentFocusesToContinue(
            count,
            selectedFocusIds.length,
          ),
          selectedMessage: l10n.talentFocusesSelected(count),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id in TalentFocusService.options(character, talentId))
              _buildChip(context, id, count),
          ],
        ),
      ],
    );
  }

  Widget _buildChip(BuildContext context, String focusId, int count) {
    final onChanged = this.onChanged;
    final isTaken = TalentFocusService.chosen(
      character,
      talentId,
    ).contains(focusId);

    final chip = FilterChip(
      key: ValueKey('talent-focus-$focusId'),
      label: Text(
        getCharacterFocusName(
          focusId,
          Localizations.localeOf(context).languageCode,
        ),
      ),
      selected: isTaken || selectedFocusIds.contains(focusId),
      onSelected: isTaken || onChanged == null
          ? null
          : (_) => onChanged(
              TalentLanguageService.toggle(selectedFocusIds, focusId, count),
            ),
    );

    final tooltip = isTaken
        ? context.l10n.talentFocusTaken
        : onChanged == null
        ? disabledTooltip
        : null;

    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }
}
