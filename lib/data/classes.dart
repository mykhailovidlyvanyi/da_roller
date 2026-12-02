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
        name: 'Warrior Initial Talents',
        description: 'You become a Novice in two of the following talents.',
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
        name: 'Armor Training',
        description: 'You become a Novice in Armor Training.',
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
      ClassPower(
        name: 'Backstab',
        description: 'When you attack a target from an unexpected direction or catch them off guard, you can attempt a Backstab. First, use a Move Action to approach your target. Make an opposed Dexterity (Stealth) test against the target\'s Perception (Seeing). If you win, you can use a Major Action to backstab the target, gaining +2 on your attack roll and +1d6 damage. You cannot Backstab an enemy that was already adjacent to you at the beginning of your turn. The Feint ability becomes available at level 4.',
        level: 1,
        type: ClassPowerType.combat,
      ),
      ClassPower(
        name: 'Rogue Armor',
        description: 'You are comfortable wearing leather armor. Leather armor does not reduce your Speed or Dexterity.',
        level: 1,
        type: ClassPowerType.armor,
      ),
      ClassPower(
        name: 'Rogue Initial Talent',
        description: 'You become a Novice in one of the following talents.',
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
      ClassPower(
        name: 'Arcane Lance',
        description: 'While holding a staff, you can make a special ranged attack called Arcane Lance. Resolve it like a normal ranged attack, including the possibility of Stunts. The attack uses Magic (Arcane Lance), has a range of 16 metres, and deals 1d6 + Magic damage. It has no mana cost.',
        level: 1,
        type: ClassPowerType.combat,
      ),
      ClassPower(
        name: 'Mana Points',
        description: 'You start with 10 + Magic + 1d6 Mana Points. Each time you gain a level, you gain an additional 1d6 + Magic Mana Points. Mana can be recovered through rest and meditation.',
        level: 1,
        type: ClassPowerType.resource,
      ),
      ClassPower(
        name: 'Mage Initial Talent',
        description: 'You become a Novice in one of the following talents.',
        level: 1,
        type: ClassPowerType.talent,
        rank: TalentLevel.novice,
        selectionOptions: ['surgery', 'knowledge', 'linguistics'],
        selectionCount: 1,
      ),
      ClassPower(
        name: 'Magic Training',
        description: 'You gain three starting spells. You can learn additional spells through talents and class powers.',
        level: 1,
        type: ClassPowerType.magic,
      ),
    ],
  ),
];
