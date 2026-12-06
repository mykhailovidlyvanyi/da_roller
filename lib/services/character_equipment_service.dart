//lib/services/character_equipment_service.dart

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';

class CharacterEquipmentService {
  CharacterEquipmentService._();

  static Character addMandatoryStartingEquipment(Character character) {
    final inventory = character.inventory;

    // Common starting items.
    final miscellaneousItems = [...inventory.miscellaneousItems];

    for (final startingItem in EquipmentCatalog.commonStartingItems) {
      final alreadyExists = miscellaneousItems.any(
        (item) => item.catalogId == startingItem.catalogId,
      );

      if (!alreadyExists) {
        miscellaneousItems.add(
          MiscellaneousItem(
            catalogId: startingItem.catalogId,
            name: startingItem.name,
            quantity: startingItem.quantity,
            cost: startingItem.cost,
            details: startingItem.details,
          ),
        );
      }
    }

    // Starting armour.
    final startingArmor = getStartingArmor(character);
    final armors = [...inventory.armors];

    Armor? equippedArmor;

    if (startingArmor != null) {
      equippedArmor = armors.cast<Armor?>().firstWhere(
        (armor) => armor?.catalogId == startingArmor.catalogId,
        orElse: () => null,
      );

      if (equippedArmor == null) {
        armors.add(startingArmor);
        equippedArmor = startingArmor;
      }
    }

    // Starting shield from Style of Weapon and Shield talent.
    final startingShield = getStartingShield(character);
    final shields = [...inventory.shields];

    Shield? equippedShield;

    if (startingShield != null) {
      equippedShield = shields.cast<Shield?>().firstWhere(
        (shield) => shield?.catalogId == startingShield.catalogId,
        orElse: () => null,
      );

      if (equippedShield == null) {
        shields.add(startingShield);
        equippedShield = startingShield;
      }
    }

    // Required starting weapon (Staff for Mage).
    final requiredWeapon = getRequiredStartingWeapon(character);
    final meleeWeapons = [...inventory.meleeWeapons];

    MeleeWeapon? equippedRequiredWeapon;

    if (requiredWeapon != null) {
      equippedRequiredWeapon = meleeWeapons.cast<MeleeWeapon?>().firstWhere(
        (weapon) => weapon?.catalogId == requiredWeapon.catalogId,
        orElse: () => null,
      );

      if (equippedRequiredWeapon == null) {
        meleeWeapons.add(requiredWeapon);
        equippedRequiredWeapon = requiredWeapon;
      }
    }

    final updatedInventory = inventory.copyWith(
      meleeWeapons: meleeWeapons,
      miscellaneousItems: miscellaneousItems,
      armors: armors,
      shields: shields,
    );

    final updatedEquipment = character.equipment.copyWith(
      equippedArmorId: equippedArmor?.id ?? character.equipment.equippedArmorId,
      equippedShieldId:
          equippedShield?.id ?? character.equipment.equippedShieldId,
      equippedMeleeWeaponId:
          equippedRequiredWeapon?.id ??
          character.equipment.equippedMeleeWeaponId,
    );

    return character.copyWith(
      inventory: updatedInventory,
      equipment: updatedEquipment,
    );
  }

  static Character addSelectedWeapon(Character character, Weapon weapon) {
    final inventory = character.inventory;

    if (weapon is MeleeWeapon) {
      return character.copyWith(
        inventory: inventory.copyWith(
          meleeWeapons: [...inventory.meleeWeapons, createMeleeWeapon(weapon)],
        ),
      );
    }

    if (weapon is RangedWeapon) {
      final rangedWeapons = [
        ...inventory.rangedWeapons,
        createRangedWeapon(weapon),
      ];

      final ammunitionStacks = [...inventory.ammunitionStorage.stacks];

      if (weapon.weaponGroup == WeaponGroup.bows) {
        final ammunition = weapon.catalogId == 'crossbow'
            ? EquipmentCatalog.bolts
            : EquipmentCatalog.arrows;

        final alreadyHasAmmunition = ammunitionStacks.any(
          (stack) => stack.ammunition.catalogId == ammunition.catalogId,
        );

        if (!alreadyHasAmmunition) {
          ammunitionStacks.add(
            AmmunitionStack(ammunition: ammunition, quantity: 20),
          );
        }
      }

      return character.copyWith(
        inventory: inventory.copyWith(
          rangedWeapons: rangedWeapons,
          ammunitionStorage: AmmunitionStorage(stacks: ammunitionStacks),
        ),
      );
    }

    throw ArgumentError('Unsupported weapon type');
  }

  // ---------------------------------------------------------------------------
  // Character class
  // ---------------------------------------------------------------------------

