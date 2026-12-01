//lib/data/backgrounds.dart

import 'package:da_roller/models/character/character_background.dart';

import '../models/character/background_resistance.dart';

const List<CharacterBackground> backgrounds = [
  CharacterBackground(
    name: 'Surface Dwarf',
    availableRaces: ['Dwarf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'communication_bargaining',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'High-Born Dwarf',
    availableRaces: ['Dwarf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_crafting',
      'strength_intimidation',
      'strength_might',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
    backgroundBonusCasteChooseOne: ['Artisan', 'Craftsman', 'Warrior'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description:
            'Ability tests to resist spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Low-Born Dwarf',
    availableRaces: ['Dwarf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'constitution_stamina',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
    backgroundBonusCasteChooseOne: ['Merchant', 'Miner', 'Servant'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description:
            'Ability tests to resist spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Duster',
    availableRaces: ['Dwarf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'communication_deception',
      'dexterity_legerdemain',
    ],
    backgroundBonusLanguageChooseAll: ['Dwarven', 'Language of Business'],
    backgroundClassChooseOne: ['Rogue'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description: 'Ability checks to resist the effects of spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Antivan Wanderer',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_bargaining',
      'cunning_navigation',
    ],
    backgroundBonusLanguageChooseAll: ['Antivan', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Apostate',
    availableRaces: ['Human', 'Elf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_natural_lore',
      'willpower_self_discipline',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Fereldan Artisan',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_crafting',
      'cunning_religious_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Avvar',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'communication_animal_handling',
      'strength_climbing',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Nevarran Adventurer',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['strength_might', 'willpower_courage'],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Beresaad Qunari',
    availableRaces: ['Qunari'],
    availableGenders: ['Male'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: ['cunning_qun', 'strength_intimidation'],
    backgroundBonusLanguageChooseAll: ['Qunlat', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
    backgroundBonusCasteChooseOne: [],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: -1,
        description: 'Ability tests to resist spells and other magical effects, including powers of magic items.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Free Marcher Burgher',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_evaluation',
      'communication_bargaining',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Seheron Convert',
    availableRaces: ['Human', 'Elf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['cunning_qun', 'willpower_self_discipline'],
    backgroundBonusLanguageChooseAll: [
      'Qunlat',
      'Language of Commerce',
      'Rivaini',
    ],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Escaped Tevinter Slave',
    availableRaces: ['Elf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: ['perception_hearing', 'strength_might'],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue', 'Mage'],
  ),

  CharacterBackground(
    name: 'City Elf',
    availableRaces: ['Elf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_stealth', 'perception_seeing'],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Dalish Elf',
    availableRaces: ['Elf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['dexterity_bows', 'willpower_courage'],
    backgroundBonusLanguageChooseAll: ['Language of Commerce', 'Elvish'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Scholar',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'cunning_research',
    ],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Exile',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'cunning_cultural_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Fereldan Freeman (Freewoman)',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'willpower_courage',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Circle Mage',
    availableRaces: ['Human', 'Elf'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Magic +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_arcane_lore',
      'cunning_historical_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      'Language of Commerce',
      'Language of your homeland',
      'Ancient Tevinter (read only)',
    ],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Rivaini Merchant',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'communication_seduction',
      'dexterity_acrobatics',
    ],
    backgroundBonusLanguageChooseAll: ['Rivaini', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Fereldan Noble',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_military_lore',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Noble',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_etiquette',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Orlesian Commoner',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_brawling', 'willpower_faith'],
    backgroundBonusLanguageChooseAll: ['Orlesian', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Awakening Sea Reaver',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_acrobatics',
      'perception_seeing',
    ],
    backgroundBonusLanguageChooseAll: [
      'Language of Commerce',
      'Antivan',
      'Orlesian',
      'Rivaini',
    ],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Chasind Wildling',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_stealth', 'strength_climbing'],
    backgroundBonusLanguageChooseAll: ['Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Ander Survivor',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'strength_climbing',
    ],
    backgroundBonusLanguageChooseAll: ['Ander', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),

  CharacterBackground(
    name: 'Tal-Vashoth',
    availableRaces: ['Qunari'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: ['Qunlat', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue', 'Mage'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: -1,
        description: 'Ability tests to resist spells and other magical effects, including powers of magic items.',
      ),
    ],
  ),

  CharacterBackground(
    name: 'Tevinter Altus',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Magic +1'],
    backgroundBonusFocusChooseOne: [
      'communication_leadership',
      'cunning_arcane_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Tevinter Laetan',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'communication_deception',
      'cunning_arcane_lore',
    ],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Mage'],
  ),

  CharacterBackground(
    name: 'Tevinter Soporati',
    availableRaces: ['Human'],

    // benefits.
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'dexterity_brawling',
    ],
    backgroundBonusLanguageChooseAll: ['Tevinter', 'Language of Commerce'],
    backgroundClassChooseOne: ['Warrior', 'Rogue'],
  ),
];
