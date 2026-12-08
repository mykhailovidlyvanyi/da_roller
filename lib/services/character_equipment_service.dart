//lib/services/character_equipment_service.dart

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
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

  /// The most starting money a character can have: 50 SC + 18 SC.
  static const int maxStartingMoney = (50 + 18) * 100;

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
  // Free starting weapons
  // ---------------------------------------------------------------------------

  /// Free ammunition that comes with each bow chosen on the Equipment step.
  static const int startingAmmunitionPerBow = 20;

  /// Weapon groups that are never offered for free: every character already
  /// fights with Fists, and Brawling weapons are not chosen as starting gear.
  static const Set<WeaponGroup> _excludedFreeWeaponGroups = {
    WeaponGroup.brawling,
  };

  /// How many weapons the character chooses for free: 3 for a Warrior,
  /// 2 for a Rogue, 1 for a Mage. The Mage's Staff does not count.
  static int getFreeWeaponCount(Character character) {
    return switch (character.info.characterClassId) {
      'warrior' => 3,
      'rogue' => 2,
      'mage' => 1,
      _ => 0,
    };
  }

  /// Catalog weapons from the groups the character is proficient in.
  /// Includes weapons the character is not strong enough for: see
  /// [meetsStrengthRequirement].
  static List<Weapon> getFreeWeaponOptions(Character character) {
    return <Weapon>[
      ...EquipmentCatalog.meleeWeapons,
      ...EquipmentCatalog.rangedWeapons,
    ].where((weapon) {
      final group = weapon.weaponGroup;

      return group != null &&
          character.isProficientWith(group) &&
          !_excludedFreeWeaponGroups.contains(group);
    }).toList();
  }

  static bool meetsStrengthRequirement(Character character, Weapon weapon) {
    return !hasStrengthRequirementWarning(weapon, getStrength(character));
  }

  /// The weapons chosen for free, in the order they were chosen.
  static List<Weapon> getChosenFreeWeapons(Character character) {
    final weapons = <Weapon>[
      ...character.inventory.meleeWeapons,
      ...character.inventory.rangedWeapons,
    ];

    return [
      for (final id in character.startingWeaponIds)
        ?weapons.where((weapon) => weapon.id == id).firstOrNull,
    ];
  }

  /// How many copies of [catalogId] were chosen for free.
  static int getChosenFreeWeaponQuantity(
    Character character,
    String? catalogId,
  ) {
    return getChosenFreeWeapons(character)
        .where((weapon) => weapon.catalogId == catalogId)
        .length;
  }

  /// How many copies of [catalogId] the character got without choosing
  /// them, such as the Mage's Staff. They cannot be removed.
  static int getGivenWeaponQuantity(Character character, String? catalogId) {
    final chosenIds = character.startingWeaponIds.toSet();

    return <Weapon>[
      ...character.inventory.meleeWeapons,
      ...character.inventory.rangedWeapons,
    ].where((weapon) {
      return weapon.catalogId == catalogId && !chosenIds.contains(weapon.id);
    }).length;
  }

  static int getRemainingFreeWeaponCount(Character character) {
    final remaining =
        getFreeWeaponCount(character) - character.startingWeaponIds.length;

    return remaining < 0 ? 0 : remaining;
  }

  /// How many free weapons must be chosen before leaving the Equipment
  /// step: all of them, or none when no offered weapon can be chosen
  /// (for example, the character is not strong enough for any).
  static int getRequiredFreeWeaponCount(Character character) {
    final hasChoosableOption = getFreeWeaponOptions(character)
        .any((weapon) => meetsStrengthRequirement(character, weapon));

    return hasChoosableOption ? getFreeWeaponCount(character) : 0;
  }

  /// Whether the Equipment step can be left: starting money is rolled and
  /// every available free weapon is chosen.
  static bool isStepComplete(Character character) {
    return character.startingMoneyRoll != null &&
        character.startingWeaponIds.length >=
            getRequiredFreeWeaponCount(character);
  }

  /// Whether [weapon] can be chosen for free now: the character is
  /// proficient in its group, is strong enough for it and has a free
  /// choice left. The same weapon can be chosen more than once.
  static bool canChooseFreeWeapon(Character character, Weapon weapon) {
    return getRemainingFreeWeaponCount(character) > 0 &&
        getFreeWeaponOptions(character)
            .any((option) => option.catalogId == weapon.catalogId) &&
        meetsStrengthRequirement(character, weapon);
  }

  /// The ammunition that comes free with [weapon]: bolts with a crossbow,
  /// arrows with any other bow, nothing with other weapons.
  static Ammunition? getStartingAmmunition(RangedWeapon weapon) {
    if (weapon.weaponGroup != WeaponGroup.bows) {
      return null;
    }

    return weapon.catalogId == 'crossbow'
        ? EquipmentCatalog.bolts
        : EquipmentCatalog.arrows;
  }

  /// Adds a free copy of [weapon] and equips it. A bow also adds and equips
  /// [startingAmmunitionPerBow] arrows or bolts. Returns [character]
  /// unchanged when [canChooseFreeWeapon] is false.
  static Character chooseFreeWeapon(Character character, Weapon weapon) {
    if (!canChooseFreeWeapon(character, weapon)) return character;

    final inventory = character.inventory;
    final startingWeaponIds = character.startingWeaponIds;

    if (weapon is MeleeWeapon) {
      final newWeapon = createMeleeWeapon(weapon);

      return character.copyWith(
        inventory: inventory.copyWith(
          meleeWeapons: [...inventory.meleeWeapons, newWeapon],
        ),
        equipment: character.equipment.copyWith(
          equippedMeleeWeaponId: newWeapon.id,
        ),
        startingWeaponIds: [...startingWeaponIds, newWeapon.id],
      );
    }

    if (weapon is RangedWeapon) {
      final newWeapon = createRangedWeapon(weapon);
      final ammunition = getStartingAmmunition(weapon);

      final stacks = [...inventory.ammunitionStorage.stacks];
      String? stackId;

      if (ammunition != null) {
        final index = stacks.indexWhere(
          (stack) => stack.ammunition.catalogId == ammunition.catalogId,
        );

        if (index >= 0) {
          final existing = stacks[index];

          stacks[index] = AmmunitionStack(
            id: existing.id,
            ammunition: existing.ammunition,
            quantity: existing.quantity + startingAmmunitionPerBow,
            purchasedQuantity: existing.purchasedQuantity,
          );
          stackId = existing.id;
        } else {
          final newStack = AmmunitionStack(
            ammunition: ammunition,
            quantity: startingAmmunitionPerBow,
          );

          stacks.add(newStack);
          stackId = newStack.id;
        }
      }

      return character.copyWith(
        inventory: inventory.copyWith(
          rangedWeapons: [...inventory.rangedWeapons, newWeapon],
          ammunitionStorage: AmmunitionStorage(stacks: stacks),
        ),
        equipment: character.equipment.copyWith(
          equippedRangedWeaponId: newWeapon.id,
          equippedAmmunitionId: stackId,
        ),
        startingWeaponIds: [...startingWeaponIds, newWeapon.id],
      );
    }

    throw ArgumentError('Unsupported weapon type');
  }

  /// Removes the last free copy of [catalogId] chosen, with the free
  /// ammunition it brought. Bought ammunition stays. An equipped weapon
  /// is replaced by the last remaining weapon of the same kind. Returns
  /// [character] unchanged when no free copy of [catalogId] was chosen.
  static Character removeFreeWeapon(Character character, String? catalogId) {
    final weapon = getChosenFreeWeapons(character)
        .where((item) => item.catalogId == catalogId)
        .lastOrNull;

    if (weapon == null) return character;

    final inventory = character.inventory;
    final startingWeaponIds = character.startingWeaponIds
        .where((id) => id != weapon.id)
        .toList();

    if (weapon is MeleeWeapon) {
      final meleeWeapons = inventory.meleeWeapons
          .where((item) => item.id != weapon.id)
          .toList();

      final equipment = character.equipment.equippedMeleeWeaponId == weapon.id
          ? meleeWeapons.isEmpty
                ? character.equipment.copyWith(clearEquippedMeleeWeaponId: true)
                : character.equipment.copyWith(
                    equippedMeleeWeaponId: meleeWeapons.last.id,
                  )
          : character.equipment;

      return character.copyWith(
        inventory: inventory.copyWith(meleeWeapons: meleeWeapons),
        equipment: equipment,
        startingWeaponIds: startingWeaponIds,
      );
    }

    if (weapon is RangedWeapon) {
      final rangedWeapons = inventory.rangedWeapons
          .where((item) => item.id != weapon.id)
          .toList();

      var equipment = character.equipment.equippedRangedWeaponId == weapon.id
          ? rangedWeapons.isEmpty
                ? character.equipment.copyWith(
                    clearEquippedRangedWeaponId: true,
                  )
                : character.equipment.copyWith(
                    equippedRangedWeaponId: rangedWeapons.last.id,
                  )
          : character.equipment;

      final stacks = [...inventory.ammunitionStorage.stacks];
      final ammunitionId = getStartingAmmunition(weapon)?.catalogId;
      final index = ammunitionId == null
          ? -1
          : stacks.indexWhere(
              (stack) => stack.ammunition.catalogId == ammunitionId,
            );

      if (index >= 0) {
        final existing = stacks[index];
        final freeQuantity = existing.quantity - existing.purchasedQuantity;
        final returned = freeQuantity < startingAmmunitionPerBow
            ? freeQuantity
            : startingAmmunitionPerBow;
        final newQuantity = existing.quantity - returned;

        if (newQuantity <= 0) {
          stacks.removeAt(index);

          if (equipment.equippedAmmunitionId == existing.id) {
            equipment = equipment.copyWith(clearEquippedAmmunitionId: true);
          }
        } else {
          stacks[index] = AmmunitionStack(
            id: existing.id,
            ammunition: existing.ammunition,
            quantity: newQuantity,
            purchasedQuantity: existing.purchasedQuantity,
          );
        }
      }

      return character.copyWith(
        inventory: inventory.copyWith(
          rangedWeapons: rangedWeapons,
          ammunitionStorage: AmmunitionStorage(stacks: stacks),
        ),
        equipment: equipment,
        startingWeaponIds: startingWeaponIds,
      );
    }

    throw ArgumentError('Unsupported weapon type');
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

  static int getArmorQuantity(Character character, Armor armor) {
    return character.inventory.armors
        .where((item) => item.catalogId == armor.catalogId)
        .length;
  }

  static int getShieldQuantity(Character character, Shield shield) {
    return character.inventory.shields
        .where((item) => item.catalogId == shield.catalogId)
        .length;
  }

  static bool isStartingArmor(Character character, Armor armor) {
    return getStartingArmor(character)?.catalogId == armor.catalogId;
  }

  static bool isStartingShield(Character character, Shield shield) {
    return getStartingShield(character)?.catalogId == shield.catalogId;
  }

  /// Whether the character can afford another copy of [armor]. Any armour
  /// can be bought as many times as the money allows.
  static bool canBuyArmor(Character character, Armor armor) {
    return character.money.totalCopperCoins >= armor.cost;
  }

  /// Whether the character can afford another copy of [shield]. Any
  /// shield can be bought as many times as the money allows.
  static bool canBuyShield(Character character, Shield shield) {
    return character.money.totalCopperCoins >= shield.cost;
  }

  /// Buys [armor]. The first copy is also equipped; a further copy leaves
  /// the equipped armour as it is. Returns
  /// [character] unchanged when [canBuyArmor] is false.
  static Character buyArmor(Character character, Armor armor) {
    if (!canBuyArmor(character, armor)) return character;

    final newArmor = createArmor(armor);
    final firstCopy = !ownsArmor(character, armor);

    return character.copyWith(
      inventory: character.inventory.copyWith(
        armors: [...character.inventory.armors, newArmor],
      ),
      equipment: firstCopy
          ? character.equipment.copyWith(equippedArmorId: newArmor.id)
          : character.equipment,
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - armor.cost,
      ),
    );
  }

  /// Buys [shield]. The first copy is also equipped; a further copy leaves
  /// the equipped shield as it is. Returns
  /// [character] unchanged when [canBuyShield] is false.
  static Character buyShield(Character character, Shield shield) {
    if (!canBuyShield(character, shield)) return character;

    final newShield = createShield(shield);
    final firstCopy = !ownsShield(character, shield);

    return character.copyWith(
      inventory: character.inventory.copyWith(
        shields: [...character.inventory.shields, newShield],
      ),
      equipment: firstCopy
          ? character.equipment.copyWith(equippedShieldId: newShield.id)
          : character.equipment,
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - shield.cost,
      ),
    );
  }

  /// Whether the character can sell a copy of [armor] back. The starting
  /// armour of the class always keeps one copy.
  static bool canSellArmor(Character character, Armor armor) {
    final minimum = isStartingArmor(character, armor) ? 1 : 0;

    return getArmorQuantity(character, armor) > minimum;
  }

  /// Whether the character can sell a copy of [shield] back. The shield
  /// from the Weapon and Shield Style talent always keeps one copy.
  static bool canSellShield(Character character, Shield shield) {
    final minimum = isStartingShield(character, shield) ? 1 : 0;

    return getShieldQuantity(character, shield) > minimum;
  }

  /// Sells the last bought copy of [armor] back at full price. The
  /// starting armour is added before any purchase, so it is never the
  /// one sold. When the sold copy was equipped, the last armour left is
  /// equipped instead. Returns [character] unchanged when [canSellArmor]
  /// is false.
  static Character sellArmor(Character character, Armor armor) {
    if (!canSellArmor(character, armor)) return character;

    final sold = character.inventory.armors.lastWhere(
      (item) => item.catalogId == armor.catalogId,
    );
    final armors = character.inventory.armors
        .where((item) => item.id != sold.id)
        .toList();

    final equipment = character.equipment.equippedArmorId == sold.id
        ? armors.isEmpty
              ? character.equipment.copyWith(clearEquippedArmorId: true)
              : character.equipment.copyWith(equippedArmorId: armors.last.id)
        : character.equipment;

    return character.copyWith(
      inventory: character.inventory.copyWith(armors: armors),
      equipment: equipment,
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins + sold.cost,
      ),
    );
  }

  /// Sells the last bought copy of [shield] back at full price. The
  /// starting shield is added before any purchase, so it is never the one
  /// sold. When the sold copy was equipped, the last shield left is
  /// equipped instead. Returns [character] unchanged when [canSellShield]
  /// is false.
  static Character sellShield(Character character, Shield shield) {
    if (!canSellShield(character, shield)) return character;

    final sold = character.inventory.shields.lastWhere(
      (item) => item.catalogId == shield.catalogId,
    );
    final shields = character.inventory.shields
        .where((item) => item.id != sold.id)
        .toList();

    final equipment = character.equipment.equippedShieldId == sold.id
        ? shields.isEmpty
              ? character.equipment.copyWith(clearEquippedShieldId: true)
              : character.equipment.copyWith(equippedShieldId: shields.last.id)
        : character.equipment;

    return character.copyWith(
      inventory: character.inventory.copyWith(shields: shields),
      equipment: equipment,
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins + sold.cost,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ammunition purchase
  // ---------------------------------------------------------------------------

  /// Ammunition is bought and sold only in packs of this many units.
  static const int ammunitionPackSize = 20;

  static Ammunition getAmmunition(String catalogId) {
    return catalogId == 'arrows'
        ? EquipmentCatalog.arrows
        : EquipmentCatalog.bolts;
  }

  /// The price of one pack of [ammunitionPackSize] units.
  static int getAmmunitionPackCost(String catalogId) {
    return EquipmentCatalog.ammunitionCosts[catalogId]!;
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

  /// How many whole packs of [catalogId] the character bought.
  static int getAmmunitionPurchasedPacks(
    Character character,
    String catalogId,
  ) {
    return getAmmunitionPurchasedQuantity(character, catalogId) ~/
        ammunitionPackSize;
  }

  /// Buys ([change] = 1) or sells back ([change] = -1) one pack of
  /// [catalogId], at full price. Only bought packs can be sold back: the
  /// ammunition that came free with a bow stays. Returns [character]
  /// unchanged when the change is not allowed.
  static Character changeAmmunitionPacks(
    Character character,
    String catalogId,
    int change,
  ) {
    if (change != 1 && change != -1) return character;

    final packCost = getAmmunitionPackCost(catalogId);
    final stacks = [...character.inventory.ammunitionStorage.stacks];

    final existingIndex = stacks.indexWhere(
      (stack) => stack.ammunition.catalogId == catalogId,
    );

    final existing = existingIndex >= 0 ? stacks[existingIndex] : null;
    final purchasedQuantity = existing?.purchasedQuantity ?? 0;

    // Free ammunition cannot be sold.
    if (change < 0 && purchasedQuantity < ammunitionPackSize) {
      return character;
    }

    final quantityChange = change * ammunitionPackSize;
    final transactionCost = change * packCost;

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

  /// The other equipment offered on the Equipment step, by category.
  /// Leaves out items no character can afford with [maxStartingMoney] and
  /// services such as lodging; they stay in [EquipmentCatalog]. Empty
  /// categories are left out too.
  static Map<String, List<MiscellaneousItem>> getPurchasableOtherEquipment() {
    return {
      for (final category in EquipmentCatalog.otherEquipment.entries)
        if (!EquipmentCatalog.nonPurchasableCategoryIds.contains(category.key))
          if (_purchasable(category.value) case final items
              when items.isNotEmpty)
            category.key: items,
    };
  }

  static List<MiscellaneousItem> _purchasable(List<MiscellaneousItem> items) {
    return items
        .where(
          (item) =>
              (item.cost ?? 0) <= maxStartingMoney &&
              !EquipmentCatalog.serviceItemIds.contains(item.catalogId),
        )
        .toList();
  }

  static int getMiscellaneousItemQuantity(
    Character character,
    String? catalogId,
  ) {
    return character.inventory.miscellaneousItems
        .where((item) => item.catalogId == catalogId)
        .fold(0, (total, item) => total + item.quantity);
  }

  /// How many copies of [catalogId] every character gets for free, such
  /// as the Backpack and the Waterskin.
  static int getStartingItemQuantity(String? catalogId) {
    return EquipmentCatalog.commonStartingItems
        .where((item) => item.catalogId == catalogId)
        .fold(0, (total, item) => total + item.quantity);
  }

  /// Whether the character can sell a copy of [catalogId] back. Free
  /// starting items always keep their copies; only bought ones are sold.
  static bool canSellMiscellaneousItem(Character character, String? catalogId) {
    return getMiscellaneousItemQuantity(character, catalogId) >
        getStartingItemQuantity(catalogId);
  }

  /// Buys ([change] = 1) or sells back ([change] = -1) one [item] from the
  /// catalog, at full price. Returns [character] unchanged when the change
  /// is not allowed, see [canSellMiscellaneousItem].
  static Character changeMiscellaneousItemQuantity(
    Character character,
    MiscellaneousItem item,
    int change,
  ) {
    final cost = item.cost;

    if (cost == null || (change != 1 && change != -1)) return character;

    if (change < 0 && !canSellMiscellaneousItem(character, item.catalogId)) {
      return character;
    }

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
      isTwoHanded: weapon.isTwoHanded,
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
      isTwoHanded: weapon.isTwoHanded,
      weaponGroup: weapon.weaponGroup,
      mainAttribute: weapon.mainAttribute,
      minStrength: weapon.minStrength,
      cost: weapon.cost,
    );
  }
}
