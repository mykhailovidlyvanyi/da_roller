//lib/models/ammunition/ammunition.dart

import 'package:da_roller/data/weapon_groups.dart';

class Ammunition {
  /// Id of the catalog entry this item came from, or null for items the
  /// player created or renamed. Used to show the translated name.
  final String? catalogId;
  final String name;
  final String details;
  final List<WeaponGroup> compatibleWeaponGroups;

  const Ammunition({
    this.catalogId,
    required this.name,
    this.details = '',
    this.compatibleWeaponGroups = const [],
  });
}
