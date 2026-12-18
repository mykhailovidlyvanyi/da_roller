//lib/services/armor_penalty_service.dart

import 'dart:math';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/class_level_power_service.dart';

// What the equipped armour does to a character.
//
// The armour penalty always lowers Speed. Without the training for the
// armour it also lowers Dexterity: its tests, attacks and Defence. Armor
// Training Novice covers leather and mail, Expert also plate. Rogue Armor
// lets a rogue wear leather without any penalty.
class ArmorPenaltyService {
  ArmorPenaltyService._();

  static const String armorTrainingId = 'armor_training';
  static const String rogueArmorPowerId = 'rogue_armor';

  /// Armor Rating of the equipped armour, or 0 without armour.
  static int armorRating(Character character) {
    return character.equippedArmor?.armorRating ?? 0;
  }

  /// Armor Rating that protects against penetrating damage: half the
  /// rating with its custom value, rounded down, with Armor Training
  /// Master, otherwise 0.
  static int penetratingArmorRating(Character character) {
    final hasMaster = character.talents.any(
      (talent) =>
          talent.talentId == armorTrainingId &&
          talent.level == TalentLevel.master,
    );

    if (!hasMaster) return 0;

    final rating =
        armorRating(character) +
        character.combat.customValue(CombatStat.armorRating);
    return max(0, rating) ~/ 2;
  }

  /// Penalty to Speed from the equipped armour, never below 0.
  static int speedPenalty(Character character) {
    final armor = character.equippedArmor;
    if (armor == null || _isFreeForRogue(character, armor)) return 0;

    return armor.penalty;
  }

  /// Penalty to Dexterity from the equipped armour: 0 when the character
  /// is trained for it.
  static int dexterityPenalty(Character character) {
    final armor = character.equippedArmor;
    if (armor == null || _isFreeForRogue(character, armor)) return 0;
    if (isTrainedFor(armor, character.talents)) return 0;

    return armor.penalty;
  }

  /// Whether Armor Training covers [armor]: Novice for leather and mail,
  /// Expert for plate.
  static bool isTrainedFor(Armor armor, List<CharacterTalent> talents) {
    final needed = armor.type == ArmorType.plate
        ? TalentLevel.expert
        : TalentLevel.novice;

    return talents.any(
      (talent) =>
          talent.talentId == armorTrainingId &&
          talent.level.index >= needed.index,
    );
  }

  static bool _isFreeForRogue(Character character, Armor armor) {
    if (armor.type != ArmorType.leather) return false;

    return ClassLevelPowerService.sheetPowers(character)
        .any((power) => power.id == rogueArmorPowerId);
  }
}
