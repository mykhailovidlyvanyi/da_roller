//lib/data/l10n/character_race/character_race_translations.dart

const Map<String, Map<String, String>> characterRaceTranslations = {
  'en': {
    'race.dwarf.name': 'Dwarf',
    'race.human.name': 'Human',
    'race.qunari.name': 'Qunari',
    'race.elf.name': 'Elf',
  },
  'uk': {
    'race.dwarf.name': 'Гном',
    'race.human.name': 'Людина',
    'race.qunari.name': 'Кунарі',
    'race.elf.name': 'Ельф',
  },
  'pt': {
    'race.dwarf.name': 'Anão',
    'race.human.name': 'Humano',
    'race.qunari.name': 'Qunari',
    'race.elf.name': 'Elfo',
  },
};

String getCharacterRaceName(String nameId, String languageCode) {
  return characterRaceTranslations[languageCode]?[nameId] ??
      characterRaceTranslations['en']?[nameId] ??
      nameId;
}
