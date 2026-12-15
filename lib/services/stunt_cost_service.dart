//lib/services/stunt_cost_service.dart

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/stunts/stunt_cost_reduction.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/services/shield_defence_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// A talent that makes a stunt cheaper.
class _CostRule {
  final String talentId;

  // The lowest rank that gives the cost.
  final TalentLevel level;
  final String stuntId;
  final int cost;

  // Whether the attack was made the way the talent asks for. The weapon is
  // null for a roll made without one.
  final bool Function(Character character, Weapon? weapon) applies;

  const _CostRule({
    required this.talentId,
    required this.level,
    required this.stuntId,
    required this.cost,
    required this.applies,
  });
}

// Stunt costs lowered by the talents of a character.
//
// TODO: Lower stunt costs from class powers too: warrior_dual_strike_bonus,
// warrior_threaten_bonus, rogue_pierce_armor_bonus and
// mage_lightning_attack_bonus (only with an Arcane Lance).
class StuntCostService {
  StuntCostService._();

  static final List<_CostRule> _combatRules = [
    _CostRule(
      talentId: 'scouting',
      level: TalentLevel.expert,
      stuntId: 'seize_the_initiative',
      cost: 2,
      applies: (_, _) => true,
    ),
    _CostRule(
      talentId: 'two_handed_style',
      level: TalentLevel.expert,
      stuntId: 'mighty_blow',
      cost: 1,
      applies: (_, weapon) => weapon is MeleeWeapon && weapon.isTwoHanded,
    ),
    _CostRule(
      talentId: DualWeaponService.dualWeaponStyleId,
      level: TalentLevel.expert,
      stuntId: 'lightning_attack',
      cost: 2,
      // The second attack is made with the off-hand weapon, so it must be
      // usable: a cavalry lance is not on foot.
      applies: (character, weapon) =>
          weapon != null &&
          weapon.id == character.equipment.equippedMeleeWeaponId &&
          (character.equippedOffHandWeapon?.isUsable(
                isMounted: character.combat.isMounted,
              ) ??
              false),
    ),
    _CostRule(
      talentId: 'polearm_style',
      level: TalentLevel.master,
      stuntId: 'pierce_armor',
      cost: 1,
      applies: (_, weapon) => _isPolearm(weapon, StrikeType.piercing),
    ),
    _CostRule(
      talentId: 'polearm_style',
      level: TalentLevel.master,
      stuntId: 'knock_prone',
      cost: 1,
      applies: (_, weapon) => _isPolearm(weapon, StrikeType.slashing),
    ),
    _CostRule(
      talentId: ShieldDefenceService.weaponAndShieldStyleId,
      level: TalentLevel.expert,
      stuntId: 'defensive_stance',
      cost: 1,
      applies: (character, weapon) =>
          weapon is MeleeWeapon &&
          !weapon.isTwoHanded &&
          character.equippedShield != null &&
          character.combat.shieldActive,
    ),
    _CostRule(
      talentId: 'archery_style',
      level: TalentLevel.master,
      stuntId: 'lightning_attack',
      cost: 2,
      applies: (_, weapon) =>
          weapon is RangedWeapon && weapon.weaponGroup == WeaponGroup.bows,
    ),
    _CostRule(
      talentId: 'unarmed_style',
      level: TalentLevel.expert,
      stuntId: 'knock_prone',
      cost: 1,
      applies: (_, weapon) =>
          weapon?.weaponGroup == WeaponGroup.brawling &&
          weapon?.id != EquipmentCatalog.improvisedWeaponId,
    ),
  ];

  static bool _isPolearm(Weapon? weapon, StrikeType strikeType) =>
      weapon is MeleeWeapon &&
      weapon.strikeType == strikeType &&
      MeleeWeapon.hasStrikeType(
        weapon.weaponGroup,
        isTwoHanded: weapon.isTwoHanded,
      );

  /// The stunts [character] buys cheaper with the stunt points of [roll], by
  /// stunt id.
  static Map<String, StuntCostReduction> reductions({
    required Character character,
    required DiceRoll? roll,
  }) {
    if (roll == null || roll.type != DiceRollType.attack) return const {};

    final subject = roll.subject;
    final weapon = subject is AttackRollSubject ? subject.weapon : null;
    final reductions = <String, StuntCostReduction>{};

    for (final rule in _combatRules) {
      final level = CharacterTalentService.highestLevel(
        character.talents,
        rule.talentId,
      );

      if (level == null || level.index < rule.level.index) continue;
      if (!rule.applies(character, weapon)) continue;

      final current = reductions[rule.stuntId];
      if (current != null && current.cost <= rule.cost) continue;

      reductions[rule.stuntId] = StuntCostReduction(
        cost: rule.cost,
        talentId: rule.talentId,
        talentLevel: level,
      );
    }

    return reductions;
  }
}
