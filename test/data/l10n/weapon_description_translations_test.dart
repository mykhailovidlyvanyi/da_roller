//test/data/l10n/weapon_description_translations_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';

void main() {
  final weapons = <Weapon>[
    ...EquipmentCatalog.meleeWeapons,
    ...EquipmentCatalog.rangedWeapons,
    ...CharacterInventory().meleeWeapons,
  ];

  group('Weapon descriptions', () {
    for (final language in ['en', 'uk']) {
      test('every catalog weapon has a $language description', () {
        for (final weapon in weapons) {
          expect(
            weaponDescriptionTranslations[language]![weapon.catalogId],
            isNotNull,
            reason: '${weapon.catalogId} has no $language description',
          );
        }
      });
    }

    test('every described weapon is in the catalog', () {
      final catalogIds = weapons.map((weapon) => weapon.catalogId).toSet();

      for (final language in ['en', 'uk']) {
        expect(
          weaponDescriptionTranslations[language]!.keys.toSet(),
          catalogIds,
          reason: '$language has descriptions of unknown weapons',
        );
      }
    });

    test('falls back to English when a language has no description', () {
      expect(
        getCatalogWeaponDescription(catalogId: 'glaive', languageCode: 'de'),
        weaponDescriptionTranslations['en']!['glaive'],
      );
    });
  });

  group('Weapon details', () {
    test('show the catalog description when the player wrote none', () {
      expect(
        getWeaponDetails(catalogId: 'glaive', details: '', languageCode: 'uk'),
        weaponDescriptionTranslations['uk']!['glaive'],
      );
    });

    test('show the player text over the catalog description', () {
      expect(
        getWeaponDetails(
          catalogId: 'glaive',
          details: 'Notched blade',
          languageCode: 'uk',
        ),
        'Notched blade',
      );
    });

    test('unchanged catalog description is not stored', () {
      expect(
        resolveEditedWeaponDetails(
          catalogId: 'glaive',
          editedDetails: weaponDescriptionTranslations['uk']!['glaive']!,
          languageCode: 'uk',
        ),
        isEmpty,
      );
    });

    test('edited catalog description is stored', () {
      expect(
        resolveEditedWeaponDetails(
          catalogId: 'glaive',
          editedDetails: 'Notched blade',
          languageCode: 'uk',
        ),
        'Notched blade',
      );
    });

    test('a renamed weapon stores the description it showed', () {
      final shown = weaponDescriptionTranslations['uk']!['glaive']!;

      expect(
        resolveEditedWeaponDetails(
          catalogId: null,
          editedDetails: shown,
          languageCode: 'uk',
        ),
        shown,
      );
    });
  });

  group('Two-handed weapons', () {
    test('only weapons described as needing both hands are two-handed', () {
      final twoHandedIds = weapons
          .where((weapon) => weapon.isTwoHanded)
          .map((weapon) => weapon.catalogId)
          .toSet();

      expect(twoHandedIds, {
        'maul',
        'halberd',
        'military_fork',
        'glaive',
        'greatsword',
        'pike',
        'greataxe',
        'shortbow',
        'longbow',
        'crossbow',
      });
    });

    test('copies of catalog weapons stay two-handed', () {
      final glaive = EquipmentCatalog.meleeWeapons.firstWhere(
        (weapon) => weapon.catalogId == 'glaive',
      );
      final crossbow = EquipmentCatalog.rangedWeapons.firstWhere(
        (weapon) => weapon.catalogId == 'crossbow',
      );

      final glaiveCopy = CharacterEquipmentService.createMeleeWeapon(glaive);
      final crossbowCopy = CharacterEquipmentService.createRangedWeapon(
        crossbow,
      );

      expect(glaiveCopy.isTwoHanded, isTrue);
      expect(crossbowCopy.isTwoHanded, isTrue);
    });
  });
}
