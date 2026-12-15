//lib/models/weapons/melee_weapon.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/models/weapons/weapon.dart';

class MeleeWeapon extends Weapon {
  /// Whether this is a mage weapon: a Mage holding it can attack with the
  /// Arcane Lance.
  final bool isMageWeapon;

  /// How the weapon strikes, or null for weapons no rule asks it of (see
  /// [hasStrikeType]).
  final StrikeType? strikeType;

  MeleeWeapon({
    super.id,
    super.catalogId,
    super.name = 'New Weapon',
    super.attackBonus = 0,
    super.damageDice = 1,
    super.damageDieSides,
    super.damageModifier = 0,
    super.details,
    super.isTwoHanded,
    super.weaponGroup,
    super.mainAttribute,
    super.minStrength,
    super.cost,
    this.isMageWeapon = false,
    this.strikeType,
  });

  /// Whether a weapon can have a [strikeType]: polearms and two-handed
  /// spears, the weapons of Polearm Style.
  static bool hasStrikeType(WeaponGroup? group, {required bool isTwoHanded}) =>
      isTwoHanded &&
      (group == WeaponGroup.polearms || group == WeaponGroup.spears);
}
