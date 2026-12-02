//lib/data/focuses.dart

import 'package:da_roller/models/character/character_focus.dart';

const List<CharacterFocus> focuses = [
  // Communication
  CharacterFocus(
    id: 'communication_animal_handling',
    attribute: 'Communication',
  ),
  CharacterFocus(id: 'communication_bargaining', attribute: 'Communication'),
  CharacterFocus(id: 'communication_deception', attribute: 'Communication'),
  CharacterFocus(id: 'communication_disguise', attribute: 'Communication'),
  CharacterFocus(id: 'communication_etiquette', attribute: 'Communication'),
  CharacterFocus(id: 'communication_gambling', attribute: 'Communication'),
  CharacterFocus(id: 'communication_investigation', attribute: 'Communication'),
  CharacterFocus(id: 'communication_leadership', attribute: 'Communication'),
  CharacterFocus(id: 'communication_performance', attribute: 'Communication'),
  CharacterFocus(id: 'communication_persuasion', attribute: 'Communication'),
  CharacterFocus(id: 'communication_seduction', attribute: 'Communication'),

  // Constitution
  CharacterFocus(id: 'constitution_drinking', attribute: 'Constitution'),
  CharacterFocus(id: 'constitution_rowing', attribute: 'Constitution'),
  CharacterFocus(id: 'constitution_running', attribute: 'Constitution'),
  CharacterFocus(id: 'constitution_stamina', attribute: 'Constitution'),
  CharacterFocus(id: 'constitution_swimming', attribute: 'Constitution'),

  // Cunning
  CharacterFocus(id: 'cunning_arcane_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_brewing', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_cartography', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_cryptography', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_cultural_lore', attribute: 'Cunning'),
  CharacterFocus(
    id: 'cunning_enchantment',
    attribute: 'Cunning',
    requiredRaces: ['dwarf'],
    requiresTranquil: true,
  ),
  CharacterFocus(id: 'cunning_engineering', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_evaluation', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_healing', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_heraldry', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_historical_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_military_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_musical_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_natural_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_navigation', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_poison_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_qun', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_research', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_religious_lore', attribute: 'Cunning'),
  CharacterFocus(id: 'cunning_writing', attribute: 'Cunning'),

  // Dexterity
  CharacterFocus(id: 'dexterity_acrobatics', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_bows', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_brawling', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_calligraphy', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_crafting', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_dueling', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_grenades', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_initiative', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_legerdemain', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_light_blades', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_lock_picking', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_riding', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_staves', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_stealth', attribute: 'Dexterity'),
  CharacterFocus(id: 'dexterity_traps', attribute: 'Dexterity'),

  // Magic
  CharacterFocus(id: 'magic_arcane_lance', attribute: 'Magic'),
  CharacterFocus(id: 'magic_blood', attribute: 'Magic'),
  CharacterFocus(id: 'magic_creation', attribute: 'Magic'),
  CharacterFocus(id: 'magic_entropy', attribute: 'Magic'),
  CharacterFocus(id: 'magic_primal', attribute: 'Magic'),
  CharacterFocus(id: 'magic_spirit', attribute: 'Magic'),

  // Perception
  CharacterFocus(
    id: 'perception_detect_darkspawn',
    attribute: 'Perception',
    requiresGreyWarden: true,
  ),
  CharacterFocus(id: 'perception_empathy', attribute: 'Perception'),
  CharacterFocus(id: 'perception_hearing', attribute: 'Perception'),
  CharacterFocus(id: 'perception_searching', attribute: 'Perception'),
  CharacterFocus(id: 'perception_seeing', attribute: 'Perception'),
  CharacterFocus(id: 'perception_smelling', attribute: 'Perception'),
  CharacterFocus(id: 'perception_tracking', attribute: 'Perception'),

  // Strength
  CharacterFocus(id: 'strength_axes', attribute: 'Strength'),
  CharacterFocus(id: 'strength_bludgeons', attribute: 'Strength'),
  CharacterFocus(id: 'strength_climbing', attribute: 'Strength'),
  CharacterFocus(id: 'strength_driving', attribute: 'Strength'),
  CharacterFocus(id: 'strength_heavy_blades', attribute: 'Strength'),
  CharacterFocus(id: 'strength_intimidation', attribute: 'Strength'),
  CharacterFocus(id: 'strength_jumping', attribute: 'Strength'),
  CharacterFocus(id: 'strength_lances', attribute: 'Strength'),
  CharacterFocus(id: 'strength_might', attribute: 'Strength'),
  CharacterFocus(id: 'strength_polearms', attribute: 'Strength'),
  CharacterFocus(id: 'strength_smithing', attribute: 'Strength'),
  CharacterFocus(id: 'strength_spears', attribute: 'Strength'),

  // Willpower
  CharacterFocus(id: 'willpower_courage', attribute: 'Willpower'),
  CharacterFocus(id: 'willpower_faith', attribute: 'Willpower'),
  CharacterFocus(id: 'willpower_morale', attribute: 'Willpower'),
  CharacterFocus(id: 'willpower_self_discipline', attribute: 'Willpower'),
];
