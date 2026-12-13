//test/services/attack_roll_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/services/attack_roll_service.dart';

void main() {
  const attributes = [
    CharacterAttribute(name: 'STRENGTH', baseValue: 3),
    CharacterAttribute(
      name: 'DEXTERITY',
      baseValue: 2,
      bonuses: {'class': 1},
      focuses: [
        CharacterFocusAssignment(
          focusId: 'dexterity_bows',
          source: CharacterFocusSource(
            type: CharacterFocusSourceType.custom,
            id: 'manual',
          ),
          isImproved: true,
        ),
      ],
    ),
    CharacterAttribute(name: 'MAGIC', baseValue: 1),
  ];

  DiceRoll attackRoll(Weapon weapon) {
    return AttackRollService.createAttackRoll(
      weapon: weapon,
      attributes: attributes,
      attributeLabel: 'Attribute',
      focusLabel: 'Focus',
      weaponBonusLabel: 'Attack Bonus',
    );
  }

  RangedWeapon bow({
    WeaponAttribute? mainAttribute = WeaponAttribute.dexterity,
    WeaponGroup? weaponGroup = WeaponGroup.bows,
    int attackBonus = 1,
  }) {
    return RangedWeapon(
      name: 'Bow',
      attackBonus: attackBonus,
      shortRange: 10,
      longRange: 20,
      reload: ReloadAction.minorAction,
      weaponGroup: weaponGroup,
      mainAttribute: mainAttribute,
    );
  }

  group('AttackRollService', () {
    test('adds attribute, focus and weapon bonus to 3d6', () {
      final roll = attackRoll(bow());

      expect(roll.type, DiceRollType.attack);
      expect(roll.diceCount, 3);
      expect(roll.modifier, 3);
      expect(roll.modifierLabel, 'Attribute');
      expect(roll.extraModifier, 3);
      expect(roll.extraModifierLabel, 'Focus');
      expect(roll.bonusModifier, 1);
      expect(roll.bonusModifierLabel, 'Attack Bonus');

      final result = DiceRollResult(roll: roll, diceResults: [2, 3, 4]);
      expect(result.total, 9 + 3 + 3 + 1);
    });

    test('names the weapon as the subject of the roll', () {
      final roll = attackRoll(bow());

      final subject = roll.subject as AttackRollSubject;
      expect(subject.weaponName, 'Bow');
      expect(subject.weaponCatalogId, isNull);
    });

    test('focus is 0 when the character lacks the group focus', () {
      final roll = attackRoll(
        MeleeWeapon(
          name: 'Axe',
          weaponGroup: WeaponGroup.axes,
          mainAttribute: WeaponAttribute.strength,
        ),
      );

      expect(roll.modifier, 3);
      expect(roll.extraModifier, 0);
      expect(roll.bonusModifier, 0);
    });

    test('uses the main attribute of the weapon', () {
      final roll = attackRoll(bow(mainAttribute: WeaponAttribute.magic));

      expect(roll.modifier, 1);
      expect(roll.extraModifier, 3);
    });

    test('falls back to the attribute of the group focus', () {
      final roll = attackRoll(bow(mainAttribute: null));

      expect(roll.modifier, 3);
    });

    test('a weapon without group and attribute adds only its bonus', () {
      final roll = attackRoll(
        bow(mainAttribute: null, weaponGroup: null, attackBonus: -1),
      );

      expect(roll.modifier, 0);
      expect(roll.extraModifier, 0);
      expect(roll.totalModifier, -1);
    });

    test('the Arcane Lance adds Magic and the Arcane Lance focus', () {
      final roll = AttackRollService.createAttackRoll(
        weapon: EquipmentCatalog.arcaneLance,
        attributes: const [
          CharacterAttribute(name: 'DEXTERITY', baseValue: 3),
          CharacterAttribute(
            name: 'MAGIC',
            baseValue: 2,
            focuses: [
              CharacterFocusAssignment(
                focusId: AttackRollService.arcaneLanceFocusId,
                source: CharacterFocusSource(
                  type: CharacterFocusSourceType.custom,
                  id: 'manual',
                ),
              ),
            ],
          ),
        ],
        attributeLabel: 'Attribute',
        focusLabel: 'Focus',
        weaponBonusLabel: 'Attack Bonus',
      );

      expect(roll.diceCount, 3);
      expect(roll.modifier, 2);
      expect(roll.extraModifier, 2);
      expect(roll.totalModifier, 4);
    });

    test('the Arcane Lance without its focus adds only Magic', () {
      final roll = attackRoll(EquipmentCatalog.arcaneLance);

      expect(roll.modifier, 1);
      expect(roll.extraModifier, 0);
      expect(roll.totalModifier, 1);
    });

    test('names the attribute the weapon attacks with', () {
      expect(AttackRollService.attributeName(bow()), 'DEXTERITY');
      expect(
        AttackRollService.attributeName(bow(mainAttribute: null)),
        'DEXTERITY',
      );
      expect(
        AttackRollService.attributeName(EquipmentCatalog.arcaneLance),
        'MAGIC',
      );
      expect(
        AttackRollService.attributeName(
          bow(mainAttribute: null, weaponGroup: null),
        ),
        isNull,
      );
    });

    test('every weapon group has a focus', () {
      expect(
        AttackRollService.weaponGroupFocusIds.keys,
        containsAll(WeaponGroup.values),
      );
    });
  });
}
