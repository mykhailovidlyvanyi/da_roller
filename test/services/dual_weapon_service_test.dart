//test/services/dual_weapon_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';

import '../helpers/talents.dart';

void main() {
  final sword = MeleeWeapon(id: 'sword', name: 'Sword', minStrength: 1);
  final shortsword = MeleeWeapon(
    id: 'shortsword',
    name: 'Shortsword',
    minStrength: -1,
  );
  final dagger = MeleeWeapon(id: 'dagger', name: 'Dagger');
  final greatsword = MeleeWeapon(
    id: 'greatsword',
    name: 'Greatsword',
    isTwoHanded: true,
  );

  Character character({
    String? main = 'sword',
    String? offHand,
    String? shield,
    int strength = 1,
    bool hasTalent = true,
  }) => Character(
    attributes: [CharacterAttribute(name: 'STRENGTH', baseValue: strength)],
    inventory: CharacterInventory(
      meleeWeapons: [sword, shortsword, dagger, greatsword],
      shields: [Shield(id: 'shield', name: 'Shield', defenseBonus: 1, cost: 0)],
    ),
    equipment: CharacterEquipment(
      equippedMeleeWeaponId: main,
      equippedOffHandWeaponId: offHand,
      equippedShieldId: shield,
    ),
    talents: hasTalent
        ? talentUpTo(DualWeaponService.dualWeaponStyleId, TalentLevel.novice)
        : const [],
  );

  String? offHandOf(Character character) =>
      character.equipment.equippedOffHandWeaponId;

  group('offHandBlock', () {
    test('asks for 2 more Strength than the weapon needs', () {
      expect(DualWeaponService.requiredStrength(shortsword), 1);
      expect(
        DualWeaponService.offHandBlock(character(strength: 0), shortsword),
        OffHandBlock.notEnoughStrength,
      );
      expect(
        DualWeaponService.offHandBlock(character(strength: 1), shortsword),
        isNull,
      );
    });

    test('asks for no Strength when the weapon needs none', () {
      expect(
        DualWeaponService.offHandBlock(character(strength: -2), dagger),
        isNull,
      );
    });

    test('allows no two-handed weapon in either hand', () {
      expect(
        DualWeaponService.offHandBlock(character(), greatsword),
        OffHandBlock.twoHanded,
      );
      expect(
        DualWeaponService.offHandBlock(character(main: 'greatsword'), dagger),
        OffHandBlock.mainTwoHanded,
      );
    });

    test('needs another weapon in the main hand', () {
      expect(
        DualWeaponService.offHandBlock(character(main: null), dagger),
        OffHandBlock.noMainWeapon,
      );
      expect(
        DualWeaponService.offHandBlock(character(), sword),
        OffHandBlock.inMainHand,
      );
    });
  });

  group('equipOffHandWeapon', () {
    test('takes the weapon and takes the shield off', () {
      final updated = DualWeaponService.equipOffHandWeapon(
        character(shield: 'shield'),
        'dagger',
      );

      expect(offHandOf(updated), 'dagger');
      expect(updated.equipment.equippedShieldId, isNull);
    });

    test('changes nothing without the talent', () {
      final before = character(hasTalent: false, shield: 'shield');

      expect(
        DualWeaponService.equipOffHandWeapon(before, 'dagger'),
        same(before),
      );
    });
  });

  test('a shield takes the off-hand weapon off', () {
    final updated = CharacterEquipmentService.equipShield(
      character(offHand: 'dagger'),
      'shield',
    );

    expect(offHandOf(updated), isNull);
    expect(updated.equipment.equippedMeleeWeaponId, 'sword');
  });

  group('equipMainWeapon', () {
    test('keeps the off-hand weapon next to another one-handed weapon', () {
      final updated = DualWeaponService.equipMainWeapon(
        character(offHand: 'dagger'),
        'shortsword',
      );

      expect(offHandOf(updated), 'dagger');
    });

    test('frees the off hand for a two-handed weapon or an empty hand', () {
      for (final id in ['greatsword', null]) {
        final updated = DualWeaponService.equipMainWeapon(
          character(offHand: 'dagger'),
          id,
        );

        expect(updated.equipment.equippedMeleeWeaponId, id);
        expect(offHandOf(updated), isNull);
      }
    });

    test('swaps the hands', () {
      final updated = DualWeaponService.equipMainWeapon(
        character(main: 'shortsword', offHand: 'dagger'),
        'dagger',
      );

      expect(updated.equipment.equippedMeleeWeaponId, 'dagger');
      expect(offHandOf(updated), 'shortsword');
    });

    test('frees the off hand when the main weapon is too heavy for it', () {
      final updated = DualWeaponService.equipMainWeapon(
        character(offHand: 'dagger'),
        'dagger',
      );

      expect(updated.equipment.equippedMeleeWeaponId, 'dagger');
      expect(offHandOf(updated), isNull);
    });
  });
}
