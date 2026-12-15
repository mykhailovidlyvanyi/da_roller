//test/helpers/npcs.dart

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';

// A made-up NPC, Warden: catalog Longsword and Light Plate Armour,
// talents of the catalog, a custom spell and Speed set by hand.
Npc sampleNpc({bool isSaved = true}) {
  final longsword = EquipmentCatalog.meleeWeapons.firstWhere(
    (weapon) => weapon.catalogId == 'longsword',
  );
  final lightPlate = EquipmentCatalog.armors.firstWhere(
    (armor) => armor.catalogId == 'light_plate_armour',
  );

  var npc = Npc(
    isSaved: isSaved,
    description: 'Old keeper of the gate.',
    favoredStunts: 'Lightning Attack, Skirmish.',
    powers: [NpcPower(name: 'Stone Skin', description: 'Once per encounter.')],
    customSpells: const [
      Spell(
        id: 'custom_ember_lash',
        customName: 'Ember Lash',
        customDescription: 'A whip of fire.',
        school: SpellSchool.spirit,
        type: SpellType.attack,
        manaCost: 0,
        castingTime: SpellCastingTime.majorAction,
        targetNumber: 10,
        roll: SpellRoll.damage(1, isPenetrating: true),
      ),
    ],
    speedOverride: 14,
  ).withName('Warden');

  const attributes = {
    'communication': 2,
    'constitution': 4,
    'cunning': 3,
    'dexterity': 4,
    'magic': 6,
    'perception': 5,
    'strength': 5,
    'willpower': 7,
  };
  attributes.forEach((id, value) => npc = npc.withAttribute(id, value));

  for (final focus in [
    'cunning_historical_lore',
    'dexterity_brawling',
    'strength_heavy_blades',
    'willpower_morale',
  ]) {
    npc = npc.withFocus(focus);
  }

  npc = npc
      .withWeaponGroup(WeaponGroup.heavyBlades, selected: true)
      .withWeaponGroup(WeaponGroup.brawling, selected: true)
      .withTalent('single_weapon_style', TalentLevel.master)
      .withHealthAndMana(maxHealth: 60, maxMana: 20);

  return npc.copyWith(
    character: npc.character.copyWith(
      inventory: CharacterInventory(
        meleeWeapons: [longsword],
        armors: [lightPlate],
      ),
      equipment: CharacterEquipment(
        equippedMeleeWeaponId: longsword.id,
        equippedArmorId: lightPlate.id,
      ),
    ),
  );
}
