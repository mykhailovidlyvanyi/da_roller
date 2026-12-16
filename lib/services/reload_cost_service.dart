//lib/services/reload_cost_service.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/reload_cost.dart';
import 'package:da_roller/services/talents/character_talent_service.dart';

class ReloadCostService {
  ReloadCostService._();

  /// The rank of a style that makes reloading faster.
  static const TalentLevel fasterFrom = TalentLevel.expert;

  /// What [weapon] costs to reload with [talents], or null when it needs no
  /// reloading.
  ///
  /// Archery Style (Expert) reloads a bow freely and a crossbow as a minor
  /// action, Thrown Weapon Style (Expert) readies a thrown weapon freely.
  static ReloadCost? of(RangedWeapon weapon, List<CharacterTalent> talents) {
    final (baseCost, fasterCost) = switch (weapon.reload) {
      ReloadAction.majorAction => (ActionCost.major, ActionCost.minor),
      ReloadAction.minorAction => (ActionCost.minor, ActionCost.free),
      ReloadAction.none => (null, null),
    };
    if (baseCost == null || fasterCost == null) return null;

    final styleId = weapon.weaponGroup == WeaponGroup.bows
        ? 'archery_style'
        : 'thrown_weapon_style';

    if (!CharacterTalentService.hasLevel(talents, styleId, fasterFrom)) {
      return ReloadCost(cost: baseCost, baseCost: baseCost);
    }

    return ReloadCost(
      cost: fasterCost,
      baseCost: baseCost,
      talentId: styleId,
      talentLevel: CharacterTalentService.highestLevel(talents, styleId),
    );
  }

  /// How a weapon that shoots [ammunitionType] is usually reloaded: a
  /// crossbow as a major action, a bow or a thrown weapon as a minor one.
  static ReloadAction usualReload(AmmunitionType? ammunitionType) =>
      ammunitionType == AmmunitionType.bolts
      ? ReloadAction.majorAction
      : ReloadAction.minorAction;
}
