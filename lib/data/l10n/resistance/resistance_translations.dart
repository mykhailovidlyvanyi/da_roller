//lib/data/l10n/resistance/resistance_translations.dart

const Map<String, Map<String, String>> resistanceNameTranslations = {
  'en': {'magic_attacks': 'Magic', 'magic_effects': 'Magic'},
  'uk': {'magic_attacks': 'Магія', 'magic_effects': 'Магія'},
};

const Map<String, Map<String, String>> resistanceDescriptionTranslations = {
  'en': {
    'magic_attacks':
        'Ability tests to resist spells and other magical attacks.',
    'magic_effects': 'Ability tests to resist spells and other magical effects, including powers of magic items.',
  },
  'uk': {
    'magic_attacks': 'Перевірки здібностей, щоб опиратися закляттям та іншим магічним атакам.',
    'magic_effects': 'Перевірки здібностей, щоб опиратися закляттям та іншим магічним ефектам, зокрема силам магічних предметів.',
  },
};

String getResistanceName(String resistanceId, String languageCode) {
  return resistanceNameTranslations[languageCode]?[resistanceId] ??
      resistanceNameTranslations['en']?[resistanceId] ??
      resistanceId;
}

String getResistanceDescription(String resistanceId, String languageCode) {
  return resistanceDescriptionTranslations[languageCode]?[resistanceId] ??
      resistanceDescriptionTranslations['en']?[resistanceId] ??
      '';
}
