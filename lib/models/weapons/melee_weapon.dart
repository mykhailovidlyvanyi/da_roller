//lib/models/weapons/melee_weapon.dart

import 'package:da_roller/models/weapons/weapon.dart';

class MeleeWeapon extends Weapon {
  /// Whether this is a mage weapon: a Mage holding it can attack with the
  /// Arcane Lance.
  final bool isMageWeapon;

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
  });
}
