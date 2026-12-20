//lib/widgets/character/common/talent_language_picker.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/language/language_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';

// The choice of the languages a talent gives, shown under the talent on the
// Class step and at level up.
//
// A language the character knows already shows checked and disabled, as a
// known weapon group.
class TalentLanguagePicker extends StatelessWidget {
  // How many languages to choose.
  final int count;

  final Set<String> knownLanguages;
  final List<String> selectedLanguages;

  // Gets the languages chosen after a tap. Null disables every chip, for
  // example while the dice roll.
  final ValueChanged<List<String>>? onChanged;

  // Tells why the chips are disabled when onChanged is null.
  final String? disabledTooltip;

  const TalentLanguagePicker({
    super.key,
    required this.count,
    required this.knownLanguages,
    required this.selectedLanguages,
    required this.onChanged,
    this.disabledTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.talentLanguagesTitle(count),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        CreationChoiceStatus(
          isSelected: selectedLanguages.length >= count,
          pendingMessage: l10n.chooseLanguagesToContinue(
            count,
            selectedLanguages.length,
          ),
          selectedMessage: l10n.languagesSelected(count),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TalentLanguageService.languageIds
              .map((id) => _buildChip(context, id))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildChip(BuildContext context, String languageId) {
    final onChanged = this.onChanged;
    final isKnown = knownLanguages.contains(languageId);

    final chip = FilterChip(
      key: ValueKey('talent-language-$languageId'),
      label: Text(
        getLanguageName(
          languageId,
          Localizations.localeOf(context).languageCode,
        ),
      ),
      selected: isKnown || selectedLanguages.contains(languageId),
      onSelected: isKnown || onChanged == null
          ? null
          : (_) => onChanged(
              TalentLanguageService.toggle(
                selectedLanguages,
                languageId,
                count,
              ),
            ),
    );

    final tooltip = isKnown
        ? context.l10n.languageKnown
        : onChanged == null
        ? disabledTooltip
        : null;

    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }
}
