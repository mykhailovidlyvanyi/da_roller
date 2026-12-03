//lib/data/background/backgrounds.dart

import 'package:da_roller/models/character/character_background.dart';

import 'package:da_roller/models/character/background_language_benefit.dart';
import 'package:da_roller/models/character/background_resistance.dart';

const List<CharacterBackground> backgrounds = [
  CharacterBackground(
    id: 'surface_dwarf',
    availableRaces: ['dwarf'],
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'communication_bargaining',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'dwarven'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'high_born_dwarf',
    availableRaces: ['dwarf'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_crafting',
      'strength_intimidation',
      'strength_might',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'dwarven'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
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
    id: 'low_born_dwarf',
    availableRaces: ['dwarf'],
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'constitution_stamina',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'dwarven'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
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
    id: 'duster',
    availableRaces: ['dwarf'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'communication_deception',
      'dexterity_legerdemain',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'dwarven'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['rogue'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: 2,
        description: 'Ability checks to resist the effects of spells and other magical attacks.',
      ),
    ],
  ),

  CharacterBackground(
    id: 'antivan_wanderer',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_bargaining',
      'cunning_navigation',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'antivan'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'apostate',
    availableRaces: ['human', 'elf'],
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_natural_lore',
      'willpower_self_discipline',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'fereldan_artisan',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_crafting',
      'cunning_religious_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'avvar',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'communication_animal_handling',
      'strength_climbing',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'nevarran_adventurer',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['strength_might', 'willpower_courage'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'beresaad_qunari',
    availableRaces: ['qunari'],
    availableGenders: ['Male'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: ['cunning_qun', 'strength_intimidation'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'qunlat'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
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
    id: 'free_marcher_burgher',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_evaluation',
      'communication_bargaining',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'seheron_convert',
    availableRaces: ['human', 'elf'],
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['cunning_qun', 'willpower_self_discipline'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'qunlat'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      BackgroundLanguageBenefit(languageId: 'rivaini'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'escaped_tevinter_slave',
    availableRaces: ['elf'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: ['perception_hearing', 'strength_might'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue', 'mage'],
  ),

  CharacterBackground(
    id: 'city_elf',
    availableRaces: ['elf'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_stealth', 'perception_seeing'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'dalish_elf',
    availableRaces: ['elf'],
    backgroundBonusAttributeChooseOne: ['Willpower +1'],
    backgroundBonusFocusChooseOne: ['dexterity_bows', 'willpower_courage'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      BackgroundLanguageBenefit(languageId: 'elven'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_scholar',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'cunning_research',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_exile',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_persuasion',
      'cunning_cultural_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'fereldan_freeman',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'willpower_courage',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'circle_mage',
    availableRaces: ['human', 'elf'],
    backgroundBonusAttributeChooseOne: ['Magic +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_arcane_lore',
      'cunning_historical_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      // TODO: Implement 'Language of your homeland' once homeland
      // selection and language resolution rules are defined.
      BackgroundLanguageBenefit(
        languageId: 'ancient_tevene',
        canSpeak: false,
        canRead: true,
      ),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'rivaini_merchant',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'communication_seduction',
      'dexterity_acrobatics',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'rivaini'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'fereldan_noble',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'cunning_military_lore',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_noble',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Communication +1'],
    backgroundBonusFocusChooseOne: [
      'communication_etiquette',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_commoner',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_brawling', 'willpower_faith'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'awakening_sea_reaver',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: [
      'dexterity_acrobatics',
      'perception_seeing',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      BackgroundLanguageBenefit(languageId: 'antivan'),
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'rivaini'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'chasind_wildling',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Dexterity +1'],
    backgroundBonusFocusChooseOne: ['dexterity_stealth', 'strength_climbing'],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'ander_survivor',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Constitution +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'strength_climbing',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'ander'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'tal_vashoth',
    availableRaces: ['qunari'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'strength_intimidation',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'qunlat'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue', 'mage'],
    backgroundBonusResistance: [
      BackgroundResistance(
        type: 'Magic',
        bonus: -1,
        description: 'Ability tests to resist spells and other magical effects, including powers of magic items.',
      ),
    ],
  ),

  CharacterBackground(
    id: 'tevinter_altus',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Magic +1'],
    backgroundBonusFocusChooseOne: [
      'communication_leadership',
      'cunning_arcane_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'tevinter_laetan',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Cunning +1'],
    backgroundBonusFocusChooseOne: [
      'communication_deception',
      'cunning_arcane_lore',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'tevinter_soporati',
    availableRaces: ['human'],
    backgroundBonusAttributeChooseOne: ['Strength +1'],
    backgroundBonusFocusChooseOne: [
      'constitution_stamina',
      'dexterity_brawling',
    ],
    backgroundBonusLanguageChooseAll: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),
];
