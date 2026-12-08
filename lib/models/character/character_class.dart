//lib/models/character/character_class.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/class_power.dart';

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

  /// Attribute names use the same uppercase format as CharacterAttribute.
  final List<String> primaryAttributes;
  final List<String> secondaryAttributes;

  // The class part of starting Health. The rest of the formula is the
  // same for every class, see CharacterHealth.
  final int baseHealth;
  // The class part of starting Mana, or null for classes without Mana.
  // The rest of the formula is a game rule, see CharacterMana.
  final int? baseMana;

  /// Weapon groups granted automatically.
  final List<WeaponGroup> weaponGroups;

  /// Optional additional weapon group choices.
  final WeaponGroupSelection? additionalWeaponGroupSelection;

  // Powers of every level. See powersAt.
  final List<ClassPower> powers;

  const CharacterClass({
    required this.id,
    required this.primaryAttributes,
    required this.secondaryAttributes,
    required this.baseHealth,
    this.baseMana,
    required this.weaponGroups,
    this.additionalWeaponGroupSelection,
    required this.powers,
  });

  // Powers the class gains at the level.
  List<ClassPower> powersAt(int level) {
    return powers.where((power) => power.level == level).toList();
  }
}
