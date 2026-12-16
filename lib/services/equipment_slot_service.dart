//lib/services/equipment_slot_service.dart

import 'dart:math';

import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/equipment_slot.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';

// What goes in each slot of the hero. An item is the model from the inventory:
// a weapon, a shield, armour or an ammunition stack.
class EquipmentSlotService {
  EquipmentSlotService._();

  /// The item in [slot], or null when it is empty. A two-handed weapon is only
  /// in the main hand, see [isOffHandTaken].
  static Object? itemIn(Character character, EquipmentSlot slot) {
    final equipment = character.equipment;

    return switch (slot) {
      EquipmentSlot.armor => character.equippedArmor,
      EquipmentSlot.mainHand =>
        character.equippedThrownWeapon ??
            (equipment.equippedMeleeWeaponId == null
                ? null
                : character.equippedMeleeWeapon),
      EquipmentSlot.offHand =>
        character.equippedOffHandWeapon ?? character.equippedShield,
      EquipmentSlot.bow => character.equippedBow,
      EquipmentSlot.ammunition =>
        character.inventory.ammunitionStorage.stacks
            .where((stack) => stack.id == equipment.equippedAmmunitionId)
            .firstOrNull,
    };
  }

  /// The weapon of the main hand, or the Fist or the Gauntlet of plate armour
  /// when the hand is empty.
  static Weapon mainHandWeapon(Character character) =>
      itemIn(character, EquipmentSlot.mainHand) as Weapon? ??
      character.unarmedWeapon;

  /// Whether the weapon of the main hand takes the off hand too.
  static bool isOffHandTaken(Character character) {
    final item = itemIn(character, EquipmentSlot.mainHand);

    return item is Weapon && item.isTwoHanded;
  }

  /// Whether [item] is of the kind [slot] holds. A two-handed weapon can be put
  /// in either hand.
  static bool fits(EquipmentSlot slot, Object item) => switch (slot) {
    EquipmentSlot.armor => item is Armor,
    EquipmentSlot.mainHand => _isHandWeapon(item),
    EquipmentSlot.offHand =>
      item is Shield || item is MeleeWeapon || _isTwoHanded(item),
    EquipmentSlot.bow => item is RangedWeapon && !item.isThrown,
    EquipmentSlot.ammunition => item is AmmunitionStack,
  };

  /// Why [item], which [fits] the slot, cannot go there now, or null when it
  /// can. Only a second weapon has such rules.
  static OffHandBlock? blockOf(
    Character character,
    EquipmentSlot slot,
    Object item,
  ) {
    if (slot != EquipmentSlot.offHand ||
        item is! MeleeWeapon ||
        item.isTwoHanded) {
      return null;
    }

    return DualWeaponService.canUseOffHand(character)
        ? DualWeaponService.offHandBlock(character, item)
        : OffHandBlock.noTalent;
  }

  /// [character] with [item] in [slot], in place of what cannot stay next to
  /// it. Returns [character] unchanged when the item cannot go there.
  static Character equip(Character character, EquipmentSlot slot, Object item) {
    if (!fits(slot, item) || blockOf(character, slot, item) != null) {
      return character;
    }

    return switch (item) {
      MeleeWeapon() when slot == EquipmentSlot.offHand && !item.isTwoHanded =>
        DualWeaponService.equipOffHandWeapon(character, item.id),
      MeleeWeapon() => CharacterEquipmentService.takeOffShieldBlockedByWeapon(
        DualWeaponService.equipMainWeapon(character, item.id),
      ),
      RangedWeapon() =>
        item.isThrown
            ? CharacterEquipmentService.equipThrownWeapon(character, item.id)
            : CharacterEquipmentService.equipBow(character, item.id),
      Shield() => CharacterEquipmentService.equipShield(character, item.id),
      Armor() => character.copyWith(
        equipment: character.equipment.copyWith(equippedArmorId: item.id),
      ),
      AmmunitionStack() => character.copyWith(
        equipment: character.equipment.copyWith(equippedAmmunitionId: item.id),
      ),
      _ => character,
    };
  }

  /// [character] with [slot] empty. Without a weapon in the main hand there can
  /// be no second one either.
  static Character unequip(Character character, EquipmentSlot slot) {
    return switch (slot) {
      EquipmentSlot.armor => character.copyWith(
        equipment: character.equipment.copyWith(clearEquippedArmorId: true),
      ),
      EquipmentSlot.mainHand => DualWeaponService.equipMainWeapon(
        character,
        null,
      ),
      EquipmentSlot.offHand => character.copyWith(
        equipment: character.equipment.copyWith(
          clearEquippedOffHandWeaponId: true,
          clearEquippedShieldId: true,
        ),
      ),
      EquipmentSlot.bow => CharacterEquipmentService.equipBow(character, null),
      EquipmentSlot.ammunition => character.copyWith(
        equipment: character.equipment.copyWith(
          clearEquippedAmmunitionId: true,
        ),
      ),
    };
  }

  /// [character] with [change] more pieces of the equipped ammunition, such as
  /// arrows picked up after a fight. Never less than none.
  static Character changeAmmunition(Character character, int change) {
    final storage = character.inventory.ammunitionStorage;
    final equippedId = character.equipment.equippedAmmunitionId;

    return character.copyWith(
      inventory: character.inventory.copyWith(
        ammunitionStorage: AmmunitionStorage(
          stacks: [
            for (final stack in storage.stacks)
              stack.id == equippedId
                  ? AmmunitionStack(
                      id: stack.id,
                      ammunition: stack.ammunition,
                      quantity: max(0, stack.quantity + change),
                    )
                  : stack,
          ],
        ),
      ),
    );
  }

  static bool _isHandWeapon(Object item) =>
      item is MeleeWeapon || (item is RangedWeapon && item.isThrown);

  static bool _isTwoHanded(Object item) =>
      _isHandWeapon(item) && (item as Weapon).isTwoHanded;
}
