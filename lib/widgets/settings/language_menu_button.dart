//lib/widgets/settings/language_menu_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/app_languages.dart';

// Menu for choosing the app language: the device language or one of the
// supported languages.
class LanguageMenuButton extends StatelessWidget {
  // PopupMenuButton treats a null value as a cancelled menu, so the
  // device language option uses an empty code.
  static const String _deviceLanguage = '';

  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = UserPreferencesScope.of(context);
    final selected = preferences.languageCode ?? _deviceLanguage;

    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: context.l10n.languageTooltip,
      initialValue: selected,
      onSelected: (code) {
        preferences.setLanguage(code == _deviceLanguage ? null : code);
      },
      itemBuilder: (context) => [
        _buildItem(_deviceLanguage, context.l10n.languageSystem, selected),
        for (final language in appLanguages)
          _buildItem(language.code, language.nativeName, selected),
      ],
    );
  }

  PopupMenuItem<String> _buildItem(String code, String name, String selected) {
    return PopupMenuItem<String>(
      value: code,
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: code == selected ? const Icon(Icons.check, size: 20) : null,
          ),
          Text(name),
        ],
      ),
    );
  }
}
