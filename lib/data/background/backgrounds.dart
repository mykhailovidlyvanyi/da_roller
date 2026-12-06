//lib/data/background/backgrounds.dart

import 'package:da_roller/data/genders.dart';
import 'package:da_roller/models/character/character_background.dart';
import 'package:da_roller/models/character/background_language_benefit.dart';
import 'package:da_roller/models/character/background_resistance.dart';
import 'package:da_roller/models/character/home_county.dart';

const List<HomeCounty> _humanHomeCounties = [
  HomeCounty.antiva,
  HomeCounty.tevinterImperium,
  HomeCounty.anderfels,
  HomeCounty.rivain,
  HomeCounty.orlesianEmpire,
  HomeCounty.ferelden,
  HomeCounty.nevarra,
  HomeCounty.freeMarchesKirkwall,
  HomeCounty.freeMarchesStarkhaven,
  HomeCounty.freeMarchesTantervale,
  HomeCounty.freeMarchesWycome,
  HomeCounty.freeMarchesOstwick,
  HomeCounty.freeMarchesAnsburg,
  HomeCounty.freeMarchesMarkham,
  HomeCounty.freeMarchesHasmal,
  HomeCounty.freeMarchesHercinia,
  HomeCounty.freeMarchesKaiten,
];

const List<HomeCounty> _elfHomeCounties = [
  HomeCounty.antiva,
  HomeCounty.tevinterImperium,
  HomeCounty.anderfels,
  HomeCounty.rivain,
  HomeCounty.dales,
  HomeCounty.orlesianEmpire,
  HomeCounty.ferelden,
  HomeCounty.nevarra,
  HomeCounty.freeMarchesKirkwall,
  HomeCounty.freeMarchesStarkhaven,
  HomeCounty.freeMarchesTantervale,
  HomeCounty.freeMarchesWycome,
  HomeCounty.freeMarchesOstwick,
  HomeCounty.freeMarchesAnsburg,
  HomeCounty.freeMarchesMarkham,
  HomeCounty.freeMarchesHasmal,
  HomeCounty.freeMarchesHercinia,
  HomeCounty.freeMarchesKaiten,
];

const List<HomeCounty> _freeMarchesHomeCounties = [
  HomeCounty.freeMarchesKirkwall,
  HomeCounty.freeMarchesStarkhaven,
  HomeCounty.freeMarchesTantervale,
  HomeCounty.freeMarchesWycome,
  HomeCounty.freeMarchesOstwick,
  HomeCounty.freeMarchesAnsburg,
  HomeCounty.freeMarchesMarkham,
  HomeCounty.freeMarchesHasmal,
  HomeCounty.freeMarchesHercinia,
  HomeCounty.freeMarchesKaiten,
];

const List<HomeCounty> _orlesianScholarHomeCounties = [
  HomeCounty.ferelden,
  HomeCounty.orlesianEmpire,
  HomeCounty.nevarra,
  HomeCounty.antiva,
  HomeCounty.rivain,
  HomeCounty.tevinterImperium,
  HomeCounty.anderfels,
  HomeCounty.freeMarchesTantervale,
  HomeCounty.freeMarchesWycome,
  HomeCounty.freeMarchesOstwick,
  HomeCounty.freeMarchesAnsburg,
  HomeCounty.freeMarchesMarkham,
  HomeCounty.freeMarchesHasmal,
  HomeCounty.freeMarchesHercinia,
  HomeCounty.freeMarchesKaiten,
];

