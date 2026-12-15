//lib/models/weapons/weapon.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/weapons/weapon_attribute.dart';

const _uuid = Uuid();

abstract class Weapon {
  final String id;

  /// Id of the catalog entry this item came from, or null for items the
  /// player created or renamed. Used to show the translated name.
  final String? catalogId;
  final String name;
  final int attackBonus;
  final int damageDice;

  /// Sides of a damage die: 6, or 3 for the Fist. Only built-in weapons
  /// have a d3, so it is not saved with the inventory.
  final int damageDieSides;
  final int damageModifier;
  final String details;

  /// Whether the weapon must be held in both hands to be used well.
  final bool isTwoHanded;

  final WeaponGroup? weaponGroup;
  final WeaponAttribute? mainAttribute;
  final int? minStrength;
  final int? cost;

  Weapon({
    String? id,
    this.catalogId,
    required this.name,
    required this.attackBonus,
    required this.damageDice,
    this.damageDieSides = 6,
    required this.damageModifier,
    this.details = '',
    this.isTwoHanded = false,
    this.weaponGroup,
    this.mainAttribute,
    this.minStrength,
    this.cost,
  }) : assert(damageDieSides == 6 || damageDieSides == 3),
       id = id ?? _uuid.v4();

  /// Whether the weapon leaves no hand free for a shield: a two-handed
  /// weapon, a bow or a crossbow.
  bool get excludesShield => isTwoHanded || weaponGroup == WeaponGroup.bows;

  /// Whether the weapon can be used as it is meant to be. Two-handed
  /// weapons (the longbow among them) cannot be used while mounted, and
  /// cavalry lances only while mounted. Otherwise the weapon counts as an
  /// improvised weapon.
  bool isUsable({required bool isMounted}) =>
      isMounted ? !isTwoHanded : weaponGroup != WeaponGroup.cavalryLances;
}
