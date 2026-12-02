//lib/data/l10n/character_class/character_class_name_translations.dart

const Map<String, Map<String, String>> characterClassNameTranslations = {
  'en': {'warrior': 'Warrior', 'rogue': 'Rogue', 'mage': 'Mage'},
};

String getCharacterClassName(String classId, String languageCode) {
  return characterClassNameTranslations[languageCode]?[classId] ??
      characterClassNameTranslations['en']?[classId] ??
      classId;
}
