//lib/models/ammunition/ammunition.dart

import 'package:da_roller/data/weapon_groups.dart';

class Ammunition {
  final String name;
  final String details;
  final List<WeaponGroup> compatibleWeaponGroups;

  const Ammunition({
    required this.name,
    this.details = '',
    this.compatibleWeaponGroups = const [],
  });
}
