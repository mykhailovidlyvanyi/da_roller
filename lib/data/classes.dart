//lib/data/classes.dart

import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/character/starting_resource.dart';

import 'package:da_roller/data/weapon_groups.dart';

const List<String> characterClasses = ['Warrior', 'Rogue', 'Mage'];

const List<CharacterClass> characterClassData = [
  // ---------------------------------------------------------------------------
  // WARRIOR
  // ---------------------------------------------------------------------------
  CharacterClass(
    id: 'warrior',
    name: 'Warrior',
    description: 'The warrior is the class of fighters. You can use this class to represent any type of martial character - an ex-soldier, a caravan guard, a mercenary, a militiaman, or a blacksmith turned adventurer. A warrior may fight for honor, revenge, justice, money, or a better future. Some members of this class have received formal training, while others fight by instinct. But all know how to hold their own in a fight. As a warrior, you will generally find yourself on the front lines and in the most dangerous areas of combat. You have access to more weapons and heavier armor than members of any other class, and can both deal and withstand a great deal of damage. Often, it falls to you to face the toughest enemies, so that the rogues and mages in the group have a chance to use their abilities.',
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
        type: ClassPowerType.talent,
        rank: 'Novice',
        selectionOptions: [
          'Style of Archery',
          'Dual Weapon Style',
          'Style of Single Weapon',
          'Throwing Style',
          'Two-Handed Weapon Style',
          'Style of Weapon and Shield',
        ],
        selectionCount: 2,
      ),
      ClassPower(
        name: 'Armor Training',
        description: 'You become a Novice in Armor Training.',
        type: ClassPowerType.armor,
        rank: 'Novice',
      ),
    ],
  ),

  // ---------------------------------------------------------------------------
  // ROGUE
  // ---------------------------------------------------------------------------
  CharacterClass(
    id: 'rogue',
    name: 'Rogue',
    description: 'The rogue represents the classic trickster. You can use this class to portray a thief, scout, charlatan, or spy. While the warrior relies on brute strength and the mage draws upon arcane power, the rogue depends on speed and cunning. Whether trading insults or slipping a dagger between an enemy\'s ribs, a rogue must be clever to prevail. You are the eyes and ears of your group. You excel at ranged combat and can deliver devastating melee attacks with your Backstab ability. However, you are not a front-line fighter. Your Defense is good thanks to your Dexterity, but your light armor means you cannot absorb much damage. Let the warriors face enemies head-on while you use stealth and surprise to catch them off guard. The rogue is the most versatile of all classes. If you are unsure which direction you want to take your character, the rogue is a good choice, offering the flexibility to develop in many different ways. Like warriors and mages, rogues gain specializations as they advance in level, such as assassin and duelist.',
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
        type: ClassPowerType.combat,
      ),
      ClassPower(
        name: 'Rogue Armor',
        description: 'You are comfortable wearing leather armor. Leather armor does not reduce your Speed or Dexterity.',
        type: ClassPowerType.armor,
      ),
      ClassPower(
        name: 'Rogue Initial Talent',
        description: 'You become a Novice in one of the following talents.',
        type: ClassPowerType.talent,
        rank: 'Novice',
        selectionOptions: ['Scouting', 'Contacts', 'Thievery'],
        selectionCount: 1,
      ),
    ],
  ),

  // ---------------------------------------------------------------------------
  // MAGE
  // ---------------------------------------------------------------------------
  CharacterClass(
    id: 'mage',
    name: 'Mage',
    description: 'Magic exists in all living things, but only a select few are capable of manipulating it. The mage class represents these users of magic. They possess the gift (or curse) of absorbing mana, the life force of living beings, and using it to cast spells. This sets them apart from ordinary people. Throughout history, mages have been honored for their power and wisdom in some places and feared and hunted in others, particularly after the dangers of demonic possession became widely understood. Blood magic, practiced by the mages of Tevinter and maleficar, has also contributed to the fear surrounding magic. This class represents the magic users of Thedas, generally members of the Circle of Magi, but sometimes renegade apostates or individuals who obtain their powers from other sources. A mage is capable of extraordinary feats but must be wary of demons when wielding powerful magic. The very gift that allows mages to use magic also makes them vulnerable to possession. As a mage, you will be a master of arcane powers. You should stay out of melee combat and use your spells to support your allies and harm your enemies. Mages generally do not wear armor, leaving them with low Defense. They also have limited access to weapons. However, their extensive access to spells compensates for these weaknesses. Although mages start with only three spells, they gain additional ones over time. Their growing range of options requires more decisions during encounters than other classes. If you are new to role-playing games, keep this in mind before choosing this class. Like warriors and rogues, mages gain specializations as they advance in level, allowing them to focus and develop their powers in particular situations, elements, or schools of magic. These include Force Mage and Shapeshifter.',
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
        type: ClassPowerType.combat,
      ),
      ClassPower(
        name: 'Mana Points',
        description: 'You start with 10 + Magic + 1d6 Mana Points. Each time you gain a level, you gain an additional 1d6 + Magic Mana Points. Mana can be recovered through rest and meditation.',
        type: ClassPowerType.resource,
      ),
      ClassPower(
        name: 'Mage Initial Talent',
        description: 'You become a Novice in one of the following talents.',
        type: ClassPowerType.talent,
        rank: 'Novice',
        selectionOptions: ['Chirurgy', 'Knowledge', 'Linguistics'],
        selectionCount: 1,
      ),
      ClassPower(
        name: 'Magic Training',
        description: 'You gain three starting spells. You can learn additional spells through talents and class powers.',
        type: ClassPowerType.magic,
      ),
    ],
  ),
];