const List<CharacterBackground> backgrounds = [
  CharacterBackground(
    id: 'surface_dwarf',
    availableRaces: ['dwarf'],
    availableHomeCounties: [
      HomeCounty.orzammar,
      HomeCounty.antiva,
      HomeCounty.tevinterImperium,
      HomeCounty.anderfels,
      HomeCounty.rivain,
      HomeCounty.orlesianEmpire,
      HomeCounty.parVollen,
      HomeCounty.seheron,
      HomeCounty.ferelden,
      HomeCounty.nevarra,
      ..._freeMarchesHomeCounties,
    ],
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
    availableHomeCounties: [HomeCounty.orzammar],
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
    availableHomeCounties: [HomeCounty.orzammar],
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
    availableHomeCounties: [HomeCounty.orzammar],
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
    availableHomeCounties: [HomeCounty.antiva],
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
    raceSpecificAvailableHomeCounties: {
      'human': _humanHomeCounties,
      'elf': _elfHomeCounties,
    },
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
    availableHomeCounties: [HomeCounty.ferelden],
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
    availableHomeCounties: [HomeCounty.ferelden],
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
    availableHomeCounties: [HomeCounty.nevarra],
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
    availableGenders: [maleGenderId],
    availableHomeCounties: [HomeCounty.parVollen, HomeCounty.seheron],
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
    availableHomeCounties: _freeMarchesHomeCounties,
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
    availableHomeCounties: [HomeCounty.seheron],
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
    availableHomeCounties: [HomeCounty.tevinterImperium],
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
    availableHomeCounties: _elfHomeCounties,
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
    availableHomeCounties: [HomeCounty.dales],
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
    availableHomeCounties: _orlesianScholarHomeCounties,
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
    availableHomeCounties: [HomeCounty.orlesianEmpire],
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
    availableHomeCounties: [HomeCounty.ferelden],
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
    raceSpecificAvailableHomeCounties: {
      'human': _humanHomeCounties,
      'elf': _elfHomeCounties,
    },
    backgroundBonusAttribute: ['Magic +1'],
    backgroundBonusFocus: ['cunning_arcane_lore', 'cunning_historical_lore'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
      BackgroundLanguageBenefit(languageId: 'ancient_tevene'),
    ],
    backgroundClassChooseOne: ['mage'],
  ),

  CharacterBackground(
    id: 'rivaini_merchant',
    availableRaces: ['human'],
    availableHomeCounties: [HomeCounty.rivain],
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
    availableHomeCounties: [HomeCounty.ferelden],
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
    availableHomeCounties: [HomeCounty.orlesianEmpire],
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
    availableHomeCounties: [HomeCounty.orlesianEmpire],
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
    availableHomeCounties: [
      HomeCounty.antiva,
      HomeCounty.orlesianEmpire,
      HomeCounty.rivain,
    ],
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
    availableHomeCounties: [HomeCounty.ferelden],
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
    availableHomeCounties: [HomeCounty.anderfels],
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
    availableHomeCounties: [
      HomeCounty.antiva,
      HomeCounty.tevinterImperium,
      HomeCounty.anderfels,
      HomeCounty.rivain,
      HomeCounty.orlesianEmpire,
      HomeCounty.parVollen,
      HomeCounty.seheron,
      HomeCounty.ferelden,
      HomeCounty.nevarra,
      HomeCounty.freeMarchesKirkwall,
      HomeCounty.freeMarchesStarkhaven,
      HomeCounty.freeMarchesTantervale,
      HomeCounty.freeMarchesWycome,
      HomeCounty.freeMarchesOstwick,
      HomeCounty.freeMarchesAnsburg,
      HomeCounty.freeMarchesMarkham,
      HomeCounty.freeMarchesHasmal,
      HomeCounty.freeMarchesHercinia,
      HomeCounty.freeMarchesKaiten,
    ],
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
    availableHomeCounties: [HomeCounty.tevinterImperium],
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
    availableHomeCounties: [HomeCounty.tevinterImperium],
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
    availableHomeCounties: [HomeCounty.tevinterImperium],
    backgroundBonusAttribute: ['Strength +1'],
    backgroundBonusFocus: ['constitution_stamina', 'dexterity_brawling'],
    backgroundBonusLanguage: [
      BackgroundLanguageBenefit(languageId: 'tevinter'),
      BackgroundLanguageBenefit(languageId: 'trade_tongue'),
    ],
    backgroundClassChooseOne: ['warrior', 'rogue'],
  ),
];
