//test/helpers/weapon_proficiencies.dart

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';

// Weapon proficiencies of the groups, for tests where the source does not
// matter.
List<CharacterWeaponProficiency> proficienciesOf(Iterable<WeaponGroup> groups) {
  return [
    for (final group in groups)
      CharacterWeaponProficiency(
        group: group,
        source: const CharacterWeaponProficiencySource(
          type: CharacterWeaponProficiencySourceType.other,
          id: 'test',
        ),
      ),
  ];
}
