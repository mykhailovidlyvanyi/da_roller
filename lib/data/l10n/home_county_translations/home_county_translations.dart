//lib/data/l10n/home_county_translations/home_county_translations.dart

import 'package:da_roller/models/character/home_county.dart';

const Map<String, Map<String, String>> homeCountyTranslations = {
  'en': {
    'home_county.orzammar.name': 'Orzammar',
    'home_county.antiva.name': 'Antiva',
    'home_county.the_tevinter_imperium.name': 'The Tevinter Imperium',
    'home_county.the_anderfels.name': 'The Anderfels',
    'home_county.rivain.name': 'Rivain',
    'home_county.dales.name': 'The Dales',
    'home_county.the_orlesian_empire.name': 'The Orlesian Empire',
    'home_county.par_vollen.name': 'Par Vollen',
    'home_county.seheron.name': 'Seheron',
    'home_county.ferelden.name': 'Ferelden',
    'home_county.nevarra.name': 'Nevarra',
    'home_county.the_free_marches_kirkwall.name': 'The Free Marches (Kirkwall)',
    'home_county.the_free_marches_starkhaven.name':
        'The Free Marches (Starkhaven)',
    'home_county.the_free_marches_tantervale.name':
        'The Free Marches (Tantervale)',
    'home_county.the_free_marches_wycome.name': 'The Free Marches (Wycome)',
    'home_county.the_free_marches_ostwick.name': 'The Free Marches (Ostwick)',
    'home_county.the_free_marches_ansburg.name': 'The Free Marches (Ansburg)',
    'home_county.the_free_marches_markham.name': 'The Free Marches (Markham)',
    'home_county.the_free_marches_hasmal.name': 'The Free Marches (Hasmal)',
    'home_county.the_free_marches_hercinia.name': 'The Free Marches (Hercinia)',
    'home_county.the_free_marches_kaiten.name': 'The Free Marches (Kaiten)',
  },
  'uk': {
    'home_county.orzammar.name': 'Орзаммар',
    'home_county.antiva.name': 'Антива',
    'home_county.the_tevinter_imperium.name': 'Тевінтерська імперія',
    'home_county.the_anderfels.name': 'Андерфельс',
    'home_county.rivain.name': 'Рівейн',
    'home_county.dales.name': 'Долі',
    'home_county.the_orlesian_empire.name': 'Орлейська імперія',
    'home_county.par_vollen.name': 'Пар Воллен',
    'home_county.seheron.name': 'Сегерон',
    'home_county.ferelden.name': 'Ферелден',
    'home_county.nevarra.name': 'Неварра',
    'home_county.the_free_marches_kirkwall.name': 'Вільні Марки (Кіркволл)',
    'home_county.the_free_marches_starkhaven.name':
        'Вільні Марки (Старкгейвен)',
    'home_county.the_free_marches_tantervale.name': 'Вільні Марки (Тантервейл)',
    'home_county.the_free_marches_wycome.name': 'Вільні Марки (Вайком)',
    'home_county.the_free_marches_ostwick.name': 'Вільні Марки (Оствік)',
    'home_county.the_free_marches_ansburg.name': 'Вільні Марки (Ансбург)',
    'home_county.the_free_marches_markham.name': 'Вільні Марки (Маркгем)',
    'home_county.the_free_marches_hasmal.name': 'Вільні Марки (Гасмал)',
    'home_county.the_free_marches_hercinia.name': 'Вільні Марки (Герцинія)',
    'home_county.the_free_marches_kaiten.name': 'Вільні Марки (Кайтен)',
  },
};

String getHomeCountyName(HomeCounty homeCounty, String languageCode) {
  return homeCountyTranslations[languageCode]?[homeCounty.translationKey] ??
      homeCountyTranslations['en']?[homeCounty.translationKey] ??
      homeCounty.id;
}
