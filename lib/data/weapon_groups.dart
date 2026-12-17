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

  /// Bows and crossbows, and the groups of thrown weapons.
  static const List<WeaponGroup> rangedGroups = [
    bows,
    axes,
    lightBlades,
    spears,
  ];
}
