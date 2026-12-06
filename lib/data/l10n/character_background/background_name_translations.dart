//lib/data/l10n/character_background/background_name_translations.dart

// Background names by language.
// '<backgroundId>' is the name shown when no gender is chosen.
// '<backgroundId>.<genderId>' is an optional name for one gender.
const Map<String, Map<String, String>> backgroundNameTranslations = {
  'en': {
    'surface_dwarf': 'Surface Dwarf',
    'high_born_dwarf': 'High-Born Dwarf',
    'low_born_dwarf': 'Low-Born Dwarf',
    'duster': 'Duster',
    'antivan_wanderer': 'Antivan Wanderer',
    'apostate': 'Apostate',
    'fereldan_artisan': 'Fereldan Artisan',
    'avvar': 'Avvar',
    'nevarran_adventurer': 'Nevarran Adventurer',
    'beresaad_qunari': 'Beresaad Qunari',
    'free_marcher_burgher': 'Free Marcher Burgher',
    'seheron_convert': 'Seheron Convert',
    'escaped_tevinter_slave': 'Escaped Tevinter Slave',
    'city_elf': 'City Elf',
    'dalish_elf': 'Dalish Elf',
    'orlesian_scholar': 'Orlesian Scholar',
    'orlesian_exile': 'Orlesian Exile',
    'fereldan_freeman': 'Fereldan Freeman (Freewoman)',
    'fereldan_freeman.male': 'Fereldan Freeman',
    'fereldan_freeman.female': 'Fereldan Freewoman',
    'fereldan_freeman.non_binary': 'Fereldan Freeborn',
    'circle_mage': 'Circle Mage',
    'rivaini_merchant': 'Rivaini Merchant',
    'fereldan_noble': 'Fereldan Noble',
    'orlesian_noble': 'Orlesian Noble',
    'orlesian_commoner': 'Orlesian Commoner',
    'awakening_sea_reaver': 'Awakening Sea Reaver',
    'chasind_wildling': 'Chasind Wildling',
    'ander_survivor': 'Ander Survivor',
    'tal_vashoth': 'Tal-Vashoth',
    'tevinter_altus': 'Tevinter Altus',
    'tevinter_laetan': 'Tevinter Laetan',
    'tevinter_soporati': 'Tevinter Soporati',
  },
  'uk': {
    'surface_dwarf': 'Наземний гном',
    'high_born_dwarf': 'Гном вищої касти',
    'low_born_dwarf': 'Гном нижчої касти',
    'duster': 'Безкастовий гном',
    'antivan_wanderer': 'Антиванський мандрівник',
    'apostate': 'Відступник',
    'fereldan_artisan': 'Ферелденський ремісник',
    'avvar': 'Аввар',
    'nevarran_adventurer': 'Неваррський шукач пригод',
    'beresaad_qunari': 'Кунарі з Бересааду',
    'free_marcher_burgher': 'Бюргер Вільної Марки',
    'seheron_convert': 'Навернений із Сегерону',
    'escaped_tevinter_slave': 'Утікач із тевінтерського рабства',
    'city_elf': 'Міський ельф',
    'dalish_elf': 'Долійський ельф',
    'orlesian_scholar': 'Орлейський учений',
    'orlesian_exile': 'Орлейський вигнанець',
    'fereldan_freeman': 'Вільний ферелденець (вільна ферелденка)',
    'fereldan_freeman.male': 'Вільний ферелденець',
    'fereldan_freeman.female': 'Вільна ферелденка',
    'fereldan_freeman.non_binary': 'Вільна людина Ферелдену',
    'circle_mage': 'Маг Кола',
    'rivaini_merchant': 'Рівейнський торговець',
    'fereldan_noble': 'Ферелденський шляхтич',
    'orlesian_noble': 'Орлейський шляхтич',
    'orlesian_commoner': 'Орлейський простолюдин',
    'awakening_sea_reaver': 'Розбійник Пробудженого моря',
    'chasind_wildling': 'Дикун-часинд',
    'ander_survivor': 'Уцілілий з Андерфелсу',
    'tal_vashoth': 'Тал-Вашот',
    'tevinter_altus': 'Тевінтерський альтус',
    'tevinter_laetan': 'Тевінтерський летан',
    'tevinter_soporati': 'Тевінтерський сопораті',
  },
};

// Returns the background name for the language and gender, falling back to
// the name without gender, then to English, then to the id.
String getBackgroundName(
  String backgroundId,
  String languageCode, {
  String gender = '',
}) {
  final keys = [if (gender.isNotEmpty) '$backgroundId.$gender', backgroundId];

  for (final language in [languageCode, 'en']) {
    final names = backgroundNameTranslations[language];
    if (names == null) continue;

    for (final key in keys) {
      final name = names[key];
      if (name != null) return name;
    }
  }

  return backgroundId;
}
