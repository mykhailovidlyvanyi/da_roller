//test/services/character_equipment_service_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';

void main() {
  group('CharacterEquipmentService', () {
    group('getAvailableWeaponGroups', () {
      test('returns automatically granted groups for Warrior', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        final groups = CharacterEquipmentService.getAvailableWeaponGroups(
          character,
        );

        expect(groups, contains(WeaponGroup.brawling));
        expect(groups, hasLength(1));
      });

      test('includes additional groups selected by Warrior', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          classSelection: CharacterClassSelection(
            additionalWeaponGroups: [
              WeaponGroup.bows,
              WeaponGroup.axes,
              WeaponGroup.heavyBlades,
            ],
          ),
        );

        final groups = CharacterEquipmentService.getAvailableWeaponGroups(
          character,
        );

        expect(
          groups,
          containsAll([
            WeaponGroup.brawling,
            WeaponGroup.bows,
            WeaponGroup.axes,
            WeaponGroup.heavyBlades,
          ]),
        );
        expect(groups, hasLength(4));
      });

      test('returns automatically granted groups for Rogue', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'rogue'),
        );

        final groups = CharacterEquipmentService.getAvailableWeaponGroups(
          character,
        );

        expect(
          groups,
          containsAll([
            WeaponGroup.bows,
            WeaponGroup.brawling,
            WeaponGroup.lightBlades,
            WeaponGroup.staves,
          ]),
        );
        expect(groups, hasLength(4));
      });

      test('returns automatically granted groups for Mage', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final groups = CharacterEquipmentService.getAvailableWeaponGroups(
          character,
        );

        expect(groups, containsAll([WeaponGroup.brawling, WeaponGroup.staves]));
        expect(groups, hasLength(2));
      });

      test('returns an empty list for an unknown class', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'unknown'),
        );

        expect(
          CharacterEquipmentService.getAvailableWeaponGroups(character),
          isEmpty,
        );
      });
    });

    group('getAvailableMeleeWeapons', () {
      test('returns only weapons from available groups', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          classSelection: CharacterClassSelection(
            additionalWeaponGroups: [WeaponGroup.heavyBlades],
          ),
        );

        final weapons = CharacterEquipmentService.getAvailableMeleeWeapons(
          character,
        );

        expect(
          weapons.every(
            (weapon) =>
                weapon.weaponGroup == WeaponGroup.brawling ||
                weapon.weaponGroup == WeaponGroup.heavyBlades,
          ),
          isTrue,
        );
        expect(weapons.any((weapon) => weapon.name == 'Greatsword'), isTrue);
        expect(weapons.any((weapon) => weapon.name == 'Mace'), isFalse);
      });
    });

    group('getAvailableRangedWeapons', () {
      test('returns ranged weapons from available groups', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final weapons = CharacterEquipmentService.getAvailableRangedWeapons(
          character,
        );

        expect(weapons, isEmpty);
      });

      test('includes bows for Rogue', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'rogue'),
        );

        final weapons = CharacterEquipmentService.getAvailableRangedWeapons(
          character,
        );

        expect(weapons.any((weapon) => weapon.name == 'Shortbow'), isTrue);
        expect(weapons.any((weapon) => weapon.name == 'Crossbow'), isTrue);
      });
    });

    group('starting equipment', () {
      test('returns Heavy Leather Armour for Warrior', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        final armor = CharacterEquipmentService.getStartingArmor(character);

        expect(armor, isNotNull);
        expect(armor!.name, 'Heavy Leather Armour');
        expect(armor.armorRating, 4);
        expect(armor.armorPenalty, -1);
      });

      test('returns Light Leather Armour for Rogue', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'rogue'),
        );

        final armor = CharacterEquipmentService.getStartingArmor(character);

        expect(armor, isNotNull);
        expect(armor!.name, 'Light Leather Armour');
        expect(armor.armorRating, 3);
        expect(armor.armorPenalty, 0);
      });

      test('does not assign armour to Mage', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        expect(CharacterEquipmentService.getStartingArmor(character), isNull);
      });

      test('returns a required Staff for Mage', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final staff = CharacterEquipmentService.getRequiredStartingWeapon(
          character,
        );

        expect(staff, isNotNull);
        expect(staff!.name, 'Staff');
        expect(staff.weaponGroup, WeaponGroup.staves);
        expect(staff.mainAttribute, WeaponAttribute.dexterity);
      });

      test('does not require a weapon for Warrior or Rogue', () {
        for (final characterClassId in ['warrior', 'rogue']) {
          final character = Character(
            info: CharacterInfo(characterClassId: characterClassId),
          );

          expect(
            CharacterEquipmentService.getRequiredStartingWeapon(character),
            isNull,
          );
        }
      });

      test('returns Medium Shield when talent is selected', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          classSelection: CharacterClassSelection(
            powerSelections: {
              'warrior_initial_talents': [
                'weapon_and_shield_style',
                'Two-Handed Weapon Style',
              ],
            },
          ),
        );

        final shield = CharacterEquipmentService.getStartingShield(character);

        expect(shield, isNotNull);
        expect(shield!.name, 'Medium Shield');
        expect(shield.defenseBonus, 2);
      });

      test('does not return a shield without the talent', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        expect(CharacterEquipmentService.getStartingShield(character), isNull);
      });
    });

    group('Strength requirement', () {
      test('returns true when Strength is below minimum', () {
        final weapon = CharacterEquipmentService.getAvailableMeleeWeapons(
          Character(
            info: const CharacterInfo(characterClassId: 'warrior'),
            classSelection: CharacterClassSelection(
              additionalWeaponGroups: [WeaponGroup.heavyBlades],
            ),
          ),
        ).firstWhere((weapon) => weapon.name == 'Greatsword');

        expect(
          CharacterEquipmentService.hasStrengthRequirementWarning(weapon, 2),
          isTrue,
        );
      });

      test('returns false when Strength meets minimum', () {
        final weapon = CharacterEquipmentService.getAvailableMeleeWeapons(
          Character(
            info: const CharacterInfo(characterClassId: 'warrior'),
            classSelection: CharacterClassSelection(
              additionalWeaponGroups: [WeaponGroup.heavyBlades],
            ),
          ),
        ).firstWhere((weapon) => weapon.name == 'Greatsword');

        expect(
          CharacterEquipmentService.hasStrengthRequirementWarning(weapon, 3),
          isFalse,
        );
      });

      test('returns false when weapon has no minimum Strength', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final staff = CharacterEquipmentService.getAvailableMeleeWeapons(
          character,
        ).firstWhere((weapon) => weapon.name == 'Staff');

        expect(
          CharacterEquipmentService.hasStrengthRequirementWarning(staff, 0),
          isFalse,
        );
      });

      test('gets Strength including bonuses', () {
        final character = Character(
          attributes: [
            ...Character().attributes.where(
              (attribute) => attribute.name != 'STRENGTH',
            ),
            const CharacterAttribute(
              name: 'STRENGTH',
              baseValue: 1,
              bonuses: {'Background': 2},
            ),
          ],
        );

        expect(CharacterEquipmentService.getStrength(character), 3);
      });
    });

    group('starting money', () {
      test('converts 50 SC + 3d6 result to copper coins', () {
        final money = CharacterEquipmentService.createStartingMoney(12);

        expect(money.totalCopperCoins, 6200);
        expect(money.goldCoins, 0);
        expect(money.silverCoins, 62);
        expect(money.copperCoins, 0);
      });

      test('accepts minimum 3d6 result', () {
        final money = CharacterEquipmentService.createStartingMoney(3);

        expect(money.totalCopperCoins, 5300);
      });

      test('accepts maximum 3d6 result', () {
        final money = CharacterEquipmentService.createStartingMoney(18);

        expect(money.totalCopperCoins, 6800);
      });

      test('rejects a result below 3d6 minimum', () {
        expect(
          () => CharacterEquipmentService.createStartingMoney(2),
          throwsArgumentError,
        );
      });

      test('rejects a result above 3d6 maximum', () {
        expect(
          () => CharacterEquipmentService.createStartingMoney(19),
          throwsArgumentError,
        );
      });
    });

    group('addMandatoryStartingEquipment', () {
      test('adds and equips Heavy Leather Armour for Warrior', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        final armor = result.inventory.armors.firstWhere(
          (item) => item.name == 'Heavy Leather Armour',
        );

        expect(result.equipment.equippedArmorId, armor.id);
      });

      test('does not duplicate Mage starting equipment', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final firstResult =
            CharacterEquipmentService.addMandatoryStartingEquipment(character);

        final secondResult =
            CharacterEquipmentService.addMandatoryStartingEquipment(
              firstResult,
            );

        expect(
          secondResult.inventory.meleeWeapons
              .where((weapon) => weapon.name == 'Staff')
              .length,
          1,
        );

        expect(
          secondResult.inventory.miscellaneousItems.length,
          firstResult.inventory.miscellaneousItems.length,
        );
      });

      test('adds and equips Medium Shield when talent is selected', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
          classSelection: CharacterClassSelection(
            powerSelections: {
              'warrior_initial_talents': ['weapon_and_shield_style'],
            },
          ),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        final shield = result.inventory.shields.firstWhere(
          (item) => item.name == 'Medium Shield',
        );

        expect(result.equipment.equippedShieldId, shield.id);
      });

      test('adds and equips Light Leather Armour for Rogue', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'rogue'),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        final armor = result.inventory.armors.firstWhere(
          (item) => item.name == 'Light Leather Armour',
        );

        expect(result.equipment.equippedArmorId, armor.id);
      });

      test('adds common starting items', () {
        final character = Character();

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        final itemNames = result.inventory.miscellaneousItems
            .map((item) => item.name)
            .toList();

        expect(itemNames, contains('Backpack'));
        expect(itemNames, contains("Traveller's Clothes"));
        expect(itemNames, contains('Waterskin'));
      });

      test('does not add duplicate starting items', () {
        final character = Character();

        final firstResult =
            CharacterEquipmentService.addMandatoryStartingEquipment(character);

        final secondResult =
            CharacterEquipmentService.addMandatoryStartingEquipment(
              firstResult,
            );

        expect(
          secondResult.inventory.miscellaneousItems.length,
          firstResult.inventory.miscellaneousItems.length,
        );
      });

      test('adds and equips Mage Staff', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        final staff = result.inventory.meleeWeapons.firstWhere(
          (weapon) => weapon.name == 'Staff',
        );

        expect(result.equipment.equippedMeleeWeaponId, staff.id);
      });
    });

    group('addSelectedWeapon', () {
      test('adds melee weapon without ammunition', () {
        final character = Character();

        final result = CharacterEquipmentService.addSelectedWeapon(
          character,
          EquipmentCatalog.meleeWeapons.firstWhere(
            (weapon) => weapon.name == 'Dagger',
          ),
        );

        expect(
          result.inventory.meleeWeapons.any(
            (weapon) => weapon.name == 'Dagger',
          ),
          isTrue,
        );
        expect(result.inventory.ammunitionStorage.stacks, isEmpty);
      });

      test('adds 20 arrows with Shortbow', () {
        final character = Character();

        final result = CharacterEquipmentService.addSelectedWeapon(
          character,
          EquipmentCatalog.rangedWeapons.firstWhere(
            (weapon) => weapon.name == 'Shortbow',
          ),
        );

        expect(result.inventory.ammunitionStorage.stacks, hasLength(1));
        expect(
          result.inventory.ammunitionStorage.stacks.first.ammunition.name,
          'Arrows',
        );
        expect(result.inventory.ammunitionStorage.stacks.first.quantity, 20);
      });

      test('adds 20 bolts with Crossbow', () {
        final character = Character();

        final result = CharacterEquipmentService.addSelectedWeapon(
          character,
          EquipmentCatalog.rangedWeapons.firstWhere(
            (weapon) => weapon.name == 'Crossbow',
          ),
        );

        expect(
          result.inventory.ammunitionStorage.stacks.first.ammunition.name,
          'Bolts',
        );
        expect(result.inventory.ammunitionStorage.stacks.first.quantity, 20);
      });

      test('does not duplicate ammunition for multiple bows', () {
        var character = Character();

        character = CharacterEquipmentService.addSelectedWeapon(
          character,
          EquipmentCatalog.rangedWeapons.firstWhere(
            (weapon) => weapon.name == 'Shortbow',
          ),
        );

        character = CharacterEquipmentService.addSelectedWeapon(
          character,
          EquipmentCatalog.rangedWeapons.firstWhere(
            (weapon) => weapon.name == 'Longbow',
          ),
        );

        expect(character.inventory.rangedWeapons, hasLength(2));
        expect(character.inventory.ammunitionStorage.stacks, hasLength(1));
      });

      test('does not add ammunition for Javelin', () {
        final character = Character();

        final result = CharacterEquipmentService.addSelectedWeapon(
          character,
          EquipmentCatalog.rangedWeapons.firstWhere(
            (weapon) => weapon.name == 'Javelin',
          ),
        );

        expect(result.inventory.rangedWeapons, hasLength(1));
        expect(result.inventory.ammunitionStorage.stacks, isEmpty);
      });
    });
    group('getStrength', () {
      test('returns 0 when the character has no Strength', () {
        final character = Character(
          attributes: Character().attributes
              .where((attribute) => attribute.name != 'STRENGTH')
              .toList(),
        );

        expect(CharacterEquipmentService.getStrength(character), 0);
      });
    });

    group('getStartingAmmunition', () {
      test('returns bolts for Crossbow, arrows for other bows', () {
        expect(
          CharacterEquipmentService.getStartingAmmunition(
            rangedWeapon('Crossbow'),
          )?.catalogId,
          'bolts',
        );
        expect(
          CharacterEquipmentService.getStartingAmmunition(
            rangedWeapon('Shortbow'),
          )?.catalogId,
          'arrows',
        );
      });

      test('returns nothing for Javelin', () {
        expect(
          CharacterEquipmentService.getStartingAmmunition(
            rangedWeapon('Javelin'),
          ),
          isNull,
        );
      });
    });

    group('addAndEquipSelectedWeapon', () {
      test('equips a melee weapon', () {
        final result = CharacterEquipmentService.addAndEquipSelectedWeapon(
          Character(),
          meleeWeapon('Dagger'),
        );

        expect(
          result.equipment.equippedMeleeWeaponId,
          result.inventory.meleeWeapons
              .firstWhere((weapon) => weapon.catalogId == 'dagger')
              .id,
        );
        expect(
          CharacterEquipmentService.ownsWeapon(result, meleeWeapon('Dagger')),
          isTrue,
        );
      });

      test('equips a bow with its arrows', () {
        final result = CharacterEquipmentService.addAndEquipSelectedWeapon(
          Character(),
          rangedWeapon('Shortbow'),
        );

        expect(
          result.equipment.equippedRangedWeaponId,
          result.inventory.rangedWeapons.single.id,
        );
        expect(
          result.equipment.equippedAmmunitionId,
          result.inventory.ammunitionStorage.stacks.single.id,
        );
      });

      test('keeps equipped ammunition for Javelin', () {
        var character = CharacterEquipmentService.addAndEquipSelectedWeapon(
          Character(),
          rangedWeapon('Shortbow'),
        );
        final arrowsId = character.equipment.equippedAmmunitionId;

        character = CharacterEquipmentService.addAndEquipSelectedWeapon(
          character,
          rangedWeapon('Javelin'),
        );

        expect(character.equipment.equippedAmmunitionId, arrowsId);
        expect(
          character.equipment.equippedRangedWeaponId,
          character.inventory.rangedWeapons.last.id,
        );
      });
    });

    group('buyArmor', () {
      test('buys, equips and pays for armour', () {
        final armor = catalogArmor('light_leather_armour');
        final character = withMoney(Character(), 2000);

        final result = CharacterEquipmentService.buyArmor(character, armor);

        expect(result.inventory.armors, hasLength(1));
        expect(
          result.equipment.equippedArmorId,
          result.inventory.armors.single.id,
        );
        expect(result.money.totalCopperCoins, 2000 - armor.cost);
      });

      test('does nothing without enough money', () {
        final armor = catalogArmor('light_leather_armour');
        final character = withMoney(Character(), armor.cost - 1);

        expect(
          CharacterEquipmentService.buyArmor(character, armor),
          same(character),
        );
      });

      test('does nothing when the armour is already owned', () {
        final armor = catalogArmor('light_leather_armour');
        final character = CharacterEquipmentService.buyArmor(
          withMoney(Character(), armor.cost * 2),
          armor,
        );

        expect(
          CharacterEquipmentService.buyArmor(character, armor),
          same(character),
        );
      });
    });

    group('buyShield', () {
      test('buys, equips and pays for a shield', () {
        final shield = catalogShield('light_shield');
        final character = withMoney(Character(), 2000);

        final result = CharacterEquipmentService.buyShield(character, shield);

        expect(
          result.equipment.equippedShieldId,
          result.inventory.shields.single.id,
        );
        expect(result.money.totalCopperCoins, 2000 - shield.cost);
      });

      test('does nothing when the shield is already owned', () {
        final shield = catalogShield('light_shield');
        final character = CharacterEquipmentService.buyShield(
          withMoney(Character(), shield.cost * 2),
          shield,
        );

        expect(
          CharacterEquipmentService.buyShield(character, shield),
          same(character),
        );
      });
    });

    group('changeAmmunitionQuantity', () {
      test('unit cost is the pack price divided by 20, rounded up', () {
        expect(CharacterEquipmentService.getAmmunitionUnitCost('arrows'), 10);
        expect(CharacterEquipmentService.getAmmunitionUnitCost('bolts'), 15);
      });

      test('first purchase buys and equips a pack of 20', () {
        final result = CharacterEquipmentService.changeAmmunitionQuantity(
          withMoney(Character(), 1000),
          'arrows',
          1,
        );

        final stack = result.inventory.ammunitionStorage.stacks.single;

        expect(stack.quantity, 20);
        expect(stack.purchasedQuantity, 20);
        expect(result.equipment.equippedAmmunitionId, stack.id);
        expect(result.money.totalCopperCoins, 800);
      });

      test('next purchase buys one unit', () {
        var character = withMoney(Character(), 1000);
        character = CharacterEquipmentService.changeAmmunitionQuantity(
          character,
          'bolts',
          1,
        );

        expect(
          CharacterEquipmentService.getNextAmmunitionPurchaseQuantity(
            character,
            'bolts',
          ),
          1,
        );

        character = CharacterEquipmentService.changeAmmunitionQuantity(
          character,
          'bolts',
          1,
        );

        expect(
          character.inventory.ammunitionStorage.stacks.single.quantity,
          21,
        );
        expect(character.money.totalCopperCoins, 1000 - 300 - 15);
      });

      test('selling refunds one unit and removes an empty stack', () {
        var character = CharacterEquipmentService.changeAmmunitionQuantity(
          withMoney(Character(), 200),
          'arrows',
          1,
        );

        for (var i = 0; i < 20; i++) {
          character = CharacterEquipmentService.changeAmmunitionQuantity(
            character,
            'arrows',
            -1,
          );
        }

        expect(character.inventory.ammunitionStorage.stacks, isEmpty);
        expect(character.equipment.equippedAmmunitionId, isNull);
        expect(character.money.totalCopperCoins, 200);
      });

      test('free ammunition cannot be sold', () {
        final character = CharacterEquipmentService.addSelectedWeapon(
          Character(),
          rangedWeapon('Shortbow'),
        );

        expect(
          CharacterEquipmentService.changeAmmunitionQuantity(
            character,
            'arrows',
            -1,
          ),
          same(character),
        );
      });

      test('buying onto free ammunition counts only the bought units', () {
        var character = CharacterEquipmentService.addSelectedWeapon(
          withMoney(Character(), 1000),
          rangedWeapon('Shortbow'),
        );

        character = CharacterEquipmentService.changeAmmunitionQuantity(
          character,
          'arrows',
          1,
        );

        final stack = character.inventory.ammunitionStorage.stacks.single;

        expect(stack.quantity, 40);
        expect(stack.purchasedQuantity, 20);
      });

      test('does nothing without enough money', () {
        final character = withMoney(Character(), 199);

        expect(
          CharacterEquipmentService.changeAmmunitionQuantity(
            character,
            'arrows',
            1,
          ),
          same(character),
        );
      });
    });

    group('changeMiscellaneousItemQuantity', () {
      final whistle = EquipmentCatalog.otherEquipment['travel_and_adventure']!
          .firstWhere((item) => item.catalogId == 'whistle');

      test('buys and sells back one item at full price', () {
        var character = withMoney(Character(), 5000);

        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          whistle,
          1,
        );
        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          whistle,
          1,
        );

        expect(
          CharacterEquipmentService.getMiscellaneousItemQuantity(
            character,
            'whistle',
          ),
          2,
        );
        expect(character.money.totalCopperCoins, 5000 - 2 * whistle.cost!);

        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          whistle,
          -1,
        );
        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          whistle,
          -1,
        );

        expect(character.inventory.miscellaneousItems, isEmpty);
        expect(character.money.totalCopperCoins, 5000);
      });

      test('does nothing without enough money', () {
        final character = withMoney(Character(), whistle.cost! - 1);

        expect(
          CharacterEquipmentService.changeMiscellaneousItemQuantity(
            character,
            whistle,
            1,
          ),
          same(character),
        );
      });

      test('cannot sell an item the character does not have', () {
        final character = withMoney(Character(), 0);

        expect(
          CharacterEquipmentService.changeMiscellaneousItemQuantity(
            character,
            whistle,
            -1,
          ),
          same(character),
        );
      });
    });
  });
}

Character withMoney(Character character, int copperCoins) {
  return character.copyWith(
    money: CharacterMoney(totalCopperCoins: copperCoins),
  );
}

MeleeWeapon meleeWeapon(String name) {
  return EquipmentCatalog.meleeWeapons.firstWhere(
    (weapon) => weapon.name == name,
  );
}

RangedWeapon rangedWeapon(String name) {
  return EquipmentCatalog.rangedWeapons.firstWhere(
    (weapon) => weapon.name == name,
  );
}

Armor catalogArmor(String catalogId) {
  return EquipmentCatalog.armors.firstWhere(
    (armor) => armor.catalogId == catalogId,
  );
}

Shield catalogShield(String catalogId) {
  return EquipmentCatalog.shields.firstWhere(
    (shield) => shield.catalogId == catalogId,
  );
}
