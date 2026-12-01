//lib/data/weapon_groups.dart

enum WeaponGroup {
  brawling,
  bows,
  bludgeoningWeapons,
  polearms,
  staves,
  dueling,
  lightBlades,
  heavyBlades,
  spears,
  cavalryLances,
  axes;

  static const List<WeaponGroup> meleeGroups = [
    axes,
    bludgeoningWeapons,
    brawling,
    polearms,
    staves,
    dueling,
    lightBlades,
    heavyBlades,
    spears,
    cavalryLances,
  ];

  static const List<WeaponGroup> rangedGroups = [bows, lightBlades];
}

extension WeaponGroupExtension on WeaponGroup {
  String get displayName {
    return switch (this) {
      WeaponGroup.brawling => 'Brawling',
      WeaponGroup.bows => 'Bows',
      WeaponGroup.bludgeoningWeapons => 'Bludgeoning Weapons',
      WeaponGroup.polearms => 'Polearms',
      WeaponGroup.staves => 'Staves',
      WeaponGroup.dueling => 'Dueling',
      WeaponGroup.lightBlades => 'Light Blades',
      WeaponGroup.heavyBlades => 'Heavy Blades',
      WeaponGroup.spears => 'Spears',
      WeaponGroup.cavalryLances => 'Cavalry Lances',
      WeaponGroup.axes => 'Axes',
    };
  }
}
