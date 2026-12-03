//lib/data/background/backgrounds.dart

import 'package:da_roller/models/character/character_background.dart';

import 'package:da_roller/models/character/background_language_benefit.dart';
import 'package:da_roller/models/character/background_resistance.dart';

const List<CharacterBackground> backgrounds = [
  CharacterBackground(
    id: 'surface_dwarf',
    availableRaces: ['dwarf'],
    backgroundBonusAttribute: ['Constitution +1'],
    backgroundBonusFocus: ['constitution_stamina', 'communication_bargaining'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'dwarven'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'high_born_dwarf',
    availableRaces: ['dwarf'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: [
      'dexterity_crafting',
      'strength_intimidation',
      'strength_might',
    ],
    backgroundBonusLanguage: [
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
    backgroundBonusAttribute: ['Communication +1'],
    backgroundBonusFocus: ['communication_persuasion', 'constitution_stamina'],
    backgroundBonusLanguage: [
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
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['communication_deception', 'dexterity_legerdemain'],
    backgroundBonusLanguage: [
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
    backgroundBonusAttribute: ['Communication +1'],
    backgroundBonusFocus: ['communication_bargaining', 'cunning_navigation'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'antivan'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'apostate',
    availableRaces: ['human', 'elf'],
    backgroundBonusAttribute: ['Willpower +1'],
    backgroundBonusFocus: ['cunning_natural_lore', 'willpower_self_discipline'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'fereldan_artisan',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['dexterity_crafting', 'cunning_religious_lore'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'avvar',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: [
      'communication_animal_handling',
      'strength_climbing',
    ],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'nevarran_adventurer',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Willpower +1'],
    backgroundBonusFocus: ['strength_might', 'willpower_courage'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'beresaad_qunari',
    availableRaces: ['qunari'],
    availableGenders: ['Male'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: ['cunning_qun', 'strength_intimidation'],
    backgroundBonusLanguage: [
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
    backgroundBonusAttribute: ['Cunning +1'],
    backgroundBonusFocus: ['cunning_evaluation', 'communication_bargaining'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'seheron_convert',
    availableRaces: ['human', 'elf'],
    backgroundBonusAttribute: ['Willpower +1'],
    backgroundBonusFocus: ['cunning_qun', 'willpower_self_discipline'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'qunlat'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      BackgroundLanguageBenefit(languageId: 'rivaini'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'escaped_tevinter_slave',
    availableRaces: ['elf'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: ['perception_hearing', 'strength_might'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue', 'mage'],
  ),

  CharacterBackground(
    id: 'city_elf',
    availableRaces: ['elf'],
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['dexterity_stealth', 'perception_seeing'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'dalish_elf',
    availableRaces: ['elf'],
    backgroundBonusAttribute: ['Willpower +1'],
    backgroundBonusFocus: ['dexterity_bows', 'willpower_courage'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      BackgroundLanguageBenefit(languageId: 'elven'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_scholar',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Cunning +1'],
    backgroundBonusFocus: ['communication_persuasion', 'cunning_research'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_exile',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Communication +1'],
    backgroundBonusFocus: ['communication_persuasion', 'cunning_cultural_lore'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'fereldan_freeman',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Constitution +1'],
    backgroundBonusFocus: ['constitution_stamina', 'willpower_courage'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'circle_mage',
    availableRaces: ['human', 'elf'],
    backgroundBonusAttribute: ['Magic +1'],
    backgroundBonusFocus: ['cunning_arcane_lore', 'cunning_historical_lore'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      // TODO: Implement 'Language of your homeland' once homeland
      // selection and language resolution rules are defined.
      BackgroundLanguageBenefit(languageId: 'ancient_tevene'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'rivaini_merchant',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['communication_seduction', 'dexterity_acrobatics'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'rivaini'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'fereldan_noble',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: ['cunning_military_lore', 'strength_intimidation'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_noble',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Communication +1'],
    backgroundBonusFocus: ['communication_etiquette', 'strength_intimidation'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'orlesian_commoner',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['dexterity_brawling', 'willpower_faith'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'orlesian'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'awakening_sea_reaver',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['dexterity_acrobatics', 'perception_seeing'],
    backgroundBonusLanguage: [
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
    backgroundBonusAttribute: ['Dexterity +1'],
    backgroundBonusFocus: ['dexterity_stealth', 'strength_climbing'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'ander_survivor',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Constitution +1'],
    backgroundBonusFocus: ['constitution_stamina', 'strength_climbing'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'ander'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),

  CharacterBackground(
    id: 'tal_vashoth',
    availableRaces: ['qunari'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: ['constitution_stamina', 'strength_intimidation'],
    backgroundBonusLanguage: [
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
    backgroundBonusAttribute: ['Magic +1'],
    backgroundBonusFocus: ['communication_leadership', 'cunning_arcane_lore'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'tevinter_laetan',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Cunning +1'],
    backgroundBonusFocus: ['communication_deception', 'cunning_arcane_lore'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'tevinter_soporati',
    availableRaces: ['human'],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: ['constitution_stamina', 'dexterity_brawling'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),
];
