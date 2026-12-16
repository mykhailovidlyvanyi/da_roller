//lib/models/weapons/ranged_weapon.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';

class RangedWeapon extends Weapon {
  final int shortRange;
  final int longRange;
  final ReloadAction reload;

  /// The ammunition the weapon shoots, or null for a weapon that needs
  /// none (a thrown weapon, the Arcane Lance).
  final AmmunitionType? ammunitionType;

  RangedWeapon({
    super.id,
    super.catalogId,
    super.name = 'New Weapon',
    super.attackBonus = 0,
    super.damageDice = 1,
    super.damageModifier = 0,
    required this.shortRange,
    required this.longRange,
    required this.reload,
    this.ammunitionType,
    super.details,
    super.isTwoHanded,
    super.weaponGroup,
    super.mainAttribute,
    super.minStrength,
    super.cost,
  });

  /// Whether the weapon is thrown: it is held in the main hand, as a melee
  /// weapon is. Bows, crossbows and anything else that shoots ammunition have
  /// a slot of their own.
  bool get isThrown =>
      ammunitionType == null && weaponGroup != WeaponGroup.bows;

  /// Whether [stack] is ammunition this weapon shoots.
  bool fits(AmmunitionStack stack) =>
      ammunitionType != null && stack.ammunition.type == ammunitionType;

  /// Whether the weapon is ready to attack, [unloadedIds] being the ids of the
  /// weapons not reloaded since their last shot. One that needs no reloading
  /// always is.
  bool isLoaded(Set<String> unloadedIds) =>
      reload == ReloadAction.none || !unloadedIds.contains(id);

  /// Whether the weapon can attack with [equippedStack] equipped: a weapon
  /// that needs no ammunition always can, other weapons need ammunition of
  /// their type left in the equipped stack.
  bool canShoot(AmmunitionStack? equippedStack) =>
      ammunitionType == null ||
      (equippedStack != null &&
          equippedStack.quantity > 0 &&
          fits(equippedStack));
}
