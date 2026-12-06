//lib/data/l10n/weapon_group/weapon_group_name_translations.dart

import 'package:da_roller/data/weapon_groups.dart';

const Map<String, Map<WeaponGroup, String>> weaponGroupNameTranslations = {
  'en': {
    WeaponGroup.brawling: 'Brawling',
    WeaponGroup.bows: 'Bows',
    WeaponGroup.bludgeoningWeapons: 'Bludgeoning Weapons',
    WeaponGroup.polearms: 'Polearms',
    WeaponGroup.staves: 'Staves',
    WeaponGroup.dueling: 'Dueling',
    WeaponGroup.lightBlades: 'Light Blades',
    WeaponGroup.heavyBlades: 'Heavy Blades',
    WeaponGroup.spears: 'Spears',
    WeaponGroup.cavalryLances: 'Cavalry Lances',
    WeaponGroup.axes: 'Axes',
  },
  'uk': {
    WeaponGroup.brawling: 'Бій навкулачки',
    WeaponGroup.bows: 'Луки',
    WeaponGroup.bludgeoningWeapons: 'Дробильна зброя',
    WeaponGroup.polearms: 'Древкова зброя',
    WeaponGroup.staves: 'Посохи',
    WeaponGroup.dueling: 'Дуельна зброя',
    WeaponGroup.lightBlades: 'Легкі клинки',
    WeaponGroup.heavyBlades: 'Важкі клинки',
    WeaponGroup.spears: 'Списи',
    WeaponGroup.cavalryLances: 'Кавалерійські списи',
    WeaponGroup.axes: 'Сокири',
  },
};

String getWeaponGroupName(WeaponGroup group, String languageCode) {
  return weaponGroupNameTranslations[languageCode]?[group] ??
      weaponGroupNameTranslations['en']![group] ??
      group.name;
}
