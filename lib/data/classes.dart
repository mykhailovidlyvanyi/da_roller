//lib/data/classes.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/class_power.dart';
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
    baseHealth: 30,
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
      // Level up powers. Specializations are placeholders for now: they
      // are shown, but give no talent.
      ClassPower(
        id: 'warrior_level_2_focus',
        translationId: 'warrior_new_focus',
        level: 2,
        type: ClassPowerType.focus,
        selectionOptions: [
          'cunning_military_lore',
          'dexterity_riding',
          'strength_climbing',
        ],
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_3_talent',
        translationId: 'class_new_talent',
        level: 3,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_dual_strike_bonus',
        level: 4,
        type: ClassPowerType.stunt,
      ),
      ClassPower(
        id: 'warrior_level_4_weapon_group',
        translationId: 'warrior_new_weapon_group',
        level: 4,
        type: ClassPowerType.weaponGroup,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_5_talent',
        translationId: 'class_new_talent',
        level: 5,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_6_specialization',
        translationId: 'class_specialization',
        level: 6,
        type: ClassPowerType.specialization,
        rank: TalentLevel.novice,
      ),
      ClassPower(
        id: 'warrior_threaten_bonus',
        level: 7,
        type: ClassPowerType.stunt,
      ),
      ClassPower(
        id: 'warrior_level_7_talent',
        translationId: 'class_new_talent',
        level: 7,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_8_weapon_group',
        translationId: 'warrior_new_weapon_group',
        level: 8,
        type: ClassPowerType.weaponGroup,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_8_specialization',
        translationId: 'class_specialization_expert',
        level: 8,
        type: ClassPowerType.specialization,
        rank: TalentLevel.expert,
      ),
      ClassPower(
        id: 'warrior_expert_strike',
        level: 9,
        type: ClassPowerType.combat,
      ),
      ClassPower(
        id: 'warrior_level_9_talent',
        translationId: 'class_new_talent',
        level: 9,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_10_specialization',
        translationId: 'class_specialization_master',
        level: 10,
        type: ClassPowerType.specialization,
        rank: TalentLevel.master,
      ),
      ClassPower(
        id: 'warrior_level_11_talent',
        translationId: 'class_new_talent',
        level: 11,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(id: 'warrior_veteran', level: 12, type: ClassPowerType.combat),
      ClassPower(
        id: 'warrior_level_13_talent',
        translationId: 'class_new_talent',
        level: 13,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_14_specialization',
        translationId: 'class_specialization',
        level: 14,
        type: ClassPowerType.specialization,
        rank: TalentLevel.novice,
      ),
      ClassPower(
        id: 'warrior_quick_strike',
        level: 15,
        type: ClassPowerType.combat,
      ),
      ClassPower(
        id: 'warrior_level_15_talent',
        translationId: 'class_new_talent',
        level: 15,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_16_specialization',
        translationId: 'class_specialization_expert',
        level: 16,
        type: ClassPowerType.specialization,
        rank: TalentLevel.expert,
      ),
      ClassPower(
        id: 'warrior_sweeping_dual_strike',
        level: 17,
        type: ClassPowerType.stunt,
      ),
      ClassPower(
        id: 'warrior_level_17_talent',
        translationId: 'class_new_talent',
        level: 17,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_level_18_specialization',
        translationId: 'class_specialization_master',
        level: 18,
        type: ClassPowerType.specialization,
        rank: TalentLevel.master,
      ),
      ClassPower(
        id: 'warrior_level_19_talent',
        translationId: 'class_new_talent',
        level: 19,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'warrior_epic_warrior',
        level: 20,
        type: ClassPowerType.stuntType,
        selectionOptions: stuntTypes,
        selectionCount: 1,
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
    baseHealth: 25,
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
      // Level up powers. Specializations are placeholders for now: they
      // are shown, but give no talent.
      ClassPower(
        id: 'rogue_pierce_armor_bonus',
        level: 2,
        type: ClassPowerType.stunt,
      ),
      ClassPower(
        id: 'rogue_level_3_talent',
        translationId: 'class_new_talent',
        level: 3,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(id: 'rogue_feint', level: 4, type: ClassPowerType.combat),
      ClassPower(
        id: 'rogue_level_5_talent',
        translationId: 'class_new_talent',
        level: 5,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'rogue_that_makes_me_wonder_bonus',
        level: 6,
        type: ClassPowerType.stunt,
      ),
      ClassPower(
        id: 'rogue_level_6_specialization',
        translationId: 'class_specialization',
        level: 6,
        type: ClassPowerType.specialization,
        rank: TalentLevel.novice,
      ),
      ClassPower(
        id: 'rogue_dirty_fighting',
        level: 7,
        type: ClassPowerType.combat,
      ),
      ClassPower(
        id: 'rogue_level_7_talent',
        translationId: 'class_new_talent',
        level: 7,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'rogue_level_8_specialization',
        translationId: 'class_specialization_expert',
        level: 8,
        type: ClassPowerType.specialization,
        rank: TalentLevel.expert,
      ),
      ClassPower(id: 'rogue_lethality', level: 9, type: ClassPowerType.combat),
      ClassPower(
        id: 'rogue_level_9_talent',
        translationId: 'class_new_talent',
        level: 9,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'rogue_level_10_specialization',
        translationId: 'class_specialization_master',
        level: 10,
        type: ClassPowerType.specialization,
        rank: TalentLevel.master,
      ),
      ClassPower(
        id: 'rogue_level_11_talent',
        translationId: 'class_new_talent',
        level: 11,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(id: 'rogue_evasive', level: 12, type: ClassPowerType.combat),
      ClassPower(
        id: 'rogue_level_13_talent',
        translationId: 'class_new_talent',
        level: 13,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'rogue_with_a_flourish_bonus',
        level: 13,
        type: ClassPowerType.stunt,
      ),
      ClassPower(
        id: 'rogue_level_14_specialization',
        translationId: 'class_specialization',
        level: 14,
        type: ClassPowerType.specialization,
        rank: TalentLevel.novice,
      ),
      ClassPower(
        id: 'rogue_level_15_talent',
        translationId: 'class_new_talent',
        level: 15,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(id: 'rogue_puncture', level: 15, type: ClassPowerType.stunt),
      ClassPower(
        id: 'rogue_level_16_specialization',
        translationId: 'class_specialization_expert',
        level: 16,
        type: ClassPowerType.specialization,
        rank: TalentLevel.expert,
      ),
      ClassPower(
        id: 'rogue_level_17_talent',
        translationId: 'class_new_talent',
        level: 17,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'rogue_quick_shot',
        level: 17,
        type: ClassPowerType.combat,
      ),
      ClassPower(
        id: 'rogue_level_18_specialization',
        translationId: 'class_specialization_master',
        level: 18,
        type: ClassPowerType.specialization,
        rank: TalentLevel.master,
      ),
      ClassPower(
        id: 'rogue_level_19_talent',
        translationId: 'class_new_talent',
        level: 19,
        type: ClassPowerType.talent,
        selectionCount: 1,
      ),
      ClassPower(
        id: 'rogue_epic_rogue',
        level: 20,
        type: ClassPowerType.stuntType,
        selectionOptions: stuntTypes,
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
    baseHealth: 20,
    baseMana: 10,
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
