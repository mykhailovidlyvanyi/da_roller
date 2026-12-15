//lib/services/damage_roll_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';

// Builds the damage roll of a weapon:
// damage dice of the weapon + Strength + damage bonus of the weapon.
// Bows and crossbows use Perception instead of Strength, and magic weapons,
// such as the Arcane Lance, use Magic. Talents can add a bonus of their own
// (see MountedCombatService.damageBonus).
class DamageRollService {
  static DiceRoll createDamageRoll({
    required Weapon weapon,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String weaponBonusLabel,
    int talentBonus = 0,
    String? talentBonusLabel,
  }) {
    final weaponBonus = weapon.damageModifier;

    return DiceRoll(
      type: DiceRollType.damage,
      diceCount: weapon.damageDice,
      diceSides: weapon.damageDieSides,
      modifier: attributeValue(weapon: weapon, attributes: attributes),
      modifierLabel: attributeLabel,
      extraModifier: weaponBonus == 0 ? null : weaponBonus,
      extraModifierLabel: weaponBonusLabel,
      bonusModifier: talentBonus == 0 ? null : talentBonus,
      bonusModifierLabel: talentBonusLabel,
      subject: DamageRollSubject(
        weaponCatalogId: weapon.catalogId,
        weaponName: weapon.name,
        weapon: weapon,
      ),
    );
  }

  // Value of the attribute added to the damage of the weapon, or 0 when the
  // character does not have it.
  static int attributeValue({
    required Weapon weapon,
    required List<CharacterAttribute> attributes,
  }) {
    final name = attributeName(weapon);

    return attributes
            .firstWhereOrNull(
              (attribute) => attribute.name.toUpperCase() == name,
            )
            ?.value ??
        0;
  }

  // Name of the attribute added to the damage of the weapon, such as
  // STRENGTH.
  static String attributeName(Weapon weapon) {
    if (weapon.mainAttribute == WeaponAttribute.magic) return 'MAGIC';
    if (weapon.weaponGroup == WeaponGroup.bows) return 'PERCEPTION';
    return 'STRENGTH';
  }
}
