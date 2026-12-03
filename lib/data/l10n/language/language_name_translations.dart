//lib/data/l10n/language/language_name_translations.dart

const Map<String, Map<String, String>> languageNameTranslations = {
  'en': {
    'ancient_tevene': 'Ancient Tevene',
    'ander': 'Ander',
    'antivan': 'Antivan',
    'arcanum': 'Arcanum',
    'dwarven': 'Dwarven',
    'elven': 'Elven',
    'orlesian': 'Orlesian',
    'qunlat': 'Qunlat',
    'rivaini': 'Rivaini',
    'trade_tongue': 'Trade Tongue',
    'tevinter': 'Tevinter',
  },
  'uk': {
    'ancient_tevene': 'Стародавня тевінтерська',
    'ander': 'Андерська',
    'antivan': 'Антиванська',
    'arcanum': 'Арканум',
    'dwarven': 'Гном’яча',
    'elven': 'Ельфійська',
    'orlesian': 'Орлезіанська',
    'qunlat': 'Кунлат',
    'rivaini': 'Рівайнська',
    'trade_tongue': 'Торгова',
    'tevinter': 'Тевінтерська',
  },
  'pt': {
    'ancient_tevene': 'Tevene Antiga',
    'ander': 'Ander',
    'antivan': 'Antivana',
    'arcanum': 'Arcanum',
    'dwarven': 'Anã',
    'elven': 'Élfica',
    'orlesian': 'Orlesiana',
    'qunlat': 'Qunlat',
    'rivaini': 'Rivaini',
    'trade_tongue': 'Língua Comercial',
    'tevinter': 'Tevinter',
  },
};

String getLanguageName(String languageId, String languageCode) {
  return languageNameTranslations[languageCode]?[languageId] ??
      languageNameTranslations['en']?[languageId] ??
      languageId;
}
