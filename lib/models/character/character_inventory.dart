//lib/models/character/character_inventory.dart

import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';

class CharacterInventory {
  final List<MeleeWeapon> meleeWeapons;
  final List<RangedWeapon> rangedWeapons;
  final AmmunitionStorage ammunitionStorage;
  final List<MiscellaneousItem> miscellaneousItems;
  final List<Armor> armors;
  final List<Shield> shields;

  CharacterInventory({
    this.meleeWeapons = const [],
    this.rangedWeapons = const [],
    this.ammunitionStorage = const AmmunitionStorage(),
    this.miscellaneousItems = const [],
    this.armors = const [],
    this.shields = const [],
  });

  CharacterInventory copyWith({
    List<MeleeWeapon>? meleeWeapons,
    List<RangedWeapon>? rangedWeapons,
    AmmunitionStorage? ammunitionStorage,
    List<MiscellaneousItem>? miscellaneousItems,
    List<Armor>? armors,
    List<Shield>? shields,
  }) {
    return CharacterInventory(
      meleeWeapons: meleeWeapons ?? this.meleeWeapons,
      rangedWeapons: rangedWeapons ?? this.rangedWeapons,
      ammunitionStorage: ammunitionStorage ?? this.ammunitionStorage,
      miscellaneousItems: miscellaneousItems ?? this.miscellaneousItems,
      armors: armors ?? this.armors,
      shields: shields ?? this.shields,
    );
  }
}
