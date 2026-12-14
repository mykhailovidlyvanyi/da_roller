//lib/models/character/character_weapon_proficiency.dart

import 'package:da_roller/data/weapon_groups.dart';

enum CharacterWeaponProficiencySourceType {
  // A group of the class, or one chosen for the class at creation. The id
  // is the class id.
  characterClass,
  // A Background roll. The id is its roll bonus key, such as
  // background_roll_1.
  backgroundRoll,
  // A class power gained at level up. The id is the power id.
  classPower,
  // Anything else, such as a file saved before sources were kept.
  other,
}

// Where a weapon proficiency comes from. Kept so the group can be taken
// away again with its source; the sheet does not show it.
class CharacterWeaponProficiencySource {
  final CharacterWeaponProficiencySourceType type;
  final String id;

  const CharacterWeaponProficiencySource({
    required this.type,
    required this.id,
  });

  @override
  bool operator ==(Object other) =>
      other is CharacterWeaponProficiencySource &&
      other.type == type &&
      other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

class CharacterWeaponProficiency {
  final WeaponGroup group;
  final CharacterWeaponProficiencySource source;

  const CharacterWeaponProficiency({required this.group, required this.source});

  @override
  bool operator ==(Object other) =>
      other is CharacterWeaponProficiency &&
      other.group == group &&
      other.source == source;

  @override
  int get hashCode => Object.hash(group, source);
}
