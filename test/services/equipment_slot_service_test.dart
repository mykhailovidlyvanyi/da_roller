import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/services/equipment_slot_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MeleeWeapon melee(String name) =>
      EquipmentCatalog.meleeWeapons.firstWhere((w) => w.name == name);
  RangedWeapon ranged(String name) =>
      EquipmentCatalog.rangedWeapons.firstWhere((w) => w.name == name);

  final sword = melee('Longsword');
  final dagger = melee('Dagger');
  final twoHanded = EquipmentCatalog.meleeWeapons.firstWhere(
    (w) => w.isTwoHanded,
  );
  final javelin = ranged('Javelin');
  final crossbow = ranged('Crossbow');
  final shield = EquipmentCatalog.shields.first;
  final armor = EquipmentCatalog.armors.first;

  final hero = Character(
    inventory: CharacterInventory(
      meleeWeapons: [sword, dagger, twoHanded],
      rangedWeapons: [javelin, crossbow],
      shields: [shield],
      armors: [armor],
    ),
  );

  Character equipAll(List<(EquipmentSlot, Object)> items) => items.fold(
    hero,
    (hero, item) => EquipmentSlotService.equip(hero, item.$1, item.$2),
  );

  Object? itemIn(Character character, EquipmentSlot slot) =>
      EquipmentSlotService.itemIn(character, slot);

  group('fits', () {
    final slots = <String, (Object, Set<EquipmentSlot>)>{
      'a one-handed weapon': (
        sword,
        {EquipmentSlot.mainHand, EquipmentSlot.offHand},
      ),
      'a two-handed weapon': (
        twoHanded,
        {EquipmentSlot.mainHand, EquipmentSlot.offHand},
      ),
      'a thrown weapon': (javelin, {EquipmentSlot.mainHand}),
      'a crossbow': (crossbow, {EquipmentSlot.bow}),
      'a shield': (shield, {EquipmentSlot.offHand}),
      'armour': (armor, {EquipmentSlot.armor}),
    };

    for (final MapEntry(key: name, value: (item, expected)) in slots.entries) {
      test('$name goes only in its slots', () {
        expect({
          for (final slot in EquipmentSlot.values)
            if (EquipmentSlotService.fits(slot, item)) slot,
        }, expected);
      });
    }
  });

  test('every item lands in its slot', () {
    final equipped = equipAll([
      (EquipmentSlot.mainHand, sword),
      (EquipmentSlot.offHand, shield),
      (EquipmentSlot.bow, crossbow),
      (EquipmentSlot.armor, armor),
    ]);

    expect(itemIn(equipped, EquipmentSlot.mainHand), sword);
    expect(itemIn(equipped, EquipmentSlot.offHand), shield);
    expect(itemIn(equipped, EquipmentSlot.bow), crossbow);
    expect(itemIn(equipped, EquipmentSlot.armor), armor);
    expect(equipped.isBowInHands, isFalse);
  });

  test('an empty hand holds nothing', () {
    expect(itemIn(hero, EquipmentSlot.mainHand), isNull);
    expect(EquipmentSlotService.isOffHandTaken(hero), isFalse);
  });

  test('a thrown weapon takes the place of the melee one', () {
    final equipped = equipAll([
      (EquipmentSlot.mainHand, sword),
      (EquipmentSlot.mainHand, javelin),
    ]);

    expect(itemIn(equipped, EquipmentSlot.mainHand), javelin);
  });

  test('a two-handed weapon put in the off hand takes both and the shield '
      'comes off', () {
    final equipped = equipAll([
      (EquipmentSlot.mainHand, sword),
      (EquipmentSlot.offHand, shield),
      (EquipmentSlot.offHand, twoHanded),
    ]);

    expect(itemIn(equipped, EquipmentSlot.mainHand), twoHanded);
    expect(itemIn(equipped, EquipmentSlot.offHand), isNull);
    expect(EquipmentSlotService.isOffHandTaken(equipped), isTrue);
  });

  test('a second weapon needs the talent', () {
    final armed = equipAll([(EquipmentSlot.mainHand, sword)]);

    expect(
      EquipmentSlotService.blockOf(armed, EquipmentSlot.offHand, dagger),
      OffHandBlock.noTalent,
    );
    expect(
      EquipmentSlotService.equip(armed, EquipmentSlot.offHand, dagger),
      same(armed),
    );
  });

  test('an item of another kind changes nothing', () {
    expect(
      EquipmentSlotService.equip(hero, EquipmentSlot.armor, sword),
      same(hero),
    );
  });

  test('unequip empties any slot', () {
    final equipped = equipAll([
      (EquipmentSlot.mainHand, sword),
      (EquipmentSlot.offHand, shield),
      (EquipmentSlot.bow, crossbow),
      (EquipmentSlot.armor, armor),
    ]);

    for (final slot in EquipmentSlot.values) {
      expect(
        itemIn(EquipmentSlotService.unequip(equipped, slot), slot),
        isNull,
        reason: slot.name,
      );
    }
  });

  test('ammunition goes in its slot and comes off', () {
    final stack = AmmunitionStack(
      ammunition: Ammunition(name: 'Bolts', type: crossbow.ammunitionType),
      quantity: 10,
    );
    final stocked = hero.copyWith(
      inventory: hero.inventory.copyWith(
        ammunitionStorage: AmmunitionStorage(stacks: [stack]),
      ),
    );
    final equipped = EquipmentSlotService.equip(
      stocked,
      EquipmentSlot.ammunition,
      stack,
    );

    expect(itemIn(equipped, EquipmentSlot.ammunition), stack);
    expect(
      itemIn(
        EquipmentSlotService.unequip(equipped, EquipmentSlot.ammunition),
        EquipmentSlot.ammunition,
      ),
      isNull,
    );
  });
}
