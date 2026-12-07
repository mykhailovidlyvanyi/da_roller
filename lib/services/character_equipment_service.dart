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
import 'package:da_roller/models/ammunition/ammunition.dart';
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

      final ammunition = getStartingAmmunition(weapon);

      if (ammunition != null) {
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

  /// Returns 0 when the character has no Strength attribute.
  static int getStrength(Character character) {
    for (final attribute in character.attributes) {
      if (attribute.name == 'STRENGTH') {
        return attribute.value;
      }
    }

    return 0;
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
  // Selected weapons
  // ---------------------------------------------------------------------------

  /// The ammunition that comes free with [weapon]: 20 bolts with a crossbow,
  /// 20 arrows with any other bow, nothing with other weapons.
  static Ammunition? getStartingAmmunition(RangedWeapon weapon) {
    if (weapon.weaponGroup != WeaponGroup.bows) {
      return null;
    }

    return weapon.catalogId == 'crossbow'
        ? EquipmentCatalog.bolts
        : EquipmentCatalog.arrows;
  }

  static bool ownsWeapon(Character character, Weapon weapon) {
    return [
      ...character.inventory.meleeWeapons,
      ...character.inventory.rangedWeapons,
    ].any((item) => item.catalogId == weapon.catalogId);
  }

  /// Adds [weapon] with [addSelectedWeapon] and equips it. A ranged weapon
  /// also equips its ammunition, if it has any.
  static Character addAndEquipSelectedWeapon(
    Character character,
    Weapon weapon,
  ) {
    final updatedCharacter = addSelectedWeapon(character, weapon);
    final inventory = updatedCharacter.inventory;

    if (weapon is RangedWeapon) {
      final ammunitionId = getStartingAmmunition(weapon)?.catalogId;

      final stack = ammunitionId == null
          ? null
          : inventory.ammunitionStorage.stacks
                .where((item) => item.ammunition.catalogId == ammunitionId)
                .firstOrNull;

      return updatedCharacter.copyWith(
        equipment: updatedCharacter.equipment.copyWith(
          equippedRangedWeaponId: inventory.rangedWeapons.last.id,
          equippedAmmunitionId: stack?.id,
        ),
      );
    }

    return updatedCharacter.copyWith(
      equipment: updatedCharacter.equipment.copyWith(
        equippedMeleeWeaponId: inventory.meleeWeapons.last.id,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Armour and shield purchase
  // ---------------------------------------------------------------------------

  static bool ownsArmor(Character character, Armor armor) {
    return character.inventory.armors.any(
      (item) => item.catalogId == armor.catalogId,
    );
  }

  static bool ownsShield(Character character, Shield shield) {
    return character.inventory.shields.any(
      (item) => item.catalogId == shield.catalogId,
    );
  }

  /// Buys and equips [armor]. Returns [character] unchanged when the
  /// character cannot afford it or already owns it.
  static Character buyArmor(Character character, Armor armor) {
    if (character.money.totalCopperCoins < armor.cost ||
        ownsArmor(character, armor)) {
      return character;
    }

    final newArmor = createArmor(armor);

    return character.copyWith(
      inventory: character.inventory.copyWith(
        armors: [...character.inventory.armors, newArmor],
      ),
      equipment: character.equipment.copyWith(equippedArmorId: newArmor.id),
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - armor.cost,
      ),
    );
  }

  /// Buys and equips [shield]. Returns [character] unchanged when the
  /// character cannot afford it or already owns it.
  static Character buyShield(Character character, Shield shield) {
    if (character.money.totalCopperCoins < shield.cost ||
        ownsShield(character, shield)) {
      return character;
    }

    final newShield = createShield(shield);

    return character.copyWith(
      inventory: character.inventory.copyWith(
        shields: [...character.inventory.shields, newShield],
      ),
      equipment: character.equipment.copyWith(equippedShieldId: newShield.id),
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - shield.cost,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ammunition purchase
  // ---------------------------------------------------------------------------

  /// The first purchase of an ammunition type buys a pack of this many units.
  static const int ammunitionPackSize = 20;

  static Ammunition getAmmunition(String catalogId) {
    return catalogId == 'arrows'
        ? EquipmentCatalog.arrows
        : EquipmentCatalog.bolts;
  }

  /// The price of one unit: the pack price divided by the pack size,
  /// rounded up.
  static int getAmmunitionUnitCost(String catalogId) {
    final packCost = EquipmentCatalog.ammunitionCosts[catalogId]!;
    return (packCost + ammunitionPackSize - 1) ~/ ammunitionPackSize;
  }

  /// How many units of [catalogId] the character bought. Free ammunition
  /// that came with a weapon is not counted.
  static int getAmmunitionPurchasedQuantity(
    Character character,
    String catalogId,
  ) {
    return character.inventory.ammunitionStorage.stacks
        .where((stack) => stack.ammunition.catalogId == catalogId)
        .fold(0, (total, stack) => total + stack.purchasedQuantity);
  }

  /// How many units the next purchase of [catalogId] buys: a full pack
  /// first, then one unit at a time.
  static int getNextAmmunitionPurchaseQuantity(
    Character character,
    String catalogId,
  ) {
    return getAmmunitionPurchasedQuantity(character, catalogId) == 0
        ? ammunitionPackSize
        : 1;
  }

  /// Buys ([change] = 1) or sells back one unit ([change] = -1) of
  /// [catalogId]. Only bought ammunition can be sold back, at full price.
  /// Returns [character] unchanged when the change is not allowed.
  static Character changeAmmunitionQuantity(
    Character character,
    String catalogId,
    int change,
  ) {
    if (change != 1 && change != -1) return character;

    final unitCost = getAmmunitionUnitCost(catalogId);
    final stacks = [...character.inventory.ammunitionStorage.stacks];

    final existingIndex = stacks.indexWhere(
      (stack) => stack.ammunition.catalogId == catalogId,
    );

    final existing = existingIndex >= 0 ? stacks[existingIndex] : null;
    final purchasedQuantity = existing?.purchasedQuantity ?? 0;

    // Free ammunition cannot be sold.
    if (change < 0 && purchasedQuantity == 0) {
      return character;
    }

    final quantityChange = change > 0
        ? getNextAmmunitionPurchaseQuantity(character, catalogId)
        : -1;

    final transactionCost = quantityChange * unitCost;

    if (transactionCost > character.money.totalCopperCoins) {
      return character;
    }

    final newQuantity = (existing?.quantity ?? 0) + quantityChange;
    final newPurchasedQuantity = purchasedQuantity + quantityChange;

    String? stackId;

    if (newQuantity == 0) {
      stacks.removeAt(existingIndex);
    } else if (existing != null) {
      stacks[existingIndex] = AmmunitionStack(
        id: existing.id,
        ammunition: existing.ammunition,
        quantity: newQuantity,
        purchasedQuantity: newPurchasedQuantity,
      );
      stackId = existing.id;
    } else {
      final newStack = AmmunitionStack(
        ammunition: getAmmunition(catalogId),
        quantity: newQuantity,
        purchasedQuantity: newPurchasedQuantity,
      );

      stacks.add(newStack);
      stackId = newStack.id;
    }

    final equipment = character.equipment;

    // Unequip a stack that ran out, or equip the new stack when no
    // ammunition is equipped.
    final updatedEquipment =
        newQuantity == 0 && equipment.equippedAmmunitionId == existing?.id
        ? equipment.copyWith(clearEquippedAmmunitionId: true)
        : equipment.equippedAmmunitionId == null && stackId != null
        ? equipment.copyWith(equippedAmmunitionId: stackId)
        : equipment;

    return character.copyWith(
      inventory: character.inventory.copyWith(
        ammunitionStorage: AmmunitionStorage(stacks: stacks),
      ),
      equipment: updatedEquipment,
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - transactionCost,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Miscellaneous item purchase
  // ---------------------------------------------------------------------------

  static int getMiscellaneousItemQuantity(
    Character character,
    String? catalogId,
  ) {
    return character.inventory.miscellaneousItems
        .where((item) => item.catalogId == catalogId)
        .fold(0, (total, item) => total + item.quantity);
  }

  /// Buys ([change] = 1) or sells back ([change] = -1) one [item] from the
  /// catalog, at full price. Returns [character] unchanged when the change
  /// is not allowed.
  static Character changeMiscellaneousItemQuantity(
    Character character,
    MiscellaneousItem item,
    int change,
  ) {
    final cost = item.cost;

    if (cost == null || (change != 1 && change != -1)) return character;

    final items = [...character.inventory.miscellaneousItems];

    final existingIndex = items.indexWhere(
      (existing) => existing.catalogId == item.catalogId,
    );

    final currentQuantity = existingIndex >= 0
        ? items[existingIndex].quantity
        : 0;

    if (change > 0 && character.money.totalCopperCoins < cost) {
      return character;
    }

    if (change < 0 && currentQuantity == 0) {
      return character;
    }

    final newQuantity = currentQuantity + change;

    if (newQuantity == 0) {
      items.removeAt(existingIndex);
    } else if (existingIndex >= 0) {
      final existing = items[existingIndex];

      items[existingIndex] = MiscellaneousItem(
        id: existing.id,
        catalogId: existing.catalogId,
        name: existing.name,
        quantity: newQuantity,
        cost: existing.cost,
        details: existing.details,
      );
    } else {
      items.add(
        MiscellaneousItem(
          catalogId: item.catalogId,
          name: item.name,
          quantity: newQuantity,
          cost: cost,
        ),
      );
    }

    return character.copyWith(
      inventory: character.inventory.copyWith(miscellaneousItems: items),
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - (change * cost),
      ),
    );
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
