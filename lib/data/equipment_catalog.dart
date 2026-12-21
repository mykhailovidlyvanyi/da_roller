//lib/data/equipment_catalog.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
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
    MiscellaneousItem(
      catalogId: 'backpack',
      name: "Backpack",
      cost: 0,
      details: 'Starting equipment',
    ),
    MiscellaneousItem(
      catalogId: 'travellers_clothes',
      name: "Traveller's Clothes",
      cost: 0,
      details: 'Starting equipment',
    ),
    MiscellaneousItem(
      catalogId: 'waterskin',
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
      catalogId: 'light_leather_armour',
      type: ArmorType.leather,
      name: 'Light Leather Armour',
      armorRating: 3,
      armorPenalty: 0,
      strain: 1,
      cost: 1500,
    ),
    Armor(
      catalogId: 'heavy_leather_armour',
      type: ArmorType.leather,
      name: 'Heavy Leather Armour',
      armorRating: 4,
      armorPenalty: -1,
      strain: 2,
      cost: 3000,
    ),
    Armor(
      catalogId: 'light_mail_armour',
      type: ArmorType.mail,
      name: 'Light Mail Armour',
      armorRating: 5,
      armorPenalty: -2,
      strain: 3,
      cost: 5000,
    ),
    Armor(
      catalogId: 'heavy_mail_armour',
      type: ArmorType.mail,
      name: 'Heavy Mail Armour',
      armorRating: 7,
      armorPenalty: -3,
      strain: 4,
      cost: 7500,
    ),
    Armor(
      catalogId: 'light_plate_armour',
      type: ArmorType.plate,
      name: 'Light Plate Armour',
      armorRating: 8,
      armorPenalty: -4,
      strain: 5,
      cost: 10000,
    ),
    Armor(
      catalogId: 'heavy_plate_armour',
      type: ArmorType.plate,
      name: 'Heavy Plate Armour',
      armorRating: 10,
      armorPenalty: -5,
      strain: 6,
      cost: 15000,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Shields
  // ---------------------------------------------------------------------------

  static final List<Shield> shields = [
    Shield(
      catalogId: 'light_shield',
      name: 'Light Shield',
      defenseBonus: 1,
      cost: 1500,
    ),
    Shield(
      catalogId: 'medium_shield',
      name: 'Medium Shield',
      defenseBonus: 2,
      cost: 3000,
    ),
    Shield(
      catalogId: 'heavy_shield',
      name: 'Heavy Shield',
      defenseBonus: 3,
      cost: 6000,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Melee weapons
  // ---------------------------------------------------------------------------

  /// The Fist every character fights with when no melee weapon is
  /// equipped and no plate armour is worn. It is not an inventory item and
  /// cannot be bought, so it is not in [meleeWeapons].
  static final MeleeWeapon fist = _fist(damageDieSides: 3);

  /// The Fist of a character with the Unarmed Style talent, which deals 1d6
  /// damage instead of 1d3.
  static final MeleeWeapon unarmedStyleFist = _fist(damageDieSides: 6);

  static MeleeWeapon _fist({required int damageDieSides}) => MeleeWeapon(
    id: fistId,
    catalogId: 'fist',
    name: 'Fist',
    attackBonus: 0,
    damageDice: 1,
    damageDieSides: damageDieSides,
    damageModifier: 0,
    weaponGroup: WeaponGroup.brawling,
    mainAttribute: WeaponAttribute.dexterity,
    cost: 0,
  );

  static const String fistId = 'fist';

  /// The Gauntlet of plate armour, which replaces the Fist while the
  /// character wears plate. It shares the bought Gauntlet's catalog id for
  /// its name and description, but is not an inventory item.
  static final MeleeWeapon plateGauntlet = MeleeWeapon(
    id: plateGauntletId,
    catalogId: 'gauntlet',
    name: 'Gauntlet',
    attackBonus: 0,
    damageDice: 1,
    damageModifier: 1,
    weaponGroup: WeaponGroup.brawling,
    mainAttribute: WeaponAttribute.dexterity,
    cost: 0,
  );

  static const String plateGauntletId = 'plate_gauntlet';

  /// The Improvised Weapon every character can attack with at any time,
  /// whatever weapon is equipped. It is not an inventory item and cannot
  /// be bought, so it is not in [meleeWeapons].
  static final MeleeWeapon improvisedWeapon = MeleeWeapon(
    id: improvisedWeaponId,
    catalogId: 'improvised_weapon',
    name: 'Improvised Weapon',
    attackBonus: 0,
    damageDice: 1,
    damageModifier: -1,
    weaponGroup: WeaponGroup.brawling,
    mainAttribute: WeaponAttribute.dexterity,
    cost: 0,
  );

  static const String improvisedWeaponId = 'improvised_weapon';

  /// The Arcane Lance a Mage casts while holding a Staff (a level 1 class
  /// power). It is not an inventory item, so it is not in [rangedWeapons].
  static final RangedWeapon arcaneLance = RangedWeapon(
    id: arcaneLanceId,
    catalogId: 'arcane_lance',
    name: 'Arcane Lance',
    attackBonus: 0,
    damageDice: 1,
    damageModifier: 0,
    shortRange: 16,
    longRange: 16,
    reload: ReloadAction.none,
    mainAttribute: WeaponAttribute.magic,
    cost: 0,
  );

  static const String arcaneLanceId = 'arcane_lance';

  static final List<MeleeWeapon> meleeWeapons = [
    // Bludgeoning Weapons - Strength
    MeleeWeapon(
      catalogId: 'mace',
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
      catalogId: 'hammer',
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
      catalogId: 'maul',
      name: 'Maul',
      isTwoHanded: true,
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
      catalogId: 'halberd',
      name: 'Halberd',
      isTwoHanded: true,
      strikeType: StrikeType.slashing,
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 3,
      weaponGroup: WeaponGroup.polearms,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 2500,
    ),
    MeleeWeapon(
      catalogId: 'military_fork',
      name: 'Military Fork',
      isTwoHanded: true,
      strikeType: StrikeType.piercing,
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 0,
      weaponGroup: WeaponGroup.polearms,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 2,
      cost: 1800,
    ),
    MeleeWeapon(
      catalogId: 'glaive',
      name: 'Glaive',
      isTwoHanded: true,
      strikeType: StrikeType.slashing,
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
      catalogId: 'gauntlet',
      name: 'Gauntlet',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.brawling,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 400,
    ),

    // Staves - Dexterity
    MeleeWeapon(
      catalogId: 'staff',
      name: 'Staff',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.staves,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 300,
      isMageWeapon: true,
    ),
    MeleeWeapon(
      catalogId: 'morningstar',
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
      catalogId: 'club',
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
      catalogId: 'spiked_buckler',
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
      catalogId: 'rapier',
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
      catalogId: 'main_gauche',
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
      catalogId: 'dagger',
      name: 'Dagger',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      weaponGroup: WeaponGroup.lightBlades,
      mainAttribute: WeaponAttribute.dexterity,
      cost: 900,
    ),
    MeleeWeapon(
      catalogId: 'shortsword',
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
      catalogId: 'bastard_sword',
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
      catalogId: 'greatsword',
      name: 'Greatsword',
      isTwoHanded: true,
      attackBonus: 0,
      damageDice: 3,
      damageModifier: 0,
      weaponGroup: WeaponGroup.heavyBlades,
      mainAttribute: WeaponAttribute.strength,
      minStrength: 3,
      cost: 2300,
    ),
    MeleeWeapon(
      catalogId: 'longsword',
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
      catalogId: 'spear',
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
      catalogId: 'pike',
      name: 'Pike',
      isTwoHanded: true,
      strikeType: StrikeType.piercing,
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
      catalogId: 'jousting_lance',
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
      catalogId: 'mounted_lance',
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
      catalogId: 'heavy_mounted_lance',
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
      catalogId: 'battleaxe',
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
      catalogId: 'greataxe',
      name: 'Greataxe',
      isTwoHanded: true,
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
      catalogId: 'shortbow',
      name: 'Shortbow',
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 1,
      shortRange: 16,
      longRange: 32,
      reload: ReloadAction.minorAction,
      ammunitionType: AmmunitionType.arrows,
      weaponGroup: WeaponGroup.bows,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: -1,
      cost: 900,
    ),
    RangedWeapon(
      catalogId: 'longbow',
      name: 'Longbow',
      isTwoHanded: true,
      attackBonus: 0,
      damageDice: 1,
      damageModifier: 3,
      shortRange: 26,
      longRange: 52,
      reload: ReloadAction.minorAction,
      ammunitionType: AmmunitionType.arrows,
      weaponGroup: WeaponGroup.bows,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: 1,
      cost: 1500,
    ),
    RangedWeapon(
      catalogId: 'crossbow',
      name: 'Crossbow',
      attackBonus: 0,
      damageDice: 2,
      damageModifier: 1,
      shortRange: 30,
      longRange: 60,
      reload: ReloadAction.majorAction,
      ammunitionType: AmmunitionType.bolts,
      weaponGroup: WeaponGroup.bows,
      mainAttribute: WeaponAttribute.dexterity,
      minStrength: 1,
      cost: 2000,
    ),
    RangedWeapon(
      catalogId: 'javelin',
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
      catalogId: 'throwing_knife',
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
      catalogId: 'throwing_axe',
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

  static MiscellaneousItem _item(String catalogId, String name, int cost) {
    return MiscellaneousItem(catalogId: catalogId, name: name, cost: cost);
  }

  /// All prices are stored in copper coins (CC).
  ///
  /// PC = 1 CC
  /// PP = 100 CC
  /// PO = 10,000 CC

  /// Categories of [otherEquipment] that are not offered on the Equipment
  /// step: furniture and other household things an adventurer does not carry.
  static const Set<String> nonPurchasableCategoryIds = {'household_objects'};

  /// Entries of [otherEquipment] that are services used on the spot, not
  /// things to carry. They are not offered on the Equipment step.
  static const Set<String> serviceItemIds = {
    'lodging_1_night_common_room',
    'lodging_1_night_private_room',
    'lodging_1_week_private_room',
    'lodging_1_week_private_house',
    'meal_full_inn_meal',
    'meal_stew',
    'beer_mug',
    'mead_mug',
    'bath',
    'basic_hygiene',
    'stable_per_day',
  };

  static final Map<String, List<MiscellaneousItem>> otherEquipment = {
    'travel_and_adventure': [
      _item('whistle', 'Whistle', 2200),
      _item('string_common_50_m', 'String (common, 50 yd)', 100),
      _item('fishing_line_50_m', 'Fishing Line (50 yd)', 200),
      _item('cork_float', 'Cork Float', 3000),
      _item('stink_bomb', 'Stink Bomb', 600),
      _item('smoke_bomb', 'Smoke Bomb', 1500),
      _item('compass', 'Compass', 50000),
      _item('brass_cane', 'Brass Tankard', 10),
      _item('playing_cards', 'Playing Cards', 3500),
      _item('blanket', 'Blanket', 600),
      _item('rope_common_20_m', 'Rope (common, 20 yd)', 200),
      _item('rope_silk_20_m', 'Rope (silk, 20 yd)', 10000),
      _item('chain_5_m', 'Chain (5 yd)', 10000),
      _item('dice', 'Dice', 2000),
      _item('fishing_equipment', 'Fishing Equipment', 1000),
      _item('hand_mirror_metal', 'Hand Mirror (metal)', 300),
      _item('spike', 'Spike', 5),
      _item('frying_pan_iron', 'Frying Pan (iron)', 500),
      _item('grappling_hook_common', 'Hook', 2500),
      _item('grappling_hook_harpoon', 'Grappling Hook', 40000),
      _item('lockpicks', 'Lockpicks', 1200),
      _item('chalk', 'Chalk', 2),
      _item('manacles', 'Manacles', 30000),
      _item('pole', 'Pole', 3),
      _item('incense', 'Incense', 200),
      _item('hunter_trap', 'Hunter Trap', 800),
      _item('lantern', 'Lantern', 500),
      _item('canvas_common', 'Canvas (common)', 2000),
      _item('canvas_waterproof', 'Canvas (waterproof)', 3500),
      _item('spyglass', 'Spyglass', 150000),
      _item('pot_iron', 'Pot (iron)', 1000),
      _item('flint_and_steel', 'Flint and Steel', 10),
      _item('whetstone', 'Whetstone', 10),
      _item('plate_brass', 'Plate (brass)', 7),
      _item('sleeping_bag', 'Sleeping Bag', 1000),
      _item('cutlery', 'Cutlery', 200),
      _item('tent_small', 'Tent (small)', 1000),
      _item('tent_large', 'Tent (large)', 3500),
      _item('torch', 'Torch', 10),
      _item('fire_starter_tube', 'Fire Starter Tube', 800),
      _item('candle_2', 'Candle (2)', 5),
      _item('candle_clock', 'Candle Clock', 1000),
    ],

    'transport_and_storage': [
      _item('bucket_wooden', 'Bucket (wooden)', 11),
      _item('barrel', 'Barrel', 900),
      _item('small_barrel', 'Small Barrel', 300),
      _item('chest_small', 'Chest (small)', 10000),
      _item('chest_large', 'Chest (large)', 50000),
      _item('bag', 'Bag', 8),
      _item('belt_pouch', 'Belt Pouch', 100),
      _item('padlock_cylindrical', 'Padlock (cylindrical)', 20000),
      _item('padlock_keyed', 'Padlock (keyed)', 60000),
      _item('crate', 'Crate', 20),
      _item('basket_wicker', 'Basket (wicker)', 7),
      _item('hinge', 'Hinge', 100),
      _item('bolt', 'Bolt', 400),
      _item('metal_flask', 'Metal Flask', 50),
      _item('bottle_clay', 'Bottle (clay)', 3),
      _item('bottle_glass', 'Bottle (glass)', 8),
      _item('backpack', 'Backpack', 900),
      _item('backpack_traveller', 'Backpack (traveller)', 1500),
      _item('waterskin', 'Waterskin', 40),
      _item('sack', 'Sack', 5),
      _item('sawdust_30_cm3', 'Sawdust (30 cm³)', 1),
    ],

    'tools': [
      _item('rake', 'Rake', 300),
      _item('portable_anvil', 'Portable Anvil', 4000),
      _item('drill', 'Drill', 500),
      _item('small_glue_pot', 'Small Glue Pot', 7),
      _item('hoe', 'Hoe', 200),
      _item('rope_ladder_4_m', 'Rope Ladder (4 yd)', 300),
      _item('wooden_ladder_4_m', 'Wooden Ladder (4 yd)', 300),
      _item('skinning_knife', 'Skinning Knife', 400),
      _item('sickle', 'Sickle', 35),
      _item('scythe', 'Scythe', 500),
      _item('bellows', 'Bellows', 12),
      _item('pitchfork', 'Pitchfork', 500),
      _item('chisel', 'Chisel', 100),
      _item('hatchet', 'Hatchet', 500),
      _item('woodcutter_axe', 'Woodcutter Axe', 800),
      _item('mallet', 'Mallet', 6),
      _item('hammer_iron', 'Hammer (iron)', 500),
      _item('hammer_blacksmith', 'Hammer (blacksmith)', 800),
      _item('hammer_construction', 'Hammer (construction)', 2000),
      _item('shovel', 'Shovel', 300),
      _item('garden_trowel', 'Garden Trowel', 400),
      _item('crowbar', 'Crowbar', 300),
      _item('tongs_hand', 'Tongs (hand)', 100),
      _item('tongs_forge', 'Tongs (forge)', 400),
      _item('nails_25', 'Nails (25)', 20),
      _item('saw', 'Saw', 400),
      _item('awl', 'Awl', 300),
    ],

    'clothing': [
      _item('travellers_clothes', "Traveller's Clothes", 1200),
      _item('boots', 'Boots', 500),
      _item('trousers', 'Trousers', 100),
      _item('knee_length_trousers', 'Knee-Length Trousers', 8),
      _item('shirt', 'Shirt', 200),
      _item('hood', 'Hood', 5),
      _item('hat', 'Hat', 100),
      _item('slippers', 'Slippers', 8),
      _item('belt', 'Belt', 7),
      _item('vest', 'Vest', 6),
      _item('sash', 'Sash', 5),
      _item('doublet', 'Doublet', 9),
      _item('jacket', 'Jacket', 200),
      _item('gloves', 'Gloves', 400),
      _item('cloak', 'Cloak', 300),
      _item('cloth_mask', 'Cloth Mask', 8),
      _item('moulded_mask', 'Moulded Mask', 300),
      _item('socks', 'Socks', 16),
      _item('wizard_robe', 'Wizard Robe', 600),
      _item('robe_clothing', 'Robe (clothing)', 11),
      _item('underwear', 'Underwear', 3),
      _item('skirt', 'Skirt', 7),
      _item('sandals', 'Sandals', 6),
      _item('shoes', 'Shoes', 100),
      _item('tabard', 'Tabard', 7),
      _item('loincloth', 'Loincloth', 1),
      _item('dress', 'Dress', 12),
      _item('formal_dress', 'Formal Dress', 4000),
    ],

    'trade_goods_and_raw_materials': [
      _item('cotton_10_m_thread', 'Cotton (10 yd thread)', 2000),
      _item('beeswax_500_g', 'Beeswax (500 g)', 1000),
      _item('food_500_g_dried', 'Food (500 g, dried)', 300),
      _item('food_500_g_fresh', 'Food (500 g, fresh)', 400),
      _item('dye_500_ml', 'Dye (500 ml)', 2500),
      _item('leather_500_g', 'Leather (500 g)', 800),
      _item('flour_500_g', 'Flour (500 g)', 200),
      _item('wool_500_g', 'Wool (500 g)', 35),
      _item('linen_10_m_thread', 'Linen (10 yd thread)', 1500),
      _item('honey_30_ml', 'Honey (30 ml)', 200),
      _item('beads_10', 'Beads (10)', 15),
      _item('small_hide', 'Small Hide', 1500),
      _item('large_hide', 'Large Hide', 4000),
      _item('feathers_500_g', 'Feathers (500 g)', 4500),
      _item('salt_500_g', 'Salt (500 g)', 2500),
      _item('silk_1_m2', 'Silk (1 sq yd)', 3500),
      _item('spices_30_g', 'Spices (30 g)', 50000),
    ],

    'professional_equipment': [
      _item('book_lock', 'Book Lock', 20000),
      _item('sealing_wax', 'Sealing Wax', 5),
      _item('hunting_horn', 'Hunting Horn', 800),
      _item('musical_instrument_horn', 'Musical Instrument (horn)', 1500),
      _item('musical_instrument_string', 'Musical Instrument (string)', 2000),
      _item('musical_instrument_drum', 'Musical Instrument (drum)', 800),
      _item('musical_instrument_wind', 'Musical Instrument (wind)', 1000),
      _item('healer_kit', 'Healer Kit', 2500),
      _item('illumination_kit', 'Illumination Kit', 50000),
      _item('painter_kit', 'Painter Kit', 10000),
      _item('pencil', 'Pencil', 1),
      _item('blank_book_30_pages', 'Blank Book (30 pages)', 10000),
      _item('paper', 'Paper', 3),
      _item('map_paper', 'Map Paper', 100),
      _item('quill', 'Quill', 3),
      _item('parchment', 'Parchment', 100),
      _item('seal_standard', 'Seal (standard)', 500),
      _item('seal_custom', 'Seal (custom)', 60000),
      _item('canvas', 'Canvas', 500),
      _item('ink_bottle', 'Ink (bottle)', 20),
      _item('oil_paint_pot', 'Oil Paint (pot)', 300),
    ],

    'household_objects': [
      _item('bed_frame', 'Bed Frame', 3000),
      _item('bench', 'Bench', 25),
      _item('chair_wooden', 'Chair (wooden)', 1000),
      _item('chair_upholstered', 'Chair (upholstered)', 2500),
      _item('cauldron', 'Cauldron', 3500),
      _item('goblet', 'Goblet', 30000),
      _item('mug_clay', 'Mug (clay)', 8),
      _item('mug_metal', 'Mug (metal)', 15),
      _item('cotton_blanket', 'Cotton Blanket', 400),
      _item('bedspread', 'Bedspread', 1000),
      _item('mattress_straw', 'Mattress (straw)', 2000),
      _item('mattress_feather', 'Mattress (feather)', 4500),
      _item('cup_clay', 'Cup (clay)', 5),
      _item('cup_brass', 'Cup (brass)', 10),
      _item('cup_wooden', 'Cup (wooden)', 8),
      _item('brush', 'Brush', 12),
      _item('full_length_mirror', 'Full-Length Mirror', 70000),
      _item('small_mirror', 'Small Mirror', 20000),
      _item('oil_lamp', 'Oil Lamp', 200),
      _item('small_table', 'Small Table', 1000),
      _item('large_table', 'Large Table', 4500),
      _item('oil_500_ml', 'Oil (500 ml)', 8),
      _item('comb', 'Comb', 6),
      _item('soap_500_g', 'Soap (500 g)', 15),
      _item('bowl_clay', 'Bowl (clay)', 3),
      _item('bowl_wooden', 'Bowl (wooden)', 6),
      _item('bowl_metal', 'Bowl (metal)', 20),
      _item('pillow', 'Pillow', 300),
      _item('broom', 'Broom', 7),
    ],

    'food_and_lodging': [
      _item('lodging_1_night_common_room', 'Lodging (1 night, common room)', 5),
      _item('beer_mug', 'Beer (mug)', 10),
      _item('cheese_500_g', 'Cheese (500 g)', 25),
      _item('rations_1_week', 'Rations (1 week)', 200),
      _item('beer_jug', 'Beer (jug)', 25),
      _item(
        'lodging_1_night_private_room',
        'Lodging (1 night, private room)',
        200,
      ),
      _item('tea_500_g', 'Tea (500 g)', 600),
      _item('pickled_vegetables', 'Pickled Vegetables', 3),
      _item('meal_full_inn_meal', 'Meal (full inn meal)', 25),
      _item(
        'lodging_1_week_private_room',
        'Lodging (1 week, private room)',
        50000,
      ),
      _item('sweets_500_g', 'Sweets (500 g)', 800),
      _item('meal_stew', 'Meal (stew)', 5),
      _item(
        'lodging_1_week_private_house',
        'Lodging (1 week, private house)',
        200000,
      ),
      _item('fruit_fresh_basket', 'Fruit (fresh basket)', 20),
      _item('bath', 'Bath', 100),
      _item('mead_mug', 'Mead (mug)', 15),
      _item('vegetables_fresh_basket', 'Vegetables (fresh basket)', 25),
      _item('basic_hygiene', 'Basic Hygiene', 2),
      _item('wine_cheap_bottle', 'Wine (cheap bottle)', 20),
      _item('dried_meat_500_g', 'Dried Meat (500 g)', 35),
      _item('bread_slice', 'Bread (slice)', 5),
      _item('wine_fine_bottle', 'Wine (fine bottle)', 300),
    ],

    'animals_mounts_and_services': [
      _item('saddlebags', 'Saddlebags', 1000),
      _item('dog', 'Dog', 1500),
      _item('cart', 'Cart', 2000),
      _item('wagon', 'Wagon', 15000),
      _item('riding_horse', 'Riding Horse', 12000),
      _item('draft_horse', 'Draft Horse', 5000),
      _item('stable_per_day', 'Stable (per day)', 10),
      _item('falcon', 'Falcon', 7500),
      _item('mule', 'Mule', 2000),
      _item('feed_per_day', 'Feed (per day)', 5),
      _item('saddle', 'Saddle', 2000),
    ],
  };

  // ---------------------------------------------------------------------------
  // Ammunition
  // ---------------------------------------------------------------------------

  static final Ammunition arrows = Ammunition(
    catalogId: 'arrows',
    name: 'Arrows',
    details: '20 arrows',
    type: AmmunitionType.arrows,
  );

  static final Ammunition bolts = Ammunition(
    catalogId: 'bolts',
    name: 'Bolts',
    details: '20 bolts',
    type: AmmunitionType.bolts,
  );

  static final Map<String, int> ammunitionCosts = {'arrows': 200, 'bolts': 300};
}