  static CharacterClass? getCharacterClass(Character character) {
    for (final characterClass in characterClassData) {
      if (characterClass.id == character.info.characterClassId) {
        return characterClass;
      }
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Weapon groups
  // ---------------------------------------------------------------------------

  static List<WeaponGroup> getAvailableWeaponGroups(Character character) {
    final characterClass = getCharacterClass(character);

    if (characterClass == null) {
      return [];
    }

    return {
      ...characterClass.weaponGroups,
      ...character.classSelection.additionalWeaponGroups,
    }.toList();
  }

  static List<MeleeWeapon> getAvailableMeleeWeapons(Character character) {
    final availableGroups = getAvailableWeaponGroups(character);

    return EquipmentCatalog.meleeWeapons
        .where(
          (weapon) =>
              weapon.weaponGroup != null &&
              availableGroups.contains(weapon.weaponGroup),
        )
        .toList();
  }

  static List<RangedWeapon> getAvailableRangedWeapons(Character character) {
    final availableGroups = getAvailableWeaponGroups(character);

    return EquipmentCatalog.rangedWeapons
        .where(
          (weapon) =>
              weapon.weaponGroup != null &&
              availableGroups.contains(weapon.weaponGroup),
        )
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Starting armour and shield
  // ---------------------------------------------------------------------------

  static Armor? getStartingArmor(Character character) {
    final armorId = switch (character.info.characterClassId) {
      'warrior' => 'heavy_leather_armour',
      'rogue' => 'light_leather_armour',
      _ => null,
    };

    if (armorId == null) {
      return null;
    }

    final armor = EquipmentCatalog.armors.firstWhere(
      (item) => item.catalogId == armorId,
    );

    return createArmor(armor);
  }

  static Shield? getStartingShield(Character character) {
    if (!hasWeaponAndShieldStyle(character)) {
      return null;
    }

    final shield = EquipmentCatalog.shields.firstWhere(
      (item) => item.catalogId == 'medium_shield',
    );

    return createShield(shield);
  }

  static bool hasWeaponAndShieldStyle(Character character) {
    return character.classSelection.powerSelections.values.any(
      (selections) => selections.contains('weapon_and_shield_style'),
    );
  }

  // ---------------------------------------------------------------------------
  // Required starting weapon
  // ---------------------------------------------------------------------------

  static MeleeWeapon? getRequiredStartingWeapon(Character character) {
    if (character.info.characterClassId != 'mage') {
      return null;
    }

    final staff = EquipmentCatalog.meleeWeapons.firstWhere(
      (weapon) => weapon.catalogId == 'staff',
    );

    return createMeleeWeapon(staff);
  }

  // ---------------------------------------------------------------------------
  // Strength requirement
  // ---------------------------------------------------------------------------

  static bool hasStrengthRequirementWarning(Weapon weapon, int strength) {
    final minimumStrength = weapon.minStrength;

    if (minimumStrength == null) {
      return false;
    }

    return strength < minimumStrength;
  }

  static int getStrength(Character character) {
    return character.attributes
        .firstWhere((attribute) => attribute.name == 'STRENGTH')
        .value;
  }

  // ---------------------------------------------------------------------------
  // Starting money
  // ---------------------------------------------------------------------------

  /// Starting money: 50 SC + 3d6 SC.
  ///
  /// [diceTotal] is the result of rolling 3d6.
  static CharacterMoney createStartingMoney(int diceTotal) {
    if (diceTotal < 3 || diceTotal > 18) {
      throw ArgumentError('The 3d6 result must be between 3 and 18.');
    }

    return CharacterMoney(totalCopperCoins: (50 + diceTotal) * 100);
  }

  // ---------------------------------------------------------------------------
  // Create independent model instances
  // ---------------------------------------------------------------------------

  static Armor createArmor(Armor armor) {
    return Armor(
      catalogId: armor.catalogId,
      name: armor.name,
      armorRating: armor.armorRating,
      armorPenalty: armor.armorPenalty,
      cost: armor.cost,
      details: armor.details,
    );
  }

  static Shield createShield(Shield shield) {
    return Shield(
      catalogId: shield.catalogId,
      name: shield.name,
      defenseBonus: shield.defenseBonus,
      cost: shield.cost,
      details: shield.details,
    );
  }

  static MeleeWeapon createMeleeWeapon(MeleeWeapon weapon) {
    return MeleeWeapon(
      catalogId: weapon.catalogId,
      name: weapon.name,
      attackBonus: weapon.attackBonus,
      damageDice: weapon.damageDice,
      damageModifier: weapon.damageModifier,
      details: weapon.details,
      weaponGroup: weapon.weaponGroup,
      mainAttribute: weapon.mainAttribute,
      minStrength: weapon.minStrength,
      cost: weapon.cost,
    );
  }

  static RangedWeapon createRangedWeapon(RangedWeapon weapon) {
    return RangedWeapon(
      catalogId: weapon.catalogId,
      name: weapon.name,
      attackBonus: weapon.attackBonus,
      damageDice: weapon.damageDice,
      damageModifier: weapon.damageModifier,
      shortRange: weapon.shortRange,
      longRange: weapon.longRange,
      reload: weapon.reload,
      details: weapon.details,
      weaponGroup: weapon.weaponGroup,
      mainAttribute: weapon.mainAttribute,
      minStrength: weapon.minStrength,
      cost: weapon.cost,
    );
  }
}
