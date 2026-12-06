//lib/data/classes.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/character/starting_resource.dart';
import 'package:da_roller/models/talents/talent_level.dart';

const List<String> characterClasses = ['warrior', 'rogue', 'mage'];

const List<CharacterClass> characterClassData = [
  // ---------------------------------------------------------------------------
  // WARRIOR
  // ---------------------------------------------------------------------------
  CharacterClass(
    id: 'warrior',
    primaryAttributes: ['CONSTITUTION', 'STRENGTH', 'DEXTERITY'],
    secondaryAttributes: [
      'CUNNING',
      'COMMUNICATION',
      'MAGIC',
      'PERCEPTION',
      'WILLPOWER',
    ],
    startingHealth: StartingResource(baseValue: 30, diceCount: 1),
    weaponGroups: [WeaponGroup.brawling],
    additionalWeaponGroupSelection: WeaponGroupSelection(
      options: [
        WeaponGroup.bows,
        WeaponGroup.bludgeoningWeapons,
        WeaponGroup.polearms,
        WeaponGroup.staves,
        WeaponGroup.lightBlades,
        WeaponGroup.heavyBlades,
        WeaponGroup.spears,
        WeaponGroup.cavalryLances,
        WeaponGroup.axes,
      ],
      selectionCount: 3,
    ),
    powers: [
      ClassPower(
        id: 'warrior_initial_talents',
        level: 1,
        type: ClassPowerType.talent,
        rank: TalentLevel.novice,
        selectionOptions: [
          'archery_style',
          'dual_weapon_style',
          'single_weapon_style',
          'thrown_weapon_style',
          'two_handed_style',
          'weapon_and_shield_style',
        ],
        selectionCount: 2,
      ),
      ClassPower(
        id: 'armor_training',
        level: 1,
        type: ClassPowerType.armor,
        rank: TalentLevel.novice,
        talentId: 'armor_training',
      ),
    ],
  ),

  // ---------------------------------------------------------------------------
  // ROGUE
  // ---------------------------------------------------------------------------
  CharacterClass(
    id: 'rogue',
    primaryAttributes: ['COMMUNICATION', 'DEXTERITY', 'PERCEPTION'],
    secondaryAttributes: [
      'CUNNING',
      'CONSTITUTION',
      'STRENGTH',
      'MAGIC',
      'WILLPOWER',
    ],
    startingHealth: StartingResource(
      baseValue: 25,
      attributeName: 'CONSTITUTION',
      diceCount: 1,
    ),
    weaponGroups: [
      WeaponGroup.bows,
      WeaponGroup.brawling,
      WeaponGroup.lightBlades,
      WeaponGroup.staves,
    ],
    powers: [
      ClassPower(id: 'backstab', level: 1, type: ClassPowerType.combat),
      ClassPower(id: 'rogue_armor', level: 1, type: ClassPowerType.armor),
      ClassPower(
        id: 'rogue_initial_talent',
        level: 1,
        type: ClassPowerType.talent,
        rank: TalentLevel.novice,
        selectionOptions: ['scouting', 'contacts', 'thievery'],
        selectionCount: 1,
      ),
    ],
  ),

  // ---------------------------------------------------------------------------
  // MAGE
  // ---------------------------------------------------------------------------
  CharacterClass(
    id: 'mage',
    primaryAttributes: ['CUNNING', 'MAGIC', 'WILLPOWER'],
    secondaryAttributes: [
      'COMMUNICATION',
      'CONSTITUTION',
      'DEXTERITY',
      'STRENGTH',
      'PERCEPTION',
    ],
    startingHealth: StartingResource(
      baseValue: 20,
      attributeName: 'CONSTITUTION',
      diceCount: 1,
    ),
    startingMana: StartingResource(
      baseValue: 10,
      attributeName: 'MAGIC',
      diceCount: 1,
    ),
    weaponGroups: [WeaponGroup.brawling, WeaponGroup.staves],
    powers: [
      ClassPower(id: 'arcane_lance', level: 1, type: ClassPowerType.combat),
      ClassPower(id: 'mana_points', level: 1, type: ClassPowerType.resource),
      ClassPower(
        id: 'mage_initial_talent',
        level: 1,
        type: ClassPowerType.talent,
        rank: TalentLevel.novice,
        selectionOptions: ['surgery', 'knowledge', 'linguistics'],
        selectionCount: 1,
      ),
      ClassPower(id: 'magic_training', level: 1, type: ClassPowerType.magic),
    ],
  ),
];
