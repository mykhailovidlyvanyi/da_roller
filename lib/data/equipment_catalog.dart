//lib/data/equipment_catalog.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';

/// All equipment prices are stored in copper coins (CC).
///
/// Conversion:
/// 1 SC = 100 CC
/// 1 GC = 10,000 CC

class EquipmentCatalog {
  EquipmentCatalog._();

  // ---------------------------------------------------------------------------
  // Starting equipment shared by all characters
  // ---------------------------------------------------------------------------

  static final List<MiscellaneousItem> commonStartingItems = [
    MiscellaneousItem(name: "Backpack", cost: 0, details: 'Starting equipment'),
    MiscellaneousItem(
      name: "Traveller's Clothes",
      cost: 0,
      details: 'Starting equipment',
    ),
    MiscellaneousItem(
      name: 'Waterskin',
      cost: 0,
      details: 'Starting equipment',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Armour
  // ---------------------------------------------------------------------------

  static final List<Armor> armors = [
    Armor(
      name: 'Light Leather Armour',
      armorRating: 3,
      armorPenalty: 0,
      cost: 1500,
    ),
    Armor(
      name: 'Heavy Leather Armour',
      armorRating: 4,
      armorPenalty: -1,
      cost: 3000,
    ),
    Armor(
      name: 'Light Mail Armour',
      armorRating: 5,
      armorPenalty: -2,
      cost: 5000,
    ),
    Armor(
      name: 'Heavy Mail Armour',
      armorRating: 7,
      armorPenalty: -3,
      cost: 7500,
    ),
    Armor(
      name: 'Light Plate Armour',
      armorRating: 8,
      armorPenalty: -4,
      cost: 10000,
    ),
    Armor(
      name: 'Heavy Plate Armour',
      armorRating: 10,
      armorPenalty: -5,
      cost: 15000,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Shields
  // ---------------------------------------------------------------------------

  static final List<Shield> shields = [
    Shield(name: 'Light Shield', defenseBonus: 1, cost: 1500),
    Shield(name: 'Medium Shield', defenseBonus: 2, cost: 3000),
    Shield(name: 'Heavy Shield', defenseBonus: 3, cost: 6000),
  ];

  // ---------------------------------------------------------------------------
  // Melee weapons
  // ---------------------------------------------------------------------------

  static final List<MeleeWeapon> meleeWeapons = [
    // Bludgeoning Weapons - Strength
    MeleeWeapon(
      name: 'Mace',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 0,
      weaponGroup: WeaponGroup.bludgeoningWeapons,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 1200,
    ),
    MeleeWeapon(
      name: 'Hammer',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      weaponGroup: WeaponGroup.bludgeoningWeapons,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 1400,
    ),
    MeleeWeapon(
      name: 'Maul',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 3,
      weaponGroup: WeaponGroup.bludgeoningWeapons,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 1900,
    ),

    // Polearms - Strength
    MeleeWeapon(
      name: 'Halberd',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 3,
      weaponGroup: WeaponGroup.polearms,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 2500,
    ),
    MeleeWeapon(
      name: 'Military Fork',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 0,
      weaponGroup: WeaponGroup.polearms,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 2,
      cost: 1800,
    ),
    MeleeWeapon(
      name: 'Glaive',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 1,
      weaponGroup: WeaponGroup.polearms,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 2300,
    ),

    // Brawling - Dexterity
    MeleeWeapon(
      name: 'Improvised Weapon',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: -1,
      weaponGroup: WeaponGroup.brawling,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 0,
    ),
    MeleeWeapon(
      name: 'Gauntlet',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.brawling,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 400,
    ),
    MeleeWeapon(
      name: 'Fist',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 0,
      weaponGroup: WeaponGroup.brawling,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 0,
    ),

    // Staves - Dexterity
    MeleeWeapon(
      name: 'Staff',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.staves,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 300,
    ),
    MeleeWeapon(
      name: 'Morningstar',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      weaponGroup: WeaponGroup.staves,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: 1,
      cost: 1100,
    ),
    MeleeWeapon(
      name: 'Club',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 0,
      weaponGroup: WeaponGroup.staves,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 100,
    ),

    // Dueling - Dexterity
    MeleeWeapon(
      name: 'Spiked Buckler',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 0,
      weaponGroup: WeaponGroup.dueling,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: -1,
      cost: 1500,
    ),
    MeleeWeapon(
      name: 'Rapier',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      weaponGroup: WeaponGroup.dueling,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: 0,
      cost: 1800,
    ),
    MeleeWeapon(
      name: 'Main Gauche',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.dueling,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 1100,
    ),

    // Light Blades - Dexterity
    MeleeWeapon(
      name: 'Dagger',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.lightBlades,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 900,
    ),
    MeleeWeapon(
      name: 'Shortsword',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 2,
      weaponGroup: WeaponGroup.lightBlades,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: -1,
      cost: 1400,
    ),

    // Heavy Blades - Strength
    MeleeWeapon(
      name: 'Bastard Sword',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 1,
      weaponGroup: WeaponGroup.heavyBlades,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 2,
      cost: 2000,
    ),
    MeleeWeapon(
      name: 'Greatsword',
      attackBonus: 0,
      damageDice: 3,
      damageModifier: 0,
      weaponGroup: WeaponGroup.heavyBlades,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 2300,
    ),
    MeleeWeapon(
      name: 'Longsword',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 0,
      weaponGroup: WeaponGroup.heavyBlades,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 1800,
    ),

    // Spears - Strength
    MeleeWeapon(
      name: 'Spear',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      weaponGroup: WeaponGroup.spears,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 0,
      cost: 1200,
    ),
    MeleeWeapon(
      name: 'Pike',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 0,
      weaponGroup: WeaponGroup.spears,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 2000,
    ),

    // Cavalry Lances - Strength
    MeleeWeapon(
      name: 'Jousting Lance',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.cavalryLances,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 0,
      cost: 600,
    ),
    MeleeWeapon(
      name: 'Mounted Lance',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      weaponGroup: WeaponGroup.cavalryLances,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 1200,
    ),
    MeleeWeapon(
      name: 'Heavy Mounted Lance',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 1,
      weaponGroup: WeaponGroup.cavalryLances,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 2000,
    ),

    // Axes - Strength
    MeleeWeapon(
      name: 'Battleaxe',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 0,
      weaponGroup: WeaponGroup.axes,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 1400,
    ),
    MeleeWeapon(
      name: 'Greataxe',
      attackBonus: 0,
      damageDice: 3,
      damageModifier: 0,
      weaponGroup: WeaponGroup.axes,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 2000,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Ranged weapons
  // ---------------------------------------------------------------------------

  static final List<RangedWeapon> rangedWeapons = [
    RangedWeapon(
      name: 'Shortbow',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      shortRange: 16,
      longRange: 32,
      reload: ReloadAction.minorAction,
      weaponGroup: WeaponGroup.bows,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: -1,
      cost: 900,
    ),
    RangedWeapon(
      name: 'Longbow',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      shortRange: 26,
      longRange: 52,
      reload: ReloadAction.minorAction,
      weaponGroup: WeaponGroup.bows,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: 1,
      cost: 1500,
    ),
    RangedWeapon(
      name: 'Crossbow',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 1,
      shortRange: 30,
      longRange: 60,
      reload: ReloadAction.majorAction,
      weaponGroup: WeaponGroup.bows,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: 1,
      cost: 2000,
    ),
    RangedWeapon(
      name: 'Javelin',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 2,
      shortRange: 8,
      longRange: 16,
      reload: ReloadAction.minorAction,
      weaponGroup: WeaponGroup.spears,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 0,
      cost: 1200,
    ),
    RangedWeapon(
      name: 'Throwing Knife',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 0,
      shortRange: 6,
      longRange: 12,
      reload: ReloadAction.minorAction,
      weaponGroup: WeaponGroup.lightBlades,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 1000,
    ),
    RangedWeapon(
      name: 'Throwing Axe',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 2,
      shortRange: 4,
      longRange: 8,
      reload: ReloadAction.minorAction,
      weaponGroup: WeaponGroup.axes,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 1,
      cost: 1000,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Ammunition
  // ---------------------------------------------------------------------------

  static final Ammunition arrows = Ammunition(
    name: 'Arrows',
    details: '20 arrows',
    compatibleWeaponGroups: [WeaponGroup.bows],
  );

  static final Ammunition bolts = Ammunition(
    name: 'Bolts',
    details: '20 bolts',
    compatibleWeaponGroups: [WeaponGroup.bows],
  );

  static final Map<String, int> ammunitionCosts = {'Arrows': 200, 'Bolts': 300};
}
