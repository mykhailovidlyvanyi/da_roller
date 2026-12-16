//test/services/character_equipment_service_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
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
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';

import '../helpers/weapon_proficiencies.dart';

void main() {
  group('CharacterEquipmentService', () {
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
        expect(armor.strain, 2);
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
        final weapon = meleeWeapon('Greatsword');

        expect(
          CharacterEquipmentService.hasStrengthRequirementWarning(weapon, 2),
          isTrue,
        );
      });

      test('returns false when Strength meets minimum', () {
        final weapon = meleeWeapon('Greatsword');

        expect(
          CharacterEquipmentService.hasStrengthRequirementWarning(weapon, 3),
          isFalse,
        );
      });

      test('returns false when weapon has no minimum Strength', () {
        final staff = meleeWeapon('Staff');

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
      test('adds Heavy Leather Armour for Warrior', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'warrior'),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        expect(result.inventory.armors.single.name, 'Heavy Leather Armour');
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

      test('adds Medium Shield when talent is selected', () {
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

        expect(result.inventory.shields.single.name, 'Medium Shield');
      });

      test('adds Light Leather Armour for Rogue', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'rogue'),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        expect(result.inventory.armors.single.name, 'Light Leather Armour');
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

      test('adds Mage Staff', () {
        final character = Character(
          info: const CharacterInfo(characterClassId: 'mage'),
        );

        final result = CharacterEquipmentService.addMandatoryStartingEquipment(
          character,
        );

        expect(
          result.inventory.meleeWeapons.map((weapon) => weapon.catalogId),
          contains('staff'),
        );
      });
    });

    group('equipBestGear', () {
      Character armed({
        String classId = 'warrior',
        bool shieldStyle = false,
        List<MeleeWeapon> melee = const [],
        List<RangedWeapon> ranged = const [],
        List<String> shields = const [],
      }) {
        return CharacterEquipmentService.equipBestGear(
          Character(
            info: CharacterInfo(characterClassId: classId),
            classSelection: CharacterClassSelection(
              powerSelections: {
                if (shieldStyle)
                  'warrior_initial_talents': ['weapon_and_shield_style'],
              },
            ),
            inventory: CharacterInventory(
              meleeWeapons: melee,
              rangedWeapons: ranged,
              shields: [for (final id in shields) catalogShield(id)],
            ),
          ),
        );
      }

      String? equippedMelee(Character character) => character
          .inventory
          .meleeWeapons
          .where((item) => item.id == character.equipment.equippedMeleeWeaponId)
          .firstOrNull
          ?.name;

      String? equippedRanged(Character character) => character
          .inventory
          .rangedWeapons
          .where(
            (item) => item.id == character.equipment.equippedRangedWeaponId,
          )
          .firstOrNull
          ?.name;

      String? equippedThrown(Character character) =>
          character.equippedThrownWeapon?.name;

      String? equippedShield(Character character) => character.inventory.shields
          .where((item) => item.id == character.equipment.equippedShieldId)
          .firstOrNull
          ?.catalogId;

      test('a Mage always wields the Staff', () {
        final result = armed(
          classId: 'mage',
          melee: [meleeWeapon('Greatsword'), meleeWeapon('Staff')],
          shields: ['light_shield'],
        );

        expect(equippedMelee(result), 'Staff');
        expect(equippedShield(result), 'light_shield');
      });

      test('a Mage with the Staff has the bow put away, so the Arcane '
          'Lance is used', () {
        final result = armed(
          classId: 'mage',
          melee: [meleeWeapon('Staff')],
          ranged: [rangedWeapon('Shortbow')],
        );

        expect(equippedRanged(result), 'Shortbow');
        expect(result.rangedWeaponInHands, EquipmentCatalog.arcaneLance);
      });

      test('a bow is drawn when there is nothing for the main hand', () {
        final result = armed(
          ranged: [rangedWeapon('Shortbow')],
          shields: ['light_shield'],
        );

        expect(equippedRanged(result), 'Shortbow');
        expect(equippedShield(result), 'light_shield');
        expect(result.isBowInHands, isTrue);
      });

      test('Weapon and Shield Style keeps the shield and a one-handed '
          'weapon', () {
        final result = armed(
          shieldStyle: true,
          melee: [meleeWeapon('Greatsword'), meleeWeapon('Shortsword')],
          shields: ['light_shield', 'heavy_shield'],
        );

        expect(equippedMelee(result), 'Shortsword');
        expect(equippedShield(result), 'heavy_shield');
      });

      test('Weapon and Shield Style without a shield equips the best '
          'weapon', () {
        final result = armed(
          shieldStyle: true,
          melee: [meleeWeapon('Shortsword'), meleeWeapon('Greatsword')],
        );

        expect(equippedMelee(result), 'Greatsword');
      });

      test('a two-handed melee weapon leaves the shield off', () {
        final result = armed(
          melee: [meleeWeapon('Shortsword'), meleeWeapon('Greatsword')],
          shields: ['heavy_shield'],
        );

        expect(equippedMelee(result), 'Greatsword');
        expect(result.equipment.equippedShieldId, isNull);
      });

      test('a cavalry lance is not equipped, as a new character is on '
          'foot', () {
        final result = armed(
          melee: [meleeWeapon('Heavy Mounted Lance'), meleeWeapon('Mace')],
        );

        expect(equippedMelee(result), 'Mace');
      });

      test('a one-handed best weapon is used with the shield', () {
        final result = armed(
          melee: [meleeWeapon('Shortsword'), meleeWeapon('Longsword')],
          shields: ['heavy_shield'],
        );

        expect(equippedMelee(result), 'Longsword');
        expect(equippedShield(result), 'heavy_shield');
      });

      test('a bow goes next to the weapon and the shield, put away', () {
        final result = armed(
          melee: [meleeWeapon('Longsword')],
          ranged: [rangedWeapon('Shortbow'), rangedWeapon('Crossbow')],
          shields: ['heavy_shield'],
        );

        expect(equippedMelee(result), 'Longsword');
        expect(equippedRanged(result), 'Crossbow');
        expect(equippedShield(result), 'heavy_shield');
        expect(result.isBowInHands, isFalse);
      });

      test('a thrown weapon goes to the main hand without a melee one', () {
        final ranged = [rangedWeapon('Crossbow'), rangedWeapon('Throwing Axe')];
        final thrower = armed(ranged: ranged, shields: ['heavy_shield']);

        expect(equippedThrown(thrower), 'Throwing Axe');
        expect(equippedRanged(thrower), 'Crossbow');
        expect(equippedShield(thrower), 'heavy_shield');
        expect(thrower.isBowInHands, isFalse);

        final fighter = armed(melee: [meleeWeapon('Dagger')], ranged: ranged);

        expect(equippedMelee(fighter), 'Dagger');
        expect(equippedThrown(fighter), isNull);
      });

      test('on equal damage a one-handed weapon wins', () {
        // Both deal at most 12.
        final result = armed(
          melee: [meleeWeapon('Military Fork'), meleeWeapon('Longsword')],
        );

        expect(equippedMelee(result), 'Longsword');
      });

      test('on equal damage and hands the higher attack bonus wins', () {
        final result = armed(
          melee: [
            MeleeWeapon(name: 'Plain', damageDice: 2),
            MeleeWeapon(name: 'Accurate', damageDice: 2, attackBonus: 1),
          ],
        );

        expect(equippedMelee(result), 'Accurate');
      });

      test('one-handed beats a higher attack bonus on equal damage', () {
        final result = armed(
          melee: [
            MeleeWeapon(
              name: 'Two-handed',
              damageDice: 2,
              attackBonus: 2,
              isTwoHanded: true,
            ),
            MeleeWeapon(name: 'One-handed', damageDice: 2),
          ],
        );

        expect(equippedMelee(result), 'One-handed');
      });

      test('equips the weapons with the highest maximum damage', () {
        final character = Character(
          inventory: CharacterInventory(
            meleeWeapons: [
              meleeWeapon('Dagger'),
              meleeWeapon('Greatsword'),
              meleeWeapon('Shortsword'),
            ],
            rangedWeapons: [
              rangedWeapon('Shortbow'),
              rangedWeapon('Crossbow'),
              rangedWeapon('Longbow'),
            ],
          ),
        );

        final result = CharacterEquipmentService.equipBestGear(character);

        // Greatsword 3d6 = 18 beats Shortsword 1d6+2 = 8.
        expect(
          result.equipment.equippedMeleeWeaponId,
          character.inventory.meleeWeapons[1].id,
        );
        // Crossbow 2d6+1 = 13 beats Longbow 1d6+3 = 9.
        expect(
          result.equipment.equippedRangedWeaponId,
          character.inventory.rangedWeapons[1].id,
        );
      });

      test('equips the first of equally strong weapons', () {
        final character = Character(
          inventory: CharacterInventory(
            meleeWeapons: [meleeWeapon('Rapier'), meleeWeapon('Spear')],
          ),
        );

        final result = CharacterEquipmentService.equipBestGear(character);

        expect(
          result.equipment.equippedMeleeWeaponId,
          character.inventory.meleeWeapons.first.id,
        );
      });

      test('equips bolts for a crossbow', () {
        var character = withMoney(
          hero('warrior', [WeaponGroup.bows], strength: 1),
          1000,
        );
        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'arrows',
          1,
        );
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Crossbow'),
        );

        final result = CharacterEquipmentService.equipBestGear(character);
        final bolts = result.inventory.ammunitionStorage.stacks.singleWhere(
          (stack) => stack.ammunition.catalogId == 'bolts',
        );

        expect(result.equipment.equippedAmmunitionId, bolts.id);
      });

      test('equips arrows for a bow', () {
        var character = withMoney(
          hero('warrior', [WeaponGroup.bows], strength: 1),
          1000,
        );
        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'bolts',
          1,
        );
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Longbow'),
        );

        final result = CharacterEquipmentService.equipBestGear(character);
        final arrows = result.inventory.ammunitionStorage.stacks.singleWhere(
          (stack) => stack.ammunition.catalogId == 'arrows',
        );

        expect(result.equipment.equippedAmmunitionId, arrows.id);
      });

      test('equips no ammunition for a thrown weapon', () {
        var character = CharacterEquipmentService.changeAmmunitionPacks(
          withMoney(rogue(), 1000),
          'arrows',
          1,
        );
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Throwing Knife'),
        );

        final result = CharacterEquipmentService.equipBestGear(character);

        expect(
          result.equipment.equippedThrownWeaponId,
          result.inventory.rangedWeapons.single.id,
        );
        expect(result.equipment.equippedAmmunitionId, isNull);
      });

      test('equips the armour and shield with the highest rating', () {
        var character = withMoney(
          Character(info: const CharacterInfo(characterClassId: 'warrior')),
          100000,
        );
        for (final id in ['light_mail_armour', 'heavy_plate_armour']) {
          character = CharacterEquipmentService.buyArmor(
            character,
            catalogArmor(id),
          );
        }
        for (final id in ['heavy_shield', 'light_shield']) {
          character = CharacterEquipmentService.buyShield(
            character,
            catalogShield(id),
          );
        }

        final result = CharacterEquipmentService.equipBestGear(character);

        expect(
          result.inventory.armors
              .singleWhere(
                (armor) => armor.id == result.equipment.equippedArmorId,
              )
              .catalogId,
          'heavy_plate_armour',
        );
        expect(
          result.inventory.shields
              .singleWhere(
                (shield) => shield.id == result.equipment.equippedShieldId,
              )
              .catalogId,
          'heavy_shield',
        );
      });

      test('clears slots with nothing to equip, leaving the Fist', () {
        final character = Character().copyWith(
          equipment: const CharacterEquipment(
            equippedMeleeWeaponId: 'gone',
            equippedRangedWeaponId: 'gone',
            equippedAmmunitionId: 'gone',
            equippedArmorId: 'gone',
            equippedShieldId: 'gone',
          ),
        );

        final result = CharacterEquipmentService.equipBestGear(character);

        expect(result.equipment.equippedMeleeWeaponId, isNull);
        expect(result.equippedMeleeWeapon, EquipmentCatalog.fist);
        expect(result.equipment.equippedRangedWeaponId, isNull);
        expect(result.equipment.equippedAmmunitionId, isNull);
        expect(result.equipment.equippedArmorId, isNull);
        expect(result.equipment.equippedShieldId, isNull);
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

    group('equipBow', () {
      AmmunitionStack stack(String id, AmmunitionType? type, {int qty = 20}) =>
          AmmunitionStack(
            id: id,
            ammunition: Ammunition(name: id, type: type),
            quantity: qty,
          );

      RangedWeapon weapon(String id, AmmunitionType? type) => RangedWeapon(
        id: id,
        name: id,
        shortRange: 10,
        longRange: 20,
        reload: ReloadAction.minorAction,
        ammunitionType: type,
      );

      Character armed(List<AmmunitionStack> stacks, {String? equippedStack}) =>
          Character(
            inventory: CharacterInventory(
              rangedWeapons: [
                weapon('bow', AmmunitionType.arrows),
                weapon('crossbow', AmmunitionType.bolts),
                weapon('knife', null),
              ],
              ammunitionStorage: AmmunitionStorage(stacks: stacks),
            ),
            equipment: CharacterEquipment(equippedAmmunitionId: equippedStack),
          );

      test('a bow equips arrows instead of bolts', () {
        final result = CharacterEquipmentService.equipBow(
          armed([
            stack('bolts', AmmunitionType.bolts),
            stack('arrows', AmmunitionType.arrows),
          ], equippedStack: 'bolts'),
          'bow',
        );

        expect(result.equipment.equippedRangedWeaponId, 'bow');
        expect(result.equipment.equippedAmmunitionId, 'arrows');
      });

      test('a crossbow equips bolts', () {
        final result = CharacterEquipmentService.equipBow(
          armed([
            stack('arrows', AmmunitionType.arrows),
            stack('bolts', AmmunitionType.bolts),
          ]),
          'crossbow',
        );

        expect(result.equipment.equippedAmmunitionId, 'bolts');
      });

      test('skips stacks that have run out', () {
        final result = CharacterEquipmentService.equipBow(
          armed([
            stack('empty', AmmunitionType.arrows, qty: 0),
            stack('full', AmmunitionType.arrows),
          ], equippedStack: 'empty'),
          'bow',
        );

        expect(result.equipment.equippedAmmunitionId, 'full');
      });

      test('keeps fitting ammunition already equipped', () {
        final result = CharacterEquipmentService.equipBow(
          armed([
            stack('first', AmmunitionType.arrows),
            stack('second', AmmunitionType.arrows),
          ], equippedStack: 'second'),
          'bow',
        );

        expect(result.equipment.equippedAmmunitionId, 'second');
      });

      test('keeps the equipped ammunition when none fits', () {
        final result = CharacterEquipmentService.equipBow(
          armed([stack('bolts', AmmunitionType.bolts)], equippedStack: 'bolts'),
          'bow',
        );

        expect(result.equipment.equippedRangedWeaponId, 'bow');
        expect(result.equipment.equippedAmmunitionId, 'bolts');
      });

      test('unequips the weapon and keeps the ammunition', () {
        final character = CharacterEquipmentService.equipBow(
          armed([stack('arrows', AmmunitionType.arrows)]),
          'bow',
        );

        final result = CharacterEquipmentService.equipBow(character, null);

        expect(result.equipment.equippedRangedWeaponId, isNull);
        expect(result.equipment.equippedAmmunitionId, 'arrows');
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

    group('free starting weapons', () {
      test('Warrior chooses 3, Rogue 2, Mage 1', () {
        expect(
          CharacterEquipmentService.getFreeWeaponCount(
            hero('warrior', [WeaponGroup.brawling]),
          ),
          3,
        );
        expect(CharacterEquipmentService.getFreeWeaponCount(rogue()), 2);
        expect(
          CharacterEquipmentService.getFreeWeaponCount(
            hero('mage', [WeaponGroup.brawling, WeaponGroup.staves]),
          ),
          1,
        );
        expect(CharacterEquipmentService.getFreeWeaponCount(Character()), 0);
      });

      test('offers only weapons from proficient groups', () {
        final options = CharacterEquipmentService.getFreeWeaponOptions(rogue());

        expect(
          options.every(
            (weapon) => [
              WeaponGroup.bows,
              WeaponGroup.lightBlades,
              WeaponGroup.staves,
            ].contains(weapon.weaponGroup),
          ),
          isTrue,
        );
        expect(options.any((weapon) => weapon.catalogId == 'dagger'), isTrue);
        expect(options.any((weapon) => weapon.catalogId == 'mace'), isFalse);
      });

      test('does not offer Brawling weapons', () {
        final options = CharacterEquipmentService.getFreeWeaponOptions(rogue());

        expect(
          options.any((weapon) => weapon.weaponGroup == WeaponGroup.brawling),
          isFalse,
        );
        expect(
          CharacterEquipmentService.canChooseFreeWeapon(
            rogue(),
            EquipmentCatalog.meleeWeapons.firstWhere(
              (weapon) => weapon.catalogId == 'gauntlet',
            ),
          ),
          isFalse,
        );
      });

      test('offers proficiencies from any source, such as Background', () {
        final character = hero('warrior', [
          WeaponGroup.brawling,
          WeaponGroup.dueling,
        ]);

        expect(
          CharacterEquipmentService.getFreeWeaponOptions(character)
              .any((weapon) => weapon.catalogId == 'rapier'),
          isTrue,
        );
      });

      test('requires enough Strength', () {
        final greatsword = meleeWeapon('Greatsword');

        expect(
          CharacterEquipmentService.canChooseFreeWeapon(
            hero('warrior', [WeaponGroup.heavyBlades], strength: 2),
            greatsword,
          ),
          isFalse,
        );
        expect(
          CharacterEquipmentService.canChooseFreeWeapon(
            hero('warrior', [WeaponGroup.heavyBlades], strength: 3),
            greatsword,
          ),
          isTrue,
        );
      });

      test('does nothing for a weapon without proficiency', () {
        final character = rogue();

        expect(
          CharacterEquipmentService.chooseFreeWeapon(
            character,
            meleeWeapon('Mace'),
          ),
          same(character),
        );
      });

      test('Warrior can choose the same weapon 3 times, not 4', () {
        var character = hero('warrior', [WeaponGroup.lightBlades]);

        for (var i = 0; i < 3; i++) {
          character = CharacterEquipmentService.chooseFreeWeapon(
            character,
            meleeWeapon('Dagger'),
          );
        }

        expect(
          CharacterEquipmentService.getChosenFreeWeaponQuantity(
            character,
            'dagger',
          ),
          3,
        );
        expect(
          CharacterEquipmentService.getRemainingFreeWeaponCount(character),
          0,
        );
        expect(
          CharacterEquipmentService.chooseFreeWeapon(
            character,
            meleeWeapon('Dagger'),
          ),
          same(character),
        );
      });

      test('Rogue can choose 2 different weapons', () {
        var character = CharacterEquipmentService.chooseFreeWeapon(
          rogue(),
          meleeWeapon('Dagger'),
        );
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Shortbow'),
        );

        expect(character.startingWeaponIds, hasLength(2));
        expect(
          CharacterEquipmentService.canChooseFreeWeapon(
            character,
            meleeWeapon('Staff'),
          ),
          isFalse,
        );
      });

      test('step is complete only when all free weapons are chosen', () {
        var character = rogue().copyWith(startingMoneyRoll: 10);

        expect(CharacterEquipmentService.isStepComplete(character), isFalse);

        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          meleeWeapon('Dagger'),
        );

        expect(CharacterEquipmentService.isStepComplete(character), isFalse);

        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          meleeWeapon('Dagger'),
        );

        expect(CharacterEquipmentService.isStepComplete(character), isTrue);
      });

      test('step is not complete without the starting money roll', () {
        var character = CharacterEquipmentService.chooseFreeWeapon(
          hero('mage', [WeaponGroup.staves]),
          meleeWeapon('Staff'),
        );

        expect(CharacterEquipmentService.isStepComplete(character), isFalse);
      });

      test('no free weapon is required when none can be chosen', () {
        final character = hero('warrior', [
          WeaponGroup.heavyBlades,
        ], strength: -5).copyWith(startingMoneyRoll: 10);

        expect(
          CharacterEquipmentService.getRequiredFreeWeaponCount(character),
          0,
        );
        expect(CharacterEquipmentService.isStepComplete(character), isTrue);
      });

      test('the Mage Staff does not count as a free choice', () {
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          hero('mage', [WeaponGroup.brawling, WeaponGroup.staves]),
        );

        expect(
          CharacterEquipmentService.getRemainingFreeWeaponCount(character),
          1,
        );

        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          meleeWeapon('Staff'),
        );

        expect(
          character.inventory.meleeWeapons.where(
            (weapon) => weapon.catalogId == 'staff',
          ),
          hasLength(2),
        );
        expect(
          CharacterEquipmentService.getChosenFreeWeaponQuantity(
            character,
            'staff',
          ),
          1,
        );
      });

      test('counts the Mage Staff as given, not chosen', () {
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          hero('mage', [WeaponGroup.brawling, WeaponGroup.staves]),
        );

        expect(
          CharacterEquipmentService.getGivenWeaponQuantity(character, 'staff'),
          1,
        );

        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          meleeWeapon('Staff'),
        );

        expect(
          CharacterEquipmentService.getGivenWeaponQuantity(character, 'staff'),
          1,
        );
        expect(
          CharacterEquipmentService.getChosenFreeWeaponQuantity(
            character,
            'staff',
          ),
          1,
        );
      });

      test('each bow adds 20 arrows to one stack', () {
        var character = hero('warrior', [WeaponGroup.bows], strength: 1);

        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Shortbow'),
        );
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Longbow'),
        );

        final stack = character.inventory.ammunitionStorage.stacks.single;

        expect(stack.ammunition.catalogId, 'arrows');
        expect(stack.quantity, 40);
        expect(stack.purchasedQuantity, 0);
      });

      test('a crossbow adds 20 bolts', () {
        final character = CharacterEquipmentService.chooseFreeWeapon(
          hero('warrior', [WeaponGroup.bows], strength: 1),
          rangedWeapon('Crossbow'),
        );

        final stack = character.inventory.ammunitionStorage.stacks.single;

        expect(stack.ammunition.catalogId, 'bolts');
        expect(stack.quantity, 20);
      });

      test('a weapon that is not a bow adds no ammunition', () {
        final character = CharacterEquipmentService.chooseFreeWeapon(
          rogue(),
          rangedWeapon('Throwing Knife'),
        );

        expect(character.inventory.ammunitionStorage.stacks, isEmpty);
      });

      test('removing a bow takes back its 20 arrows', () {
        var character = CharacterEquipmentService.chooseFreeWeapon(
          rogue(),
          rangedWeapon('Shortbow'),
        );
        character = CharacterEquipmentService.chooseFreeWeapon(
          character,
          rangedWeapon('Shortbow'),
        );

        character = CharacterEquipmentService.removeFreeWeapon(
          character,
          'shortbow',
        );

        expect(character.inventory.rangedWeapons, hasLength(1));
        expect(
          character.inventory.ammunitionStorage.stacks.single.quantity,
          20,
        );

        character = CharacterEquipmentService.removeFreeWeapon(
          character,
          'shortbow',
        );

        expect(character.startingWeaponIds, isEmpty);
        expect(character.inventory.ammunitionStorage.stacks, isEmpty);
      });

      test('removing an equipped bow unequips it and its arrows', () {
        var character = CharacterEquipmentService.equipBestGear(
          CharacterEquipmentService.chooseFreeWeapon(
            rogue(),
            rangedWeapon('Shortbow'),
          ),
        );

        character = CharacterEquipmentService.removeFreeWeapon(
          character,
          'shortbow',
        );

        expect(character.equipment.equippedRangedWeaponId, isNull);
        expect(character.equipment.equippedAmmunitionId, isNull);
      });

      test('removing a bow keeps bought arrows', () {
        var character = CharacterEquipmentService.chooseFreeWeapon(
          withMoney(rogue(), 1000),
          rangedWeapon('Shortbow'),
        );
        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'arrows',
          1,
        );

        character = CharacterEquipmentService.removeFreeWeapon(
          character,
          'shortbow',
        );

        final stack = character.inventory.ammunitionStorage.stacks.single;

        expect(stack.quantity, 20);
        expect(stack.purchasedQuantity, 20);
      });

      test('removing an equipped melee weapon equips the Fist instead', () {
        var character = CharacterEquipmentService.equipBestGear(
          CharacterEquipmentService.chooseFreeWeapon(
            rogue(),
            meleeWeapon('Dagger'),
          ),
        );

        character = CharacterEquipmentService.removeFreeWeapon(
          character,
          'dagger',
        );

        expect(character.inventory.meleeWeapons, isEmpty);
        expect(character.equipment.equippedMeleeWeaponId, isNull);
        expect(character.equippedMeleeWeapon, EquipmentCatalog.fist);
      });

      test('does not remove a weapon that was not chosen for free', () {
        final character =
            CharacterEquipmentService.addMandatoryStartingEquipment(
              hero('mage', [WeaponGroup.brawling, WeaponGroup.staves]),
            );

        expect(
          CharacterEquipmentService.removeFreeWeapon(character, 'staff'),
          same(character),
        );
      });
    });

    group('buyArmor', () {
      test('buys and pays for armour', () {
        final armor = catalogArmor('light_leather_armour');
        final character = withMoney(Character(), 2000);

        final result = CharacterEquipmentService.buyArmor(character, armor);

        expect(result.inventory.armors, hasLength(1));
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

      test('buys a second copy', () {
        final armor = catalogArmor('light_leather_armour');
        var character = CharacterEquipmentService.buyArmor(
          withMoney(Character(), armor.cost * 2),
          armor,
        );

        character = CharacterEquipmentService.buyArmor(character, armor);

        expect(CharacterEquipmentService.getArmorQuantity(character, armor), 2);
        expect(character.money.totalCopperCoins, 0);
      });
    });

    group('buyShield', () {
      test('buys and pays for a shield', () {
        final shield = catalogShield('light_shield');
        final character = withMoney(Character(), 2000);

        final result = CharacterEquipmentService.buyShield(character, shield);

        expect(result.inventory.shields, hasLength(1));
        expect(result.money.totalCopperCoins, 2000 - shield.cost);
      });

      test('buys a second copy', () {
        final shield = catalogShield('light_shield');
        var character = CharacterEquipmentService.buyShield(
          withMoney(Character(), shield.cost * 2),
          shield,
        );

        character = CharacterEquipmentService.buyShield(character, shield);

        expect(
          CharacterEquipmentService.getShieldQuantity(character, shield),
          2,
        );
        expect(character.money.totalCopperCoins, 0);
      });

      test('does nothing without enough money', () {
        final shield = catalogShield('light_shield');
        final character = withMoney(Character(), shield.cost - 1);

        expect(
          CharacterEquipmentService.buyShield(character, shield),
          same(character),
        );
      });
    });

    group('sellArmor', () {
      test('sells bought armour at full price and unequips it', () {
        final armor = catalogArmor('light_leather_armour');
        final bought = CharacterEquipmentService.equipBestGear(
          CharacterEquipmentService.buyArmor(
            withMoney(hero('mage', [WeaponGroup.staves]), 2000),
            armor,
          ),
        );

        expect(CharacterEquipmentService.canSellArmor(bought, armor), isTrue);

        final result = CharacterEquipmentService.sellArmor(bought, armor);

        expect(result.inventory.armors, isEmpty);
        expect(result.equipment.equippedArmorId, isNull);
        expect(result.money.totalCopperCoins, 2000);
      });

      test('equips no other armour after selling the equipped one', () {
        final armor = catalogArmor('heavy_mail_armour');
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          withMoney(hero('warrior', [WeaponGroup.brawling]), 10000),
        );

        character = CharacterEquipmentService.equipBestGear(
          CharacterEquipmentService.buyArmor(character, armor),
        );
        character = CharacterEquipmentService.sellArmor(character, armor);

        expect(character.inventory.armors, hasLength(1));
        expect(character.equipment.equippedArmorId, isNull);
        expect(character.money.totalCopperCoins, 10000);
      });

      test('keeps the other armour equipped when it was not equipped', () {
        final armor = catalogArmor('light_leather_armour');
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          withMoney(hero('warrior', [WeaponGroup.brawling]), 2000),
        );
        final startingArmorId = character.inventory.armors.single.id;

        character = CharacterEquipmentService.buyArmor(character, armor);
        character = character.copyWith(
          equipment: character.equipment.copyWith(
            equippedArmorId: startingArmorId,
          ),
        );
        character = CharacterEquipmentService.sellArmor(character, armor);

        expect(character.equipment.equippedArmorId, startingArmorId);
      });

      test('cannot sell starting armour', () {
        final character =
            CharacterEquipmentService.addMandatoryStartingEquipment(
              hero('warrior', [WeaponGroup.brawling]),
            );
        final armor = catalogArmor('heavy_leather_armour');

        expect(
          CharacterEquipmentService.canSellArmor(character, armor),
          isFalse,
        );
        expect(
          CharacterEquipmentService.sellArmor(character, armor),
          same(character),
        );
      });

      test('cannot sell armour the character does not have', () {
        final character = Character();
        final armor = catalogArmor('light_leather_armour');

        expect(
          CharacterEquipmentService.sellArmor(character, armor),
          same(character),
        );
      });
    });

    group('sellShield', () {
      test('sells a bought shield at full price and unequips it', () {
        final shield = catalogShield('light_shield');
        final bought = CharacterEquipmentService.equipBestGear(
          CharacterEquipmentService.buyShield(
            withMoney(Character(), 2000),
            shield,
          ),
        );

        final result = CharacterEquipmentService.sellShield(bought, shield);

        expect(result.inventory.shields, isEmpty);
        expect(result.equipment.equippedShieldId, isNull);
        expect(result.money.totalCopperCoins, 2000);
      });

      test('cannot sell the shield from Weapon and Shield Style', () {
        final character =
            CharacterEquipmentService.addMandatoryStartingEquipment(
              Character(
                info: const CharacterInfo(characterClassId: 'warrior'),
                classSelection: CharacterClassSelection(
                  powerSelections: {
                    'warrior_initial_talents': ['weapon_and_shield_style'],
                  },
                ),
              ),
            );
        final shield = catalogShield('medium_shield');

        expect(
          CharacterEquipmentService.canSellShield(character, shield),
          isFalse,
        );
        expect(
          CharacterEquipmentService.sellShield(character, shield),
          same(character),
        );
      });

      test('can sell a bought shield next to the starting one', () {
        final shield = catalogShield('light_shield');
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          withMoney(
            Character(
              info: const CharacterInfo(characterClassId: 'warrior'),
              classSelection: CharacterClassSelection(
                powerSelections: {
                  'warrior_initial_talents': ['weapon_and_shield_style'],
                },
              ),
            ),
            2000,
          ),
        );
        final startingShieldId = character.inventory.shields.single.id;

        character = CharacterEquipmentService.buyShield(character, shield);
        character = CharacterEquipmentService.sellShield(character, shield);

        expect(character.inventory.shields.single.id, startingShieldId);
        expect(character.money.totalCopperCoins, 2000);
      });
    });

    group('extra copies of starting armour and shield', () {
      Character warriorWithShield(int money) {
        return CharacterEquipmentService.addMandatoryStartingEquipment(
          withMoney(
            Character(
              info: const CharacterInfo(characterClassId: 'warrior'),
              classSelection: CharacterClassSelection(
                powerSelections: {
                  'warrior_initial_talents': ['weapon_and_shield_style'],
                },
              ),
            ),
            money,
          ),
        );
      }

      test('buys extra copies of the starting armour', () {
        final armor = catalogArmor('heavy_leather_armour');
        var character = warriorWithShield(10000);

        character = CharacterEquipmentService.buyArmor(character, armor);
        character = CharacterEquipmentService.buyArmor(character, armor);

        expect(CharacterEquipmentService.getArmorQuantity(character, armor), 3);
        expect(character.money.totalCopperCoins, 10000 - 2 * armor.cost);
      });

      test('sells extra copies but always keeps the starting one', () {
        final armor = catalogArmor('heavy_leather_armour');
        var character = warriorWithShield(10000);
        final startingArmorId = character.inventory.armors.single.id;

        character = CharacterEquipmentService.buyArmor(character, armor);
        character = CharacterEquipmentService.sellArmor(character, armor);

        expect(character.inventory.armors.single.id, startingArmorId);
        expect(character.money.totalCopperCoins, 10000);
        expect(
          CharacterEquipmentService.sellArmor(character, armor),
          same(character),
        );
      });

      test('cannot buy extra starting armour without money', () {
        final armor = catalogArmor('heavy_leather_armour');
        final character = warriorWithShield(armor.cost - 1);

        expect(
          CharacterEquipmentService.buyArmor(character, armor),
          same(character),
        );
      });

      test('buys and sells extra copies of the starting shield', () {
        final shield = catalogShield('medium_shield');
        var character = warriorWithShield(10000);
        final startingShieldId = character.inventory.shields.single.id;

        character = CharacterEquipmentService.buyShield(character, shield);

        expect(
          CharacterEquipmentService.getShieldQuantity(character, shield),
          2,
        );

        character = CharacterEquipmentService.sellShield(character, shield);

        expect(character.inventory.shields.single.id, startingShieldId);
        expect(character.money.totalCopperCoins, 10000);
        expect(
          CharacterEquipmentService.sellShield(character, shield),
          same(character),
        );
      });

      test('other armour can be sold down to 0', () {
        final armor = catalogArmor('light_leather_armour');
        var character = warriorWithShield(10000);

        character = CharacterEquipmentService.buyArmor(character, armor);
        character = CharacterEquipmentService.buyArmor(character, armor);
        character = CharacterEquipmentService.sellArmor(character, armor);
        character = CharacterEquipmentService.sellArmor(character, armor);

        expect(CharacterEquipmentService.getArmorQuantity(character, armor), 0);
        expect(
          CharacterEquipmentService.canSellArmor(character, armor),
          isFalse,
        );
        expect(character.money.totalCopperCoins, 10000);
      });
    });

    group('changeAmmunitionPacks', () {
      test('a pack costs the catalog price', () {
        expect(CharacterEquipmentService.getAmmunitionPackCost('arrows'), 200);
        expect(CharacterEquipmentService.getAmmunitionPackCost('bolts'), 300);
      });

      test('buys a pack of 20', () {
        final result = CharacterEquipmentService.changeAmmunitionPacks(
          withMoney(Character(), 1000),
          'arrows',
          1,
        );

        final stack = result.inventory.ammunitionStorage.stacks.single;

        expect(stack.quantity, 20);
        expect(stack.purchasedQuantity, 20);
        expect(result.money.totalCopperCoins, 800);
      });

      test('every purchase buys a whole pack', () {
        var character = withMoney(Character(), 1000);

        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'bolts',
          1,
        );
        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'bolts',
          1,
        );

        expect(
          character.inventory.ammunitionStorage.stacks.single.quantity,
          40,
        );
        expect(
          CharacterEquipmentService.getAmmunitionPurchasedPacks(
            character,
            'bolts',
          ),
          2,
        );
        expect(character.money.totalCopperCoins, 1000 - 2 * 300);
      });

      test('sells a whole pack and removes an empty stack', () {
        var character = CharacterEquipmentService.changeAmmunitionPacks(
          withMoney(Character(), 200),
          'arrows',
          1,
        );
        character = character.copyWith(
          equipment: character.equipment.copyWith(
            equippedAmmunitionId:
                character.inventory.ammunitionStorage.stacks.single.id,
          ),
        );

        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'arrows',
          -1,
        );

        expect(character.inventory.ammunitionStorage.stacks, isEmpty);
        expect(character.equipment.equippedAmmunitionId, isNull);
        expect(character.money.totalCopperCoins, 200);
      });

      test('only whole packs can be bought or sold', () {
        final character = withMoney(Character(), 1000);

        expect(
          CharacterEquipmentService.changeAmmunitionPacks(
            character,
            'arrows',
            2,
          ),
          same(character),
        );
      });

      test('free ammunition cannot be sold', () {
        final character = CharacterEquipmentService.chooseFreeWeapon(
          rogue(),
          rangedWeapon('Shortbow'),
        );

        expect(
          CharacterEquipmentService.changeAmmunitionPacks(
            character,
            'arrows',
            -1,
          ),
          same(character),
        );
      });

      test('selling a pack keeps the free arrows from a bow', () {
        var character = CharacterEquipmentService.chooseFreeWeapon(
          withMoney(rogue(), 1000),
          rangedWeapon('Shortbow'),
        );

        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'arrows',
          1,
        );

        var stack = character.inventory.ammunitionStorage.stacks.single;

        expect(stack.quantity, 40);
        expect(stack.purchasedQuantity, 20);

        character = CharacterEquipmentService.changeAmmunitionPacks(
          character,
          'arrows',
          -1,
        );

        stack = character.inventory.ammunitionStorage.stacks.single;

        expect(stack.quantity, 20);
        expect(stack.purchasedQuantity, 0);
        expect(character.money.totalCopperCoins, 1000);
      });

      test('does nothing without enough money', () {
        final character = withMoney(Character(), 199);

        expect(
          CharacterEquipmentService.changeAmmunitionPacks(
            character,
            'arrows',
            1,
          ),
          same(character),
        );
      });
    });

    group('getPurchasableOtherEquipment', () {
      final offered = CharacterEquipmentService.getPurchasableOtherEquipment()
          .values
          .expand((items) => items)
          .toList();

      test('the starting money cap is 50 SC + 18 SC', () {
        expect(
          CharacterEquipmentService.maxStartingMoney,
          CharacterEquipmentService.createStartingMoney(18).totalCopperCoins,
        );
      });

      test('leaves out items nobody can afford, keeps the rest', () {
        expect(
          offered.every(
            (item) => item.cost! <= CharacterEquipmentService.maxStartingMoney,
          ),
          isTrue,
        );
        expect(offered.any((item) => item.catalogId == 'compass'), isFalse);
        expect(offered.any((item) => item.catalogId == 'whistle'), isTrue);
      });

      test('leaves out services such as lodging', () {
        expect(
          offered.any(
            (item) => EquipmentCatalog.serviceItemIds.contains(item.catalogId),
          ),
          isFalse,
        );
        expect(offered.any((item) => item.catalogId == 'bath'), isFalse);
        expect(
          offered.any((item) => item.catalogId == 'rations_1_week'),
          isTrue,
        );
      });

      test('leaves out household objects', () {
        expect(
          CharacterEquipmentService.getPurchasableOtherEquipment().keys,
          isNot(contains('household_objects')),
        );
        expect(offered.any((item) => item.catalogId == 'bench'), isFalse);
        expect(offered.any((item) => item.catalogId == 'oil_lamp'), isFalse);
      });

      test('hidden items stay in the catalog', () {
        final catalog = EquipmentCatalog.otherEquipment.values
            .expand((items) => items)
            .map((item) => item.catalogId)
            .toList();

        expect(catalog, containsAll(['compass', 'bath', 'spyglass', 'bench']));
        expect(
          EquipmentCatalog.otherEquipment['household_objects'],
          isNotEmpty,
        );
        expect(catalog, containsAll(EquipmentCatalog.serviceItemIds));
      });

      test('has no empty categories', () {
        expect(
          CharacterEquipmentService.getPurchasableOtherEquipment().values.every(
            (items) => items.isNotEmpty,
          ),
          isTrue,
        );
      });
    });

    group('free starting items', () {
      final backpack = EquipmentCatalog.otherEquipment['transport_and_storage']!
          .firstWhere((item) => item.catalogId == 'backpack');

      test('the free Backpack cannot be sold', () {
        final character =
            CharacterEquipmentService.addMandatoryStartingEquipment(
              withMoney(Character(), 5000),
            );

        expect(
          CharacterEquipmentService.canSellMiscellaneousItem(
            character,
            'backpack',
          ),
          isFalse,
        );
        expect(
          CharacterEquipmentService.changeMiscellaneousItemQuantity(
            character,
            backpack,
            -1,
          ),
          same(character),
        );
      });

      test('Traveller\'s Clothes follow the starting item rules', () {
        final clothes = EquipmentCatalog.otherEquipment['clothing']!.firstWhere(
          (item) => item.catalogId == 'travellers_clothes',
        );
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          withMoney(Character(), 5000),
        );

        expect(clothes.cost, 1200);
        expect(
          CharacterEquipmentService.getMiscellaneousItemQuantity(
            character,
            'travellers_clothes',
          ),
          1,
        );
        expect(
          CharacterEquipmentService.changeMiscellaneousItemQuantity(
            character,
            clothes,
            -1,
          ),
          same(character),
        );

        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          clothes,
          1,
        );

        expect(
          CharacterEquipmentService.getMiscellaneousItemQuantity(
            character,
            'travellers_clothes',
          ),
          2,
        );
        expect(character.money.totalCopperCoins, 5000 - 1200);
        expect(
          CharacterEquipmentService.canSellMiscellaneousItem(
            character,
            'travellers_clothes',
          ),
          isTrue,
        );
      });

      test('an extra Backpack can be bought and sold back', () {
        var character = CharacterEquipmentService.addMandatoryStartingEquipment(
          withMoney(Character(), 5000),
        );

        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          backpack,
          1,
        );

        expect(
          CharacterEquipmentService.getMiscellaneousItemQuantity(
            character,
            'backpack',
          ),
          2,
        );
        expect(character.money.totalCopperCoins, 5000 - backpack.cost!);

        character = CharacterEquipmentService.changeMiscellaneousItemQuantity(
          character,
          backpack,
          -1,
        );

        expect(
          CharacterEquipmentService.getMiscellaneousItemQuantity(
            character,
            'backpack',
          ),
          1,
        );
        expect(character.money.totalCopperCoins, 5000);
        expect(
          CharacterEquipmentService.changeMiscellaneousItemQuantity(
            character,
            backpack,
            -1,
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

    group('shield and weapons', () {
      Character holding({
        MeleeWeapon? melee,
        RangedWeapon? ranged,
        Shield? shield,
      }) {
        return Character(
          inventory: CharacterInventory(
            meleeWeapons: [?melee],
            rangedWeapons: [?ranged],
            shields: [?shield],
          ),
          equipment: CharacterEquipment(
            equippedMeleeWeaponId: melee?.id,
            equippedRangedWeaponId: ranged?.id,
            equippedShieldId: shield?.id,
          ),
        );
      }

      test('two-handed weapons cannot be used mounted, cavalry lances '
          'only mounted', () {
        expect(meleeWeapon('Greatsword').isUsable(isMounted: true), isFalse);
        expect(meleeWeapon('Greatsword').isUsable(isMounted: false), isTrue);
        expect(rangedWeapon('Longbow').isUsable(isMounted: true), isFalse);
        expect(rangedWeapon('Shortbow').isUsable(isMounted: true), isTrue);
        expect(rangedWeapon('Crossbow').isUsable(isMounted: true), isTrue);

        final lance = meleeWeapon('Mounted Lance');
        expect(lance.isUsable(isMounted: true), isTrue);
        expect(lance.isUsable(isMounted: false), isFalse);

        expect(meleeWeapon('Longsword').isUsable(isMounted: true), isTrue);
        expect(meleeWeapon('Longsword').isUsable(isMounted: false), isTrue);
      });

      test('bows, crossbows and two-handed weapons exclude a shield', () {
        expect(rangedWeapon('Shortbow').excludesShield, isTrue);
        expect(rangedWeapon('Longbow').excludesShield, isTrue);
        expect(rangedWeapon('Crossbow').excludesShield, isTrue);
        expect(meleeWeapon('Greatsword').excludesShield, isTrue);

        expect(rangedWeapon('Throwing Axe').excludesShield, isFalse);
        expect(rangedWeapon('Javelin').excludesShield, isFalse);
        expect(meleeWeapon('Longsword').excludesShield, isFalse);
      });

      Character withShield(Character character, Shield shield) =>
          CharacterEquipmentService.equipShield(
            character.copyWith(
              inventory: character.inventory.copyWith(shields: [shield]),
            ),
            shield.id,
          );

      test('equipping a shield takes off a greatsword but not a crossbow', () {
        final shield = catalogShield('heavy_shield');
        final crossbow = rangedWeapon('Crossbow');
        final result = withShield(
          holding(melee: meleeWeapon('Greatsword'), ranged: crossbow),
          shield,
        );

        expect(result.equipment.equippedShieldId, shield.id);
        expect(result.equipment.equippedMeleeWeaponId, isNull);
        expect(result.equipment.equippedRangedWeaponId, crossbow.id);
      });

      test('equipping a shield keeps a one-handed weapon', () {
        final shield = catalogShield('heavy_shield');
        final longsword = meleeWeapon('Longsword');
        final result = withShield(holding(melee: longsword), shield);

        expect(result.equipment.equippedShieldId, shield.id);
        expect(result.equipment.equippedMeleeWeaponId, longsword.id);
      });

      test('a bow keeps the shield', () {
        final shield = catalogShield('heavy_shield');
        final result = CharacterEquipmentService.takeOffShieldBlockedByWeapon(
          holding(ranged: rangedWeapon('Shortbow'), shield: shield),
        );

        expect(result.equipment.equippedShieldId, shield.id);
      });

      test('a thrown weapon takes the main hand and keeps the shield', () {
        final shield = catalogShield('heavy_shield');
        final javelin = rangedWeapon('Javelin');
        final hero = holding(melee: meleeWeapon('Longsword'), shield: shield);
        final result = CharacterEquipmentService.equipThrownWeapon(
          hero.copyWith(
            inventory: hero.inventory.copyWith(rangedWeapons: [javelin]),
          ),
          javelin.id,
        );

        expect(result.equipment.equippedThrownWeaponId, javelin.id);
        expect(result.equipment.equippedMeleeWeaponId, isNull);
        expect(result.equipment.equippedShieldId, shield.id);
      });

      test('a bow edited into a thrown weapon leaves the slot of the bow', () {
        final bow = rangedWeapon('Shortbow');
        final hero = holding(ranged: bow);
        final drawn = hero.copyWith(
          equipment: hero.equipment.copyWith(isBowInHands: true),
        );

        expect(
          CharacterEquipmentService.takeOffMisplacedWeapons(drawn).isBowInHands,
          isTrue,
        );

        final result = CharacterEquipmentService.takeOffMisplacedWeapons(
          drawn.copyWith(
            inventory: CharacterInventory(
              rangedWeapons: [
                RangedWeapon(
                  id: bow.id,
                  name: 'Dart',
                  shortRange: 5,
                  longRange: 10,
                  reload: ReloadAction.minorAction,
                ),
              ],
            ),
          ),
        );

        expect(result.equipment.equippedRangedWeaponId, isNull);
        expect(result.equipment.isBowInHands, isFalse);
      });

      test('a weapon edited to two-handed takes the shield off', () {
        final longsword = meleeWeapon('Longsword');
        final character = holding(
          melee: longsword,
          shield: catalogShield('heavy_shield'),
        );
        final twoHanded = MeleeWeapon(
          id: longsword.id,
          name: longsword.name,
          isTwoHanded: true,
        );

        final result = CharacterEquipmentService.takeOffShieldBlockedByWeapon(
          character.copyWith(
            inventory: character.inventory.copyWith(meleeWeapons: [twoHanded]),
          ),
        );

        expect(result.equipment.equippedShieldId, isNull);
        expect(result.equipment.equippedMeleeWeaponId, longsword.id);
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

Character hero(
  String characterClassId,
  List<WeaponGroup> proficiencies, {
  int strength = 0,
}) {
  return Character(
    info: CharacterInfo(characterClassId: characterClassId),
    weaponProficiencies: proficienciesOf(proficiencies),
    attributes: [
      ...Character().attributes.where(
        (attribute) => attribute.name != 'STRENGTH',
      ),
      CharacterAttribute(name: 'STRENGTH', baseValue: strength),
    ],
  );
}

Character rogue() {
  return hero('rogue', [
    WeaponGroup.bows,
    WeaponGroup.brawling,
    WeaponGroup.lightBlades,
    WeaponGroup.staves,
  ]);
}
