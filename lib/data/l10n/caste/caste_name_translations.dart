//lib/data/l10n/caste/caste_name_translations.dart

const Map<String, Map<String, String>> casteNameTranslations = {
  'en': {
    'artisan': 'Artisan',
    'craftsman': 'Craftsman',
    'warrior': 'Warrior',
    'merchant': 'Merchant',
    'miner': 'Miner',
    'servant': 'Servant',
  },
  'uk': {
    'artisan': 'Митці',
    'craftsman': 'Ремісники',
    'warrior': 'Воїни',
    'merchant': 'Торговці',
    'miner': 'Шахтарі',
    'servant': 'Слуги',
  },
  'pt': {
    'artisan': 'Artesão',
    'craftsman': 'Artífice',
    'warrior': 'Guerreiro',
    'merchant': 'Mercador',
    'miner': 'Minerador',
    'servant': 'Servo',
  },
};

String getCasteName(String casteId, String languageCode) {
  return casteNameTranslations[languageCode]?[casteId] ??
      casteNameTranslations['en']?[casteId] ??
      casteId;
}
