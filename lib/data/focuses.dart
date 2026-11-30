//lib/data/focuses.dart

import 'package:da_roller/models/character/character_focus.dart';

const List<CharacterFocus> focuses = [
  // Communication
  CharacterFocus(
    id: 'communication_animal_handling',
    name: 'Animal Handling',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_bargaining',
    name: 'Bargaining',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_deception',
    name: 'Deception',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_disguise',
    name: 'Disguise',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_etiquette',
    name: 'Etiquette',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_gambling',
    name: 'Gambling',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_investigation',
    name: 'Investigation',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_leadership',
    name: 'Leadership',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_performance',
    name: 'Performance',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_persuasion',
    name: 'Persuasion',
    attribute: 'Communication',
  ),
  CharacterFocus(
    id: 'communication_seduction',
    name: 'Seduction',
    attribute: 'Communication',
  ),

  // Constitution
  CharacterFocus(
    id: 'constitution_drinking',
    name: 'Drinking',
    attribute: 'Constitution',
  ),
  CharacterFocus(
    id: 'constitution_rowing',
    name: 'Rowing',
    attribute: 'Constitution',
  ),
  CharacterFocus(
    id: 'constitution_running',
    name: 'Running',
    attribute: 'Constitution',
  ),
  CharacterFocus(
    id: 'constitution_stamina',
    name: 'Stamina',
    attribute: 'Constitution',
  ),
  CharacterFocus(
    id: 'constitution_swimming',
    name: 'Swimming',
    attribute: 'Constitution',
  ),

  // Cunning
  CharacterFocus(
    id: 'cunning_arcane_lore',
    name: 'Arcane Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(id: 'cunning_brewing', name: 'Brewing', attribute: 'Cunning'),
  CharacterFocus(
    id: 'cunning_cartography',
    name: 'Cartography',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_cryptography',
    name: 'Cryptography',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_cultural_lore',
    name: 'Cultural Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_enchantment',
    name: 'Enchantment',
    attribute: 'Cunning',
    requiredRaces: ['Dwarf'],
    requiresTranquil: true,
  ),
  CharacterFocus(
    id: 'cunning_engineering',
    name: 'Engineering',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_evaluation',
    name: 'Evaluation',
    attribute: 'Cunning',
  ),
  CharacterFocus(id: 'cunning_healing', name: 'Healing', attribute: 'Cunning'),
  CharacterFocus(
    id: 'cunning_heraldry',
    name: 'Heraldry',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_historical_lore',
    name: 'Historical Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_military_lore',
    name: 'Military Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_musical_lore',
    name: 'Musical Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_natural_lore',
    name: 'Natural Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_navigation',
    name: 'Navigation',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_poison_lore',
    name: 'Poison Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(id: 'cunning_qun', name: 'Qun', attribute: 'Cunning'),
  CharacterFocus(
    id: 'cunning_research',
    name: 'Research',
    attribute: 'Cunning',
  ),
  CharacterFocus(
    id: 'cunning_religious_lore',
    name: 'Religious Lore',
    attribute: 'Cunning',
  ),
  CharacterFocus(id: 'cunning_writing', name: 'Writing', attribute: 'Cunning'),

  // Dexterity
  CharacterFocus(
    id: 'dexterity_acrobatics',
    name: 'Acrobatics',
    attribute: 'Dexterity',
  ),
  CharacterFocus(id: 'dexterity_bows', name: 'Bows', attribute: 'Dexterity'),
  CharacterFocus(
    id: 'dexterity_brawling',
    name: 'Brawling',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_calligraphy',
    name: 'Calligraphy',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_crafting',
    name: 'Crafting',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_dueling',
    name: 'Dueling',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_grenades',
    name: 'Grenades',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_initiative',
    name: 'Initiative',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_legerdemain',
    name: 'Legerdemain',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_light_blades',
    name: 'Light Blades',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_lock_picking',
    name: 'Lock Picking',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_riding',
    name: 'Riding',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_staves',
    name: 'Staves',
    attribute: 'Dexterity',
  ),
  CharacterFocus(
    id: 'dexterity_stealth',
    name: 'Stealth',
    attribute: 'Dexterity',
  ),
  CharacterFocus(id: 'dexterity_traps', name: 'Traps', attribute: 'Dexterity'),

  // Magic
  CharacterFocus(
    id: 'magic_arcane_lance',
    name: 'Arcane Lance',
    attribute: 'Magic',
  ),
  CharacterFocus(id: 'magic_blood', name: 'Blood', attribute: 'Magic'),
  CharacterFocus(id: 'magic_creation', name: 'Creation', attribute: 'Magic'),
  CharacterFocus(id: 'magic_entropy', name: 'Entropy', attribute: 'Magic'),
  CharacterFocus(id: 'magic_primal', name: 'Primal', attribute: 'Magic'),
  CharacterFocus(id: 'magic_spirit', name: 'Spirit', attribute: 'Magic'),

  // Perception
  CharacterFocus(
    id: 'perception_detect_darkspawn',
    name: 'Detect Darkspawn',
    attribute: 'Perception',
    requiresGreyWarden: true,
  ),
  CharacterFocus(
    id: 'perception_empathy',
    name: 'Empathy',
    attribute: 'Perception',
  ),
  CharacterFocus(
    id: 'perception_hearing',
    name: 'Hearing',
    attribute: 'Perception',
  ),
  CharacterFocus(
    id: 'perception_searching',
    name: 'Searching',
    attribute: 'Perception',
  ),
  CharacterFocus(
    id: 'perception_seeing',
    name: 'Seeing',
    attribute: 'Perception',
  ),
  CharacterFocus(
    id: 'perception_smelling',
    name: 'Smelling',
    attribute: 'Perception',
  ),
  CharacterFocus(
    id: 'perception_tracking',
    name: 'Tracking',
    attribute: 'Perception',
  ),

  // Strength
  CharacterFocus(id: 'strength_axes', name: 'Axes', attribute: 'Strength'),
  CharacterFocus(
    id: 'strength_bludgeons',
    name: 'Bludgeons',
    attribute: 'Strength',
  ),
  CharacterFocus(
    id: 'strength_climbing',
    name: 'Climbing',
    attribute: 'Strength',
  ),
  CharacterFocus(
    id: 'strength_driving',
    name: 'Driving',
    attribute: 'Strength',
  ),
  CharacterFocus(
    id: 'strength_heavy_blades',
    name: 'Heavy Blades',
    attribute: 'Strength',
  ),
  CharacterFocus(
    id: 'strength_intimidation',
    name: 'Intimidation',
    attribute: 'Strength',
  ),
  CharacterFocus(
    id: 'strength_jumping',
    name: 'Jumping',
    attribute: 'Strength',
  ),
  CharacterFocus(id: 'strength_lances', name: 'Lances', attribute: 'Strength'),
  CharacterFocus(id: 'strength_might', name: 'Might', attribute: 'Strength'),
  CharacterFocus(
    id: 'strength_polearms',
    name: 'Polearms',
    attribute: 'Strength',
  ),
  CharacterFocus(
    id: 'strength_smithing',
    name: 'Smithing',
    attribute: 'Strength',
  ),
  CharacterFocus(id: 'strength_spears', name: 'Spears', attribute: 'Strength'),

  // Willpower
  CharacterFocus(
    id: 'willpower_courage',
    name: 'Courage',
    attribute: 'Willpower',
  ),
  CharacterFocus(id: 'willpower_faith', name: 'Faith', attribute: 'Willpower'),
  CharacterFocus(
    id: 'willpower_morale',
    name: 'Morale',
    attribute: 'Willpower',
  ),
  CharacterFocus(
    id: 'willpower_self_discipline',
    name: 'Self-Discipline',
    attribute: 'Willpower',
  ),
];
