//test/data/l10n/equipment_name_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/models/character/character_inventory.dart';

void main() {
  final catalogIds = <String?>[
    ...EquipmentCatalog.commonStartingItems.map((item) => item.catalogId),
    ...EquipmentCatalog.armors.map((item) => item.catalogId),
    ...EquipmentCatalog.shields.map((item) => item.catalogId),
    ...EquipmentCatalog.meleeWeapons.map((item) => item.catalogId),
    ...EquipmentCatalog.rangedWeapons.map((item) => item.catalogId),
    for (final items in EquipmentCatalog.otherEquipment.values)
      ...items.map((item) => item.catalogId),
    EquipmentCatalog.arrows.catalogId,
    EquipmentCatalog.bolts.catalogId,
    ...CharacterInventory().meleeWeapons.map((item) => item.catalogId),
  ];

  group('Equipment names', () {
    test('every catalog item has a catalogId', () {
      expect(catalogIds, everyElement(isNotNull));
    });

    test('every catalog item has a Ukrainian name', () {
      for (final catalogId in catalogIds) {
        expect(
          equipmentNameTranslations['uk']![catalogId],
          isNotNull,
          reason: '$catalogId has no uk name',
        );
      }
    });

    test('catalog ids of other equipment are unique', () {
      final ids = [
        for (final items in EquipmentCatalog.otherEquipment.values)
          ...items.map((item) => item.catalogId),
      ];

      expect(ids.toSet().length, ids.length);
    });

    for (final language in ['en', 'uk']) {
      test('every equipment category has a $language name', () {
        for (final categoryId in EquipmentCatalog.otherEquipment.keys) {
          expect(
            equipmentCategoryNameTranslations[language]![categoryId],
            isNotNull,
            reason: '$categoryId has no $language name',
          );
        }
      });
    }

    test('shows the translated name of a catalog item', () {
      expect(
        getEquipmentName(
          catalogId: 'longsword',
          name: 'Longsword',
          languageCode: 'uk',
        ),
        'Довгий меч',
      );
      expect(
        getEquipmentName(
          catalogId: 'longsword',
          name: 'Longsword',
          languageCode: 'en',
        ),
        'Longsword',
      );
    });

    test('shows the stored name of a player item', () {
      expect(
        getEquipmentName(
          catalogId: null,
          name: 'Grandpa Sword',
          languageCode: 'uk',
        ),
        'Grandpa Sword',
      );
    });
  });

  group('Edited equipment names', () {
    test('keeps the catalog item when the shown name is unchanged', () {
      final result = resolveEditedEquipmentName(
        catalogId: 'longsword',
        storedName: 'Longsword',
        editedName: 'Довгий меч',
        languageCode: 'uk',
      );

      expect(result.catalogId, 'longsword');
      expect(result.name, 'Longsword');
    });

    test('turns a renamed catalog item into a player item', () {
      final result = resolveEditedEquipmentName(
        catalogId: 'longsword',
        storedName: 'Longsword',
        editedName: 'Меч діда',
        languageCode: 'uk',
      );

      expect(result.catalogId, isNull);
      expect(result.name, 'Меч діда');
    });

    test('keeps a player item without a catalogId', () {
      final result = resolveEditedEquipmentName(
        catalogId: null,
        storedName: '',
        editedName: 'New Weapon',
        languageCode: 'uk',
      );

      expect(result.catalogId, isNull);
      expect(result.name, 'New Weapon');
    });
  });
}
