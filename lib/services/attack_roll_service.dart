//lib/services/attack_roll_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';

// Builds the attack roll of a weapon:
// 3d6 + weapon attribute + focus of the weapon group + attack bonus of the
// weapon. The Arcane Lance uses Magic and the Arcane Lance focus.
class AttackRollService {
  static const String arcaneLanceFocusId = 'magic_arcane_lance';

  // Focus that improves attacks with each weapon group.
  static const Map<WeaponGroup, String> weaponGroupFocusIds = {
    WeaponGroup.axes: 'strength_axes',
    WeaponGroup.bludgeoningWeapons: 'strength_bludgeons',
    WeaponGroup.bows: 'dexterity_bows',
    WeaponGroup.brawling: 'dexterity_brawling',
    WeaponGroup.cavalryLances: 'strength_lances',
    WeaponGroup.dueling: 'dexterity_dueling',
    WeaponGroup.heavyBlades: 'strength_heavy_blades',
    WeaponGroup.lightBlades: 'dexterity_light_blades',
    WeaponGroup.polearms: 'strength_polearms',
    WeaponGroup.spears: 'strength_spears',
    WeaponGroup.staves: 'dexterity_staves',
  };

  static DiceRoll createAttackRoll({
    required Weapon weapon,
    required List<CharacterAttribute> attributes,
    required String attributeLabel,
    required String focusLabel,
    required String weaponBonusLabel,
    bool givesStuntPoints = true,
  }) {
    return DiceRoll(
      type: DiceRollType.attack,
      diceCount: 3,
      modifier: attributeValue(weapon: weapon, attributes: attributes),
      modifierLabel: attributeLabel,
      extraModifier: focusBonus(weapon: weapon, attributes: attributes),
      extraModifierLabel: focusLabel,
      bonusModifier: weapon.attackBonus,
      bonusModifierLabel: weaponBonusLabel,
      givesStuntPoints: givesStuntPoints,
      subject: AttackRollSubject(
        weaponCatalogId: weapon.catalogId,
        weaponName: weapon.name,
        weapon: weapon,
      ),
    );
  }

  // Value of the attribute the weapon uses. A weapon without its own
  // attribute uses the attribute of its group's focus, or none at all.
  static int attributeValue({
    required Weapon weapon,
    required List<CharacterAttribute> attributes,
  }) {
    final name = attributeName(weapon);
    if (name == null) return 0;

    return attributes
            .firstWhereOrNull(
              (attribute) => attribute.name.toUpperCase() == name,
            )
            ?.value ??
        0;
  }

  // Bonus of the character's focus in the weapon group, or 0 without one.
  static int focusBonus({
    required Weapon weapon,
    required List<CharacterAttribute> attributes,
  }) {
    final focusId = _focusId(weapon);
    if (focusId == null) return 0;

    return attributes
            .expand((attribute) => attribute.focuses)
            .where((focus) => focus.focusId == focusId)
            .map((focus) => focus.bonus)
            .maxOrNull ??
        0;
  }

  // Name of the attribute the weapon attacks with, such as STRENGTH, or
  // null when the weapon has neither its own attribute nor a group focus.
  static String? attributeName(Weapon weapon) {
    final mainAttribute = weapon.mainAttribute;
    if (mainAttribute != null) {
      return switch (mainAttribute) {
        WeaponAttribute.strength => 'STRENGTH',
        WeaponAttribute.dexterity => 'DEXTERITY',
        WeaponAttribute.magic => 'MAGIC',
      };
    }

    final focusId = _focusId(weapon);
    if (focusId == null) return null;

    return focuses
        .firstWhereOrNull((focus) => focus.id == focusId)
        ?.attribute
        .toUpperCase();
  }

  static String? _focusId(Weapon weapon) {
    if (weapon.id == EquipmentCatalog.arcaneLanceId) {
      return arcaneLanceFocusId;
    }

    return weaponGroupFocusIds[weapon.weaponGroup];
  }
}
