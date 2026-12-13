//lib/widgets/character/languages_section/languages_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/data/l10n/language/language_name_translations.dart';

import 'package:da_roller/widgets/character/common/placeholder_section.dart';

class LanguagesSection extends StatelessWidget {
  final List<CharacterLanguage> languages;

  const LanguagesSection({super.key, required this.languages});

  @override
  Widget build(BuildContext context) {
    if (languages.isEmpty) {
      return PlaceholderSection(text: context.l10n.noLanguages);
    }

    final languageCode = Localizations.localeOf(context).languageCode;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: languages.map((language) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                getLanguageName(language.languageId, languageCode),
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 12),
              _LanguageCapability(
                label: context.l10n.canSpeak,
                enabled: language.canSpeak,
              ),
              const SizedBox(width: 8),
              _LanguageCapability(
                label: context.l10n.canRead,
                enabled: language.canRead,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _LanguageCapability extends StatelessWidget {
  final String label;
  final bool enabled;

  const _LanguageCapability({required this.label, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: enabled ? AppColors.selected : AppColors.disabled,
        fontSize: 11,
      ),
    );
  }
}
