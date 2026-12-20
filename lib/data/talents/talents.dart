//lib/data/talents/talents.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/talents/talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/talents/talent_prerequisite.dart';

const _warrior = 'warrior';
const _rogue = 'rogue';
const _mage = 'mage';

const _allClasses = [_warrior, _rogue, _mage];

TalentPrerequisite _and(List<TalentPrerequisite> conditions) {
  return TalentPrerequisiteGroup(
    operator: TalentPrerequisiteOperator.and,
    conditions: conditions,
  );
}

TalentPrerequisite _or(List<TalentPrerequisite> conditions) {
  return TalentPrerequisiteGroup(
    operator: TalentPrerequisiteOperator.or,
    conditions: conditions,
  );
}

TalentPrerequisite _attribute(String id, int minimumValue) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.attribute,
    id: id,
    comparison: TalentComparison.greaterThanOrEqual,
    value: minimumValue,
  );
}

TalentPrerequisite _focus(String id) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.focus,
    id: id,
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _race(String id) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.race,
    id: id,
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _tranquil() {
  return const TalentPrerequisiteCondition(
    type: TalentConditionType.characterProperty,
    id: 'isTranquil',
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _weaponGroup(WeaponGroup group) {
  return TalentPrerequisiteCondition(
    type: TalentConditionType.weaponGroup,
    id: group.name,
    comparison: TalentComparison.equals,
    value: true,
  );
}

TalentPrerequisite _trainedInAnyWeaponGroup(List<WeaponGroup> groups) {
  return _or(groups.map(_weaponGroup).toList());
}

Talent _talent({
  required String id,
  required List<String> classIds,
  TalentPrerequisite? prerequisites,
  Set<TalentLevel> implementedLevels = const {},
}) {
  return Talent(
    id: id,
    nameId: 'talent.$id.name',
    classIds: classIds,
    prerequisites: prerequisites,
    implementedLevels: implementedLevels,
  );
}

// implementedLevels lists the ranks the code applies in full. The chips mark
// the others with "!", also the ones applied only in part:
// - Polearm Style Master: mounted attackers keep their +1.
// - Archery Style Master: a crossbow does not ask for Rapid Reload.
// - Mounted Combat Style Expert: no full Speed with an attack.
// - Linguistics Expert and Master: only the new languages are given.
final List<Talent> talentData = [
  // Scouting
  _talent(
    id: 'scouting',
    classIds: [_rogue],
    implementedLevels: {...TalentLevel.values},
    prerequisites: _attribute('DEXTERITY', 2),
  ),

  // Surgery
  _talent(
    id: 'surgery',
    classIds: _allClasses,
    implementedLevels: {...TalentLevel.values},
    prerequisites: _focus('cunning_healing'),
  ),

  // Command
  _talent(
    id: 'command',
    classIds: [_warrior, _mage],
    prerequisites: _attribute('COMMUNICATION', 2),
  ),

  // TODO: Master lets the player choose two lore focuses to reroll
  // failed tests with. Keep the choice and show it on the sheet.
  // Lore (id stays 'knowledge' so saved characters keep loading)
  _talent(
    id: 'knowledge',
    classIds: _allClasses,
    implementedLevels: {TalentLevel.novice},
    prerequisites: _attribute('CUNNING', 2),
  ),

  // Contacts
  _talent(
    id: 'contacts',
    classIds: _allClasses,
    implementedLevels: {TalentLevel.novice},
    prerequisites: _attribute('COMMUNICATION', 1),
  ),

  // Rune Crafting
  _talent(
    id: 'rune_crafting',
    classIds: _allClasses,
    prerequisites: _and([
      _or([_race('dwarf'), _tranquil()]),
      _attribute('CUNNING', 3),
      _focus('cunning_enchantment'),
    ]),
  ),

  // Two-Handed Style
  _talent(
    id: 'two_handed_style',
    classIds: [_warrior],
    implementedLevels: {...TalentLevel.values},
    prerequisites: _and([
      _attribute('STRENGTH', 3),
      _trainedInAnyWeaponGroup([
        WeaponGroup.bludgeoningWeapons,
        WeaponGroup.heavyBlades,
        WeaponGroup.spears,
        WeaponGroup.axes,
      ]),
    ]),
  ),

  // Dual Weapon Style
  _talent(
    id: 'dual_weapon_style',
    classIds: [_warrior, _rogue],
    implementedLevels: {...TalentLevel.values},
    prerequisites: _attribute('DEXTERITY', 2),
  ),

  // Polearm Style
  _talent(
    id: 'polearm_style',
    classIds: [_warrior],
    prerequisites: _trainedInAnyWeaponGroup([
      WeaponGroup.polearms,
      WeaponGroup.spears,
    ]),
  ),

  // Weapon and Shield Style
  _talent(
    id: 'weapon_and_shield_style',
    classIds: [_warrior],
    implementedLevels: {...TalentLevel.values},
    prerequisites: _attribute('STRENGTH', 2),
  ),

  // Single Weapon Style
  _talent(
    id: 'single_weapon_style',
    classIds: [_warrior, _rogue],
    implementedLevels: {TalentLevel.novice, TalentLevel.expert},
    prerequisites: _attribute('PERCEPTION', 2),
  ),

  // Archery Style
  _talent(
    id: 'archery_style',
    classIds: [_warrior, _rogue],
    implementedLevels: {TalentLevel.novice, TalentLevel.expert},
    prerequisites: _weaponGroup(WeaponGroup.bows),
  ),

  // Thrown Weapon Style
  _talent(
    id: 'thrown_weapon_style',
    classIds: [_warrior, _rogue],
    implementedLevels: {TalentLevel.novice, TalentLevel.expert},
    prerequisites: _trainedInAnyWeaponGroup([
      WeaponGroup.lightBlades,
      WeaponGroup.spears,
      WeaponGroup.axes,
    ]),
  ),

  // Mounted Combat Style
  _talent(
    id: 'mounted_combat_style',
    classIds: [_warrior],
    prerequisites: _focus('dexterity_riding'),
  ),

  // Unarmed Style
  _talent(
    id: 'unarmed_style',
    classIds: _allClasses,
    implementedLevels: {TalentLevel.novice, TalentLevel.expert},
    prerequisites: _weaponGroup(WeaponGroup.brawling),
  ),

  // Trap-Making
  _talent(
    id: 'trap_making',
    classIds: _allClasses,
    prerequisites: _focus('dexterity_crafting'),
  ),

  // TODO: Every rank lets the player choose recipes known by heart: two
  // basic poisons (Novice), one intermediate poison or grenade (Expert),
  // one advanced poison (Master). Keep the choices and show them on the
  // sheet.
  // Poison-Making
  _talent(
    id: 'poison_making',
    classIds: _allClasses,
    prerequisites: _focus('cunning_poison_lore'),
  ),

  // TODO: Expert lets the player choose Gambling or Seduction to reroll
  // failed tests with. Keep the choice and show it on the sheet.
  // Carousing
  _talent(
    id: 'carousing',
    classIds: _allClasses,
    prerequisites: _and([
      _attribute('COMMUNICATION', 1),
      _attribute('CONSTITUTION', 1),
    ]),
  ),

  // Thievery
  _talent(
    id: 'thievery',
    classIds: [_rogue],
    implementedLevels: {...TalentLevel.values},
    prerequisites: _attribute('DEXTERITY', 3),
  ),

  // Riding
  _talent(
    id: 'riding',
    classIds: _allClasses,
    implementedLevels: {TalentLevel.novice, TalentLevel.master},
    prerequisites: _focus('dexterity_riding'),
  ),

  // TODO: Novice lets the player choose Etiquette, Deception or Seduction
  // to reroll failed tests with. Keep the choice and show it on the sheet.
  // Intrigue
  _talent(
    id: 'intrigue',
    classIds: _allClasses,
    prerequisites: _attribute('COMMUNICATION', 2),
  ),

  // Linguistics
  _talent(
    id: 'linguistics',
    classIds: _allClasses,
    implementedLevels: {TalentLevel.novice},
  ),

  // TODO: Expert and Master give a new Creation spell. Let the player
  // choose it when gaining the rank and add it to the grimoire.
  // Creation Magic
  _talent(
    id: 'creation_magic',
    classIds: [_mage],
    implementedLevels: {TalentLevel.novice},
    prerequisites: _focus('magic_creation'),
  ),

  // TODO: Expert and Master give a new Entropy spell. Let the player
  // choose it when gaining the rank and add it to the grimoire.
  // Entropy Magic
  _talent(
    id: 'entropy_magic',
    classIds: [_mage],
    prerequisites: _focus('magic_entropy'),
  ),

  // TODO: Expert and Master give a new Spirit spell. Let the player
  // choose it when gaining the rank and add it to the grimoire.
  // Spirit Magic
  _talent(
    id: 'spirit_magic',
    classIds: [_mage],
    implementedLevels: {TalentLevel.novice},
    prerequisites: _focus('magic_spirit'),
  ),

  // TODO: Expert and Master give a new Primal spell. Let the player
  // choose it when gaining the rank and add it to the grimoire.
  // Primal Magic
  _talent(
    id: 'primal_magic',
    classIds: [_mage],
    implementedLevels: {TalentLevel.novice},
    prerequisites: _focus('magic_primal'),
  ),

  // Music
  _talent(
    id: 'music',
    classIds: _allClasses,
    prerequisites: _or([
      _focus('cunning_musical_lore'),
      _focus('communication_performance'),
    ]),
  ),

  // TODO: Novice lets the player choose Empathy or Seeing to reroll failed
  // tests with. Keep the choice and show it on the sheet.
  // Observation
  _talent(
    id: 'observation',
    classIds: _allClasses,
    prerequisites: _attribute('PERCEPTION', 3),
  ),

  // Oratory
  _talent(
    id: 'oratory',
    classIds: _allClasses,
    implementedLevels: {TalentLevel.novice},
    prerequisites: _focus('communication_persuasion'),
  ),

  // Quick Reflexes
  _talent(
    id: 'quick_reflexes',
    classIds: _allClasses,
    implementedLevels: {...TalentLevel.values},
    prerequisites: _attribute('DEXTERITY', 2),
  ),

  // Armor Training
  _talent(
    id: 'armor_training',
    classIds: [_warrior],
    implementedLevels: {...TalentLevel.values},
  ),

  // Animal Training
  _talent(id: 'animal_training', classIds: _allClasses),
];
