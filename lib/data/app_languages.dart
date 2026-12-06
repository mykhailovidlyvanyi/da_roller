//lib/data/app_languages.dart

import 'package:material_ui/material_ui.dart';

// A language the app can be shown in, with its name in that language.
class AppLanguage {
  final String code;
  final String nativeName;

  const AppLanguage({required this.code, required this.nativeName});

  Locale get locale => Locale(code);
}

// The first language is used when the device language is not supported.
const List<AppLanguage> appLanguages = [
  AppLanguage(code: 'en', nativeName: 'English'),
  AppLanguage(code: 'uk', nativeName: 'Українська'),
];

List<Locale> get appSupportedLocales {
  return appLanguages.map((language) => language.locale).toList();
}

bool isAppLanguageSupported(String code) {
  return appLanguages.any((language) => language.code == code);
}
