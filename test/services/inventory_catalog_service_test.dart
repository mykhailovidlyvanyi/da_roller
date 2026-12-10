//test/services/inventory_catalog_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/services/inventory_catalog_service.dart';

void main() {
  group('matchesQuery', () {
    test('matches any part of the name, ignoring case', () {
      expect(
        InventoryCatalogService.matchesQuery('Heavy Shield', 'SHI'),
        isTrue,
      );
      expect(
        InventoryCatalogService.matchesQuery('Heavy Shield', ' heavy '),
        isTrue,
      );
      expect(
        InventoryCatalogService.matchesQuery('Heavy Shield', 'mail'),
        isFalse,
      );
    });

    test('an empty query matches every name', () {
      expect(
        InventoryCatalogService.matchesQuery('Heavy Shield', '  '),
        isTrue,
      );
    });
  });

  group('pay', () {
    final purse = CharacterMoney(totalCopperCoins: 500);

    test('takes the amount from the purse', () {
      expect(InventoryCatalogService.pay(purse, 120)!.totalCopperCoins, 380);
      expect(InventoryCatalogService.pay(purse, 500)!.totalCopperCoins, 0);
    });

    test('refuses an amount the purse does not hold', () {
      expect(InventoryCatalogService.pay(purse, 501), isNull);
      expect(InventoryCatalogService.pay(purse, -1), isNull);
    });
  });

  group('created items', () {
    test('store the amount paid, not the catalog price', () {
      final catalogArmor = EquipmentCatalog.armors.first;
      final armor = InventoryCatalogService.createArmor(catalogArmor, 0);

      expect(armor.cost, 0);
      expect(armor.catalogId, catalogArmor.catalogId);
      expect(armor.armorRating, catalogArmor.armorRating);
      expect(armor.id, isNot(catalogArmor.id));

      final weapon = InventoryCatalogService.createMeleeWeapon(
        EquipmentCatalog.meleeWeapons.first,
        350,
      );
      expect(weapon.cost, 350);
    });

    test('a miscellaneous row keeps its quantity and the amount paid', () {
      final catalogItem = EquipmentCatalog.otherEquipment.values.first.first;
      final item = InventoryCatalogService.createMiscellaneousItem(
        catalogItem,
        quantity: 3,
        paid: 90,
      );

      expect(item.catalogId, catalogItem.catalogId);
      expect(item.quantity, 3);
      expect(item.cost, 90);
    });
  });

  test('miscellaneous items leave services out', () {
    final ids = InventoryCatalogService.miscellaneousItems.values
        .expand((items) => items)
        .map((item) => item.catalogId)
        .toSet();

    expect(ids, isNotEmpty);
    expect(ids.intersection(EquipmentCatalog.serviceItemIds), isEmpty);
  });

  group('addAmmunition', () {
    AmmunitionStack stack(String id, Ammunition ammunition, int quantity) =>
        AmmunitionStack(id: id, ammunition: ammunition, quantity: quantity);

    test('adds catalog ammunition to the stack of the same kind', () {
      final storage = AmmunitionStorage(
        stacks: [
          stack('bolts', EquipmentCatalog.bolts, 3),
          AmmunitionStack(
            id: 'arrows',
            ammunition: EquipmentCatalog.arrows,
            quantity: 5,
            purchasedQuantity: 5,
          ),
        ],
      );

      final updated = InventoryCatalogService.addAmmunition(
        storage,
        stack('new', EquipmentCatalog.arrows, 20),
      );

      expect(updated.stacks, hasLength(2));
      final arrows = updated.stacks.last;
      expect(arrows.id, 'arrows');
      expect(arrows.quantity, 25);
      expect(arrows.purchasedQuantity, 5);
    });

    test('keeps custom ammunition in its own stack', () {
      const custom = Ammunition(name: 'Silver Arrows');
      final storage = AmmunitionStorage(stacks: [stack('silver', custom, 4)]);

      final updated = InventoryCatalogService.addAmmunition(
        storage,
        stack('more', custom, 2),
      );

      expect(updated.stacks.map((stack) => stack.id), ['silver', 'more']);
    });
  });
}
