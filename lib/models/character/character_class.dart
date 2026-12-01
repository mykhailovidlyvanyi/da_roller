//lib/models/character/character_class.dart

import 'package:da_roller/data/weapon_groups.dart';

import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/character/starting_resource.dart';

class WeaponGroupSelection {
  final List<WeaponGroup> options;
  final int selectionCount;

  const WeaponGroupSelection({
    required this.options,
    required this.selectionCount,
  });
}

class CharacterClass {
  final String id;
  final String name;
  final String description;

  /// Attribute names use the same uppercase format as CharacterAttribute.
  final List<String> primaryAttributes;
  final List<String> secondaryAttributes;

  final StartingResource startingHealth;
  final StartingResource? startingMana;

  /// Weapon groups granted automatically.
  final List<WeaponGroup> weaponGroups;

  /// Optional additional weapon group choices.
  final WeaponGroupSelection? additionalWeaponGroupSelection;

  final List<ClassPower> powers;

  const CharacterClass({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryAttributes,
    required this.secondaryAttributes,
    required this.startingHealth,
    this.startingMana,
    required this.weaponGroups,
    this.additionalWeaponGroupSelection,
    required this.powers,
  });
}
