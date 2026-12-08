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
    required this.damageModifier,
    this.details = '',
    this.isTwoHanded = false,
    this.weaponGroup,
    this.mainAttribute,
    this.minStrength,
    this.cost,
  }) : id = id ?? _uuid.v4();
}
