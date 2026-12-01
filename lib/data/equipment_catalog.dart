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
  // Other equipment
  // ---------------------------------------------------------------------------

  static List<MiscellaneousItem> _createItems(Map<String, int> items) {
    return items.entries
        .map((entry) => MiscellaneousItem(name: entry.key, cost: entry.value))
        .toList();
  }

  /// All prices are stored in copper coins (CC).
  ///
  /// PC = 1 CC
  /// PP = 100 CC
  /// PO = 10,000 CC

  static final Map<String, List<MiscellaneousItem>> otherEquipment = {
    'Travel & Adventure': _createItems({
      'Whistle': 2200,
      'String (common, 50 m)': 100,
      'Fishing Line (50 m)': 200,
      'Cork Float': 3000,
      'Stink Bomb': 600,
      'Smoke Bomb': 1500,
      'Compass': 50000,
      'Brass Cane': 10,
      'Playing Cards': 3500,
      'Blanket': 600,
      'Rope (common, 20 m)': 200,
      'Rope (silk, 20 m)': 10000,
      'Chain (5 m)': 10000,
      'Dice': 2000,
      'Fishing Equipment': 1000,
      'Hand Mirror (metal)': 300,
      'Spike': 5,
      'Frying Pan (iron)': 500,
      'Grappling Hook (common)': 2500,
      'Grappling Hook (harpoon)': 40000,
      'Lockpicks': 1200,
      'Chalk': 2,
      'Manacles': 30000,
      'Pole': 3,
      'Incense': 200,
      'Hunter Trap': 800,
      'Lantern': 500,
      'Canvas (common)': 2000,
      'Canvas (waterproof)': 3500,
      'Spyglass': 150000,
      'Pot (iron)': 1000,
      'Flint and Steel': 10,
      'Whetstone': 10,
      'Plate (brass)': 7,
      'Sleeping Bag': 1000,
      'Cutlery': 200,
      'Tent (small)': 1000,
      'Tent (large)': 3500,
      'Torch': 10,
      'Fire Starter Tube': 800,
      'Candle (2)': 5,
      'Candle Clock': 1000,
    }),

    'Transport & Storage': _createItems({
      'Bucket (wooden)': 11,
      'Barrel': 900,
      'Small Barrel': 300,
      'Chest (small)': 10000,
      'Chest (large)': 50000,
      'Bag': 8,
      'Belt Pouch': 100,
      'Padlock (cylindrical)': 20000,
      'Padlock (keyed)': 60000,
      'Crate': 20,
      'Basket (wicker)': 7,
      'Hinge': 100,
      'Bolt': 400,
      'Metal Flask': 50,
      'Bottle (clay)': 3,
      'Bottle (glass)': 8,
      'Backpack': 900,
      'Backpack (traveller)': 1500,
      'Waterskin': 40,
      'Sack': 5,
      'Sawdust (30 cm³)': 1,
    }),

    'Tools': _createItems({
      'Rake': 300,
      'Portable Anvil': 4000,
      'Drill': 500,
      'Small Glue Pot': 7,
      'Hoe': 200,
      'Rope Ladder (4 m)': 300,
      'Wooden Ladder (4 m)': 300,
      'Skinning Knife': 400,
      'Sickle': 35,
      'Scythe': 500,
      'Bellows': 12,
      'Pitchfork': 500,
      'Chisel': 100,
      'Hatchet': 500,
      'Woodcutter Axe': 800,
      'Mallet': 6,
      'Hammer (iron)': 500,
      'Hammer (blacksmith)': 800,
      'Hammer (construction)': 2000,
      'Shovel': 300,
      'Garden Trowel': 400,
      'Crowbar': 300,
      'Tongs (hand)': 100,
      'Tongs (forge)': 400,
      'Nails (25)': 20,
      'Saw': 400,
      'Awl': 300,
    }),

    'Clothing': _createItems({
      'Boots': 500,
      'Trousers': 100,
      'Knee-Length Trousers': 8,
      'Shirt': 200,
      'Hood': 5,
      'Hat': 100,
      'Slippers': 8,
      'Belt': 7,
      'Vest': 6,
      'Sash': 5,
      'Doublet': 9,
      'Jacket': 200,
      'Gloves': 400,
      'Cloak': 300,
      'Cloth Mask': 8,
      'Moulded Mask': 300,
      'Socks': 16,
      'Wizard Robe': 600,
      'Robe (clothing)': 11,
      'Underwear': 3,
      'Skirt': 7,
      'Sandals': 6,
      'Shoes': 100,
      'Tabard': 7,
      'Loincloth': 1,
      'Dress': 12,
      'Formal Dress': 4000,
    }),

    'Trade Goods & Raw Materials': _createItems({
      'Cotton (10 m thread)': 2000,
      'Beeswax (500 g)': 1000,
      'Food (500 g, dried)': 300,
      'Food (500 g, fresh)': 400,
      'Dye (500 ml)': 2500,
      'Leather (500 g)': 800,
      'Flour (500 g)': 200,
      'Wool (500 g)': 35,
      'Linen (10 m thread)': 1500,
      'Honey (30 ml)': 200,
      'Beads (10)': 15,
      'Small Hide': 1500,
      'Large Hide': 4000,
      'Feathers (500 g)': 4500,
      'Salt (500 g)': 2500,
      'Silk (1 m²)': 3500,
      'Spices (30 g)': 50000,
    }),

    'Professional Equipment': _createItems({
      'Book Lock': 20000,
      'Sealing Wax': 5,
      'Hunting Horn': 800,
      'Musical Instrument (horn)': 1500,
      'Musical Instrument (string)': 2000,
      'Musical Instrument (drum)': 800,
      'Musical Instrument (wind)': 1000,
      'Healer Kit': 2500,
      'Illumination Kit': 50000,
      'Painter Kit': 10000,
      'Pencil': 1,
      'Blank Book (30 pages)': 10000,
      'Paper': 3,
      'Map Paper': 100,
      'Quill': 3,
      'Parchment': 100,
      'Seal (standard)': 500,
      'Seal (custom)': 60000,
      'Canvas': 500,
      'Ink (bottle)': 20,
      'Oil Paint (pot)': 300,
    }),

    'Household Objects': _createItems({
      'Bed Frame': 3000,
      'Bench': 25,
      'Chair (wooden)': 1000,
      'Chair (upholstered)': 2500,
      'Cauldron': 3500,
      'Goblet': 30000,
      'Mug (clay)': 8,
      'Mug (metal)': 15,
      'Cotton Blanket': 400,
      'Bedspread': 1000,
      'Mattress (straw)': 2000,
      'Mattress (feather)': 4500,
      'Cup (clay)': 5,
      'Cup (brass)': 10,
      'Cup (wooden)': 8,
      'Brush': 12,
      'Full-Length Mirror': 70000,
      'Small Mirror': 20000,
      'Oil Lamp': 200,
      'Small Table': 1000,
      'Large Table': 4500,
      'Oil (500 ml)': 8,
      'Comb': 6,
      'Soap (500 g)': 15,
      'Bowl (clay)': 3,
      'Bowl (wooden)': 6,
      'Bowl (metal)': 20,
      'Pillow': 300,
      'Broom': 7,
    }),

    'Food & Lodging': _createItems({
      'Lodging (1 night, common room)': 5,
      'Beer (mug)': 10,
      'Cheese (500 g)': 25,
      'Rations (1 week)': 200,
      'Beer (jug)': 25,
      'Lodging (1 night, private room)': 200,
      'Tea (500 g)': 600,
      'Pickled Vegetables': 3,
      'Meal (full inn meal)': 25,
      'Lodging (1 week, private room)': 50000,
      'Sweets (500 g)': 800,
      'Meal (stew)': 5,
      'Lodging (1 week, private house)': 200000,
      'Fruit (fresh basket)': 20,
      'Bath': 100,
      'Mead (mug)': 15,
      'Vegetables (fresh basket)': 25,
      'Basic Hygiene': 2,
      'Wine (cheap bottle)': 20,
      'Dried Meat (500 g)': 35,
      'Bread (slice)': 5,
      'Wine (fine bottle)': 300,
    }),

    'Animals, Mounts & Services': _createItems({
      'Saddlebags': 1000,
      'Dog': 1500,
      'Cart': 2000,
      'Wagon': 15000,
      'Riding Horse': 12000,
      'Draft Horse': 5000,
      'Stable (per day)': 10,
      'Falcon': 7500,
      'Mule': 2000,
      'Feed (per day)': 5,
      'Saddle': 2000,
    }),
  };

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
