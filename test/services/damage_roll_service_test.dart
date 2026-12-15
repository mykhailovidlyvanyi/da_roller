//test/services/damage_roll_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/damage_roll_service.dart';

void main() {
  const attributes = [
    CharacterAttribute(name: 'STRENGTH', baseValue: 3),
    CharacterAttribute(name: 'PERCEPTION', baseValue: 1, bonuses: {'class': 1}),
  ];

  DiceRoll damageRoll(
    Weapon weapon, {
    List<CharacterAttribute> characterAttributes = attributes,
  }) {
    return DamageRollService.createDamageRoll(
      weapon: weapon,
      attributes: characterAttributes,
      attributeLabel: 'Attribute',
      weaponBonusLabel: 'Damage Modifier',
    );
  }

  RangedWeapon rangedWeapon({
    WeaponGroup? weaponGroup = WeaponGroup.bows,
    int damageModifier = 0,
  }) {
    return RangedWeapon(
      name: 'Bow',
      damageDice: 1,
      damageModifier: damageModifier,
      shortRange: 10,
      longRange: 20,
      reload: ReloadAction.minorAction,
      weaponGroup: weaponGroup,
    );
  }

  group('DamageRollService', () {
    test('adds Strength and the weapon bonus to the weapon dice', () {
      final roll = damageRoll(
        MeleeWeapon(
          name: 'Axe',
          damageDice: 2,
          damageModifier: 1,
          weaponGroup: WeaponGroup.axes,
        ),
      );

      expect(roll.type, DiceRollType.damage);
      expect(roll.diceCount, 2);
      expect(roll.modifier, 3);
      expect(roll.modifierLabel, 'Attribute');
      expect(roll.extraModifier, 1);
      expect(roll.extraModifierLabel, 'Damage Modifier');

      final result = DiceRollResult(roll: roll, diceResults: [4, 5]);
      expect(result.total, 9 + 3 + 1);
    });

    test('rolls a d3 for the Fist and d6 for other weapons', () {
      final fist = damageRoll(EquipmentCatalog.fist);

      expect(fist.diceCount, 1);
      expect(fist.diceSides, 3);
      expect(damageRoll(EquipmentCatalog.unarmedStyleFist).diceSides, 6);
      expect(damageRoll(EquipmentCatalog.plateGauntlet).diceSides, 6);
      expect(damageRoll(rangedWeapon()).diceSides, 6);
    });

    test('names the weapon as the subject of the roll', () {
      final roll = damageRoll(rangedWeapon());

      final subject = roll.subject as DamageRollSubject;
      expect(subject.weaponName, 'Bow');
      expect(subject.weaponCatalogId, isNull);
    });

    test('bows and crossbows add Perception instead of Strength', () {
      final roll = damageRoll(rangedWeapon(damageModifier: 3));

      expect(roll.modifier, 2);
      expect(roll.extraModifier, 3);
    });

    test('other ranged weapons add Strength', () {
      final roll = damageRoll(
        rangedWeapon(weaponGroup: WeaponGroup.lightBlades),
      );

      expect(roll.modifier, 3);
    });

    test('adds a talent bonus in its own slot', () {
      final roll = DamageRollService.createDamageRoll(
        weapon: EquipmentCatalog.improvisedWeapon,
        attributes: attributes,
        attributeLabel: 'Attribute',
        weaponBonusLabel: 'Damage Modifier',
        talentBonus: 1,
        talentBonusLabel: 'Talent',
      );

      expect(roll.bonusModifier, 1);
      expect(roll.bonusModifierLabel, 'Talent');
      expect(roll.totalModifier, 3);
    });

    test('a weapon without a damage bonus leaves the bonus slot empty', () {
      final roll = damageRoll(rangedWeapon());

      expect(roll.extraModifier, isNull);
      expect(roll.totalModifier, 2);
    });

    test('the Arcane Lance deals 1d6 + Magic', () {
      final roll = damageRoll(
        EquipmentCatalog.arcaneLance,
        characterAttributes: const [
          CharacterAttribute(name: 'STRENGTH', baseValue: 3),
          CharacterAttribute(name: 'MAGIC', baseValue: 2),
        ],
      );

      expect(roll.diceCount, 1);
      expect(roll.modifier, 2);
      expect(roll.extraModifier, isNull);
    });

    test('names the attribute added to the damage', () {
      expect(DamageRollService.attributeName(rangedWeapon()), 'PERCEPTION');
      expect(
        DamageRollService.attributeName(
          rangedWeapon(weaponGroup: WeaponGroup.lightBlades),
        ),
        'STRENGTH',
      );
      expect(
        DamageRollService.attributeName(EquipmentCatalog.arcaneLance),
        'MAGIC',
      );
    });

    test('a missing attribute adds 0', () {
      final roll = damageRoll(
        rangedWeapon(damageModifier: -1),
        characterAttributes: const [],
      );

      expect(roll.modifier, 0);
      expect(roll.totalModifier, -1);
    });
  });
}
