//lib/services/stunt_cost_service.dart

import 'dart:math';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/stunts/stunt_cost_reduction.dart';
import 'package:da_roller/models/stunts/stunt_source.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/class_stunt_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/services/shield_defence_service.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

// Something that makes a stunt cheaper.
sealed class _CostRule {
  final String stuntId;
  final int cost;

  // Whether the attack was made the way the rule asks for. The weapon is
  // null for a roll made without one.
  final bool Function(Character character, Weapon? weapon) applies;

  const _CostRule({
    required this.stuntId,
    required this.cost,
    required this.applies,
  });

  // What gives the cost, or null when the character does not have it.
  StuntSource? sourceOf(Character character);
}

class _TalentCostRule extends _CostRule {
  final String talentId;

  // The lowest rank that gives the cost.
  final TalentLevel level;

  const _TalentCostRule({
    required this.talentId,
    required this.level,
    required super.stuntId,
    required super.cost,
    required super.applies,
  });

  @override
  StuntSource? sourceOf(Character character) {
    final current = CharacterTalentService.highestLevel(
      character.talents,
      talentId,
    );

    if (current == null || current.index < level.index) return null;

    return TalentStuntSource(talentId: talentId, level: current);
  }
}

class _ClassPowerCostRule extends _CostRule {
  final String powerId;

  const _ClassPowerCostRule({
    required this.powerId,
    required super.stuntId,
    required super.cost,
    required super.applies,
  });

  @override
  StuntSource? sourceOf(Character character) =>
      ClassStuntService.powerSource(character, powerId);
}

// Stunt costs lowered by the talents and the class powers of a character.
//
// Haste and Telekinetic Weapons lower the cost too.
class StuntCostService {
  StuntCostService._();

  static final List<_CostRule> _combatRules = [
    _TalentCostRule(
      talentId: 'scouting',
      level: TalentLevel.expert,
      stuntId: 'seize_the_initiative',
      cost: 2,
      applies: (_, _) => true,
    ),
    _TalentCostRule(
      talentId: 'two_handed_style',
      level: TalentLevel.expert,
      stuntId: 'mighty_blow',
      cost: 1,
      applies: (_, weapon) => weapon is MeleeWeapon && weapon.isTwoHanded,
    ),
    _TalentCostRule(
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
    _TalentCostRule(
      talentId: 'polearm_style',
      level: TalentLevel.master,
      stuntId: 'pierce_armor',
      cost: 1,
      applies: (_, weapon) => _isPolearm(weapon, StrikeType.piercing),
    ),
    _TalentCostRule(
      talentId: 'polearm_style',
      level: TalentLevel.master,
      stuntId: 'knock_prone',
      cost: 1,
      applies: (_, weapon) => _isPolearm(weapon, StrikeType.slashing),
    ),
    _TalentCostRule(
      talentId: ShieldDefenceService.weaponAndShieldStyleId,
      level: TalentLevel.expert,
      stuntId: 'defensive_stance',
      cost: 1,
      applies: (character, weapon) =>
          weapon is MeleeWeapon &&
          !weapon.isTwoHanded &&
          character.shieldInHands != null &&
          character.combat.shieldActive,
    ),
    _TalentCostRule(
      talentId: 'archery_style',
      level: TalentLevel.master,
      stuntId: 'lightning_attack',
      cost: 2,
      applies: (_, weapon) =>
          weapon is RangedWeapon && weapon.weaponGroup == WeaponGroup.bows,
    ),
    _TalentCostRule(
      talentId: 'unarmed_style',
      level: TalentLevel.expert,
      stuntId: 'knock_prone',
      cost: 1,
      applies: (_, weapon) =>
          weapon?.weaponGroup == WeaponGroup.brawling &&
          weapon?.id != EquipmentCatalog.improvisedWeaponId,
    ),
    _ClassPowerCostRule(
      powerId: 'warrior_dual_strike_bonus',
      stuntId: 'dual_strike',
      cost: 3,
      applies: (_, _) => true,
    ),
    _ClassPowerCostRule(
      powerId: 'warrior_threaten_bonus',
      stuntId: 'threaten',
      cost: 1,
      applies: (_, _) => true,
    ),
    _ClassPowerCostRule(
      powerId: 'rogue_pierce_armor_bonus',
      stuntId: 'pierce_armor',
      cost: 1,
      applies: (_, _) => true,
    ),
    _ClassPowerCostRule(
      powerId: 'mage_lightning_attack_bonus',
      stuntId: 'lightning_attack',
      cost: 2,
      applies: (_, weapon) => ClassStuntService.isArcaneLance(weapon),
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
  /// stunt id, each with everything that lowers its cost.
  static Map<String, StuntCostReduction> reductions({
    required Character character,
    required DiceRoll? roll,
  }) {
    if (roll == null || roll.type != DiceRollType.attack) return const {};

    final subject = roll.subject;
    final weapon = subject is AttackRollSubject ? subject.weapon : null;
    final reductions = <String, StuntCostReduction>{};

    for (final rule in _combatRules) {
      if (!rule.applies(character, weapon)) continue;

      final source = rule.sourceOf(character);
      if (source == null) continue;

      // Each source gives a fixed cost, so they do not add up.
      final current = reductions[rule.stuntId];
      reductions[rule.stuntId] = StuntCostReduction(
        cost: current == null ? rule.cost : min(current.cost, rule.cost),
        sources: [...?current?.sources, source],
      );
    }

    for (final (:spell, :modifiers, active: _, hasChoiceOfTarget: _, onToken: _)
        in ActiveSpellService.spellsInEffect(character)) {
      final cost = modifiers.lightningAttackCost;
      if (cost == null) continue;

      final current = reductions[_lightningAttackId];
      reductions[_lightningAttackId] = StuntCostReduction(
        cost: current == null ? cost : min(current.cost, cost),
        sources: [...?current?.sources, SpellStuntSource(spell.id)],
      );
    }

    final pierceArmor = _pierceArmorWithSpells(
      character,
      weapon,
      reductions[_pierceArmorId],
    );
    if (pierceArmor != null) reductions[_pierceArmorId] = pierceArmor;

    return reductions;
  }

  static const String _pierceArmorId = 'pierce_armor';
  static const String _lightningAttackId = 'lightning_attack';

  // Unlike the talents and the powers a spell gives no fixed cost: it takes
  // points off the lowest one, down to 0.
  static StuntCostReduction? _pierceArmorWithSpells(
    Character character,
    Weapon? weapon,
    StuntCostReduction? current,
  ) {
    if (weapon is! MeleeWeapon || weapon.id == character.unarmedWeapon.id) {
      return current;
    }

    for (final (:spell, :modifiers, active: _, hasChoiceOfTarget: _, onToken: _)
        in ActiveSpellService.spellsInEffect(character)) {
      if (modifiers.pierceArmorDiscount == 0) continue;

      final cost =
          current?.cost ??
          combatStunts.firstWhere((stunt) => stunt.id == _pierceArmorId).cost;

      return StuntCostReduction(
        cost: max(0, cost - modifiers.pierceArmorDiscount),
        sources: [...?current?.sources, SpellStuntSource(spell.id)],
      );
    }

    return current;
  }
}
