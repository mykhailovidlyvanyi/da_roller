//lib/services/class_stunt_service.dart

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/stunts/class_stunts.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/models/stunts/stunt_source.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/class_level_power_service.dart';

// A stunt of a class power and the power as its source.
typedef ClassStunt = ({Stunt stunt, StuntSource source});

// Stunts a character has from the powers of its class, on top of the stunt
// tables.
class ClassStuntService {
  ClassStuntService._();

  static const String puncturePowerId = 'rogue_puncture';
  static const String spellLancePowerId = 'mage_spell_lance';

  /// The stunts of its class [character] can buy with the stunt points of
  /// [roll].
  static List<ClassStunt> stunts({
    required Character character,
    required DiceRoll? roll,
  }) {
    if (roll == null || roll.type != DiceRollType.attack) return const [];

    final subject = roll.subject;
    final weapon = subject is AttackRollSubject ? subject.weapon : null;

    return [
      // The app does not know whether the attack was a Backstab: the
      // description of the stunt tells that it must be one.
      if (weapon is MeleeWeapon)
        if (powerSource(character, puncturePowerId) case final source?)
          (stunt: punctureStunt, source: source),
      if (isArcaneLance(weapon))
        if (powerSource(character, spellLancePowerId) case final source?)
          (stunt: spellLanceStunt, source: source),
    ];
  }

  static bool isArcaneLance(Weapon? weapon) =>
      weapon?.id == EquipmentCatalog.arcaneLanceId;

  /// The class power [powerId] as a source, or null when [character] does not
  /// have it yet. An NPC has no level, so it has no class powers.
  static ClassPowerStuntSource? powerSource(
    Character character,
    String powerId,
  ) {
    for (final power in ClassLevelPowerService.sheetPowers(character)) {
      if (power.id == powerId) {
        return ClassPowerStuntSource(
          classId: character.info.characterClassId,
          level: power.level,
        );
      }
    }

    return null;
  }
}
