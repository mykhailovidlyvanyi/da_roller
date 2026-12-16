//lib/services/character_equipment_service.dart

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_equipment.dart';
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
import 'package:da_roller/models/ammunition/ammunition_type.dart';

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

    if (startingArmor != null &&
        !armors.any((armor) => armor.catalogId == startingArmor.catalogId)) {
      armors.add(startingArmor);
    }

    // Starting shield from Style of Weapon and Shield talent.
    final startingShield = getStartingShield(character);
    final shields = [...inventory.shields];

    if (startingShield != null &&
        !shields.any(
          (shield) => shield.catalogId == startingShield.catalogId,
        )) {
      shields.add(startingShield);
    }

    // Required starting weapon (Staff for Mage).
    final requiredWeapon = getRequiredStartingWeapon(character);
    final meleeWeapons = [...inventory.meleeWeapons];

    if (requiredWeapon != null &&
        !meleeWeapons.any(
          (weapon) => weapon.catalogId == requiredWeapon.catalogId,
        )) {
      meleeWeapons.add(requiredWeapon);
    }

    final updatedInventory = inventory.copyWith(
      meleeWeapons: meleeWeapons,
      miscellaneousItems: miscellaneousItems,
      armors: armors,
      shields: shields,
    );

    return character.copyWith(inventory: updatedInventory);
  }

  // ---------------------------------------------------------------------------
  // Best gear
  // ---------------------------------------------------------------------------

  /// The most damage [weapon] can deal: every damage die rolls its
  /// highest value.
  static int getMaxDamage(Weapon weapon) {
    return weapon.damageDice * weapon.damageDieSides + weapon.damageModifier;
  }

  /// Equips the best gear the character owns:
  ///
  /// - Weapons: the one with the highest [getMaxDamage]; on a tie a
  ///   one-handed weapon, then the higher attack bonus, then the one that
  ///   comes first in the inventory (see [compareWeapons]).
  /// - A Mage always wields a Staff when they have one.
  /// - The best bow or crossbow goes to its own slot and takes no hand, so
  ///   it does not matter for the shield.
  /// - A thrown weapon is taken only when there is no melee weapon for the
  ///   main hand.
  /// - With the Weapon and Shield Style talent and a shield, a weapon of the
  ///   main hand that leaves a hand free for it is preferred (see
  ///   [Weapon.excludesShield]).
  /// - The shield with the highest Defense bonus, unless the weapon of the
  ///   main hand excludes a shield.
  /// - A new character is on foot, so a cavalry lance is never equipped
  ///   (see [Weapon.isUsable]).
  /// - The ammunition the bow or crossbow shoots (see
  ///   [RangedWeapon.ammunitionType]).
  /// - The armour with the highest Armor Rating.
  ///
  /// A slot with nothing to equip is cleared. The weapon of the main hand is
  /// drawn, or the bow when there is none.
  static Character equipBestGear(Character character) {
    final inventory = character.inventory;

    final bestShield = _best(
      inventory.shields,
      (a, b) => a.defenseBonus.compareTo(b.defenseBonus),
    );
    final prefersShield =
        bestShield != null && hasWeaponAndShieldStyle(character);

    final meleeWeapon =
        _mageStaff(character) ??
        _bestWeapon(
          inventory.meleeWeapons
              .where((weapon) => weapon.isUsable(isMounted: false))
              .toList(),
          shieldOnly: prefersShield,
        );
    final thrownWeapon = meleeWeapon != null
        ? null
        : _bestWeapon(
            inventory.rangedWeapons.where((weapon) => weapon.isThrown).toList(),
            shieldOnly: prefersShield,
          );
    final bow = _bestWeapon(
      inventory.rangedWeapons.where((weapon) => !weapon.isThrown).toList(),
    );

    final mainWeapon = meleeWeapon ?? thrownWeapon;
    final usesShield = !(mainWeapon?.excludesShield ?? false);

    final armor = _best(
      inventory.armors,
      (a, b) => a.armorRating.compareTo(b.armorRating),
    );

    final ammunitionStack = bow == null
        ? null
        : _firstFittingStack(character, bow);

    return character.copyWith(
      equipment: CharacterEquipment(
        equippedMeleeWeaponId: meleeWeapon?.id,
        equippedThrownWeaponId: thrownWeapon?.id,
        equippedRangedWeaponId: bow?.id,
        equippedAmmunitionId: ammunitionStack?.id,
        equippedArmorId: armor?.id,
        equippedShieldId: usesShield ? bestShield?.id : null,
        isBowInHands: bow != null && mainWeapon == null,
      ),
    );
  }

  /// Orders weapons from weaker to stronger: by [getMaxDamage], then a
  /// one-handed weapon over a two-handed one, then by attack bonus.
  /// Returns 0 when neither is stronger.
  static int compareWeapons(Weapon a, Weapon b) {
    final byDamage = getMaxDamage(a).compareTo(getMaxDamage(b));
    if (byDamage != 0) return byDamage;

    if (a.isTwoHanded != b.isTwoHanded) return a.isTwoHanded ? -1 : 1;

    return a.attackBonus.compareTo(b.attackBonus);
  }

  /// The strongest of [weapons]. With [shieldOnly] the strongest weapon
  /// that can be used with a shield is preferred, and one that excludes a
  /// shield is chosen only when there is no other.
  static T? _bestWeapon<T extends Weapon>(
    List<T> weapons, {
    bool shieldOnly = false,
  }) {
    if (shieldOnly) {
      final withShield = _best(
        weapons.where((weapon) => !weapon.excludesShield).toList(),
        compareWeapons,
      );

      if (withShield != null) return withShield;
    }

    return _best(weapons, compareWeapons);
  }

  /// The Mage's Staff, or null for other classes or when they have none.
  static MeleeWeapon? _mageStaff(Character character) {
    if (character.info.characterClassId != 'mage') return null;

    return character.inventory.meleeWeapons
        .where((weapon) => weapon.catalogId == 'staff')
        .firstOrNull;
  }

  /// The first of [items] that no later item beats by [compare], or null
  /// when [items] is empty.
  static T? _best<T>(List<T> items, int Function(T a, T b) compare) {
    T? best;

    for (final item in items) {
      if (best == null || compare(item, best) > 0) {
        best = item;
      }
    }

    return best;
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
  /// fights with a Fist, and Brawling weapons are not chosen as starting gear.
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

  /// The ammunition that comes free with [weapon]: the catalog arrows or
  /// bolts it shoots, nothing for a weapon that needs no ammunition.
  static Ammunition? getStartingAmmunition(RangedWeapon weapon) {
    return switch (weapon.ammunitionType) {
      AmmunitionType.arrows => EquipmentCatalog.arrows,
      AmmunitionType.bolts => EquipmentCatalog.bolts,
      null => null,
    };
  }

  /// The first ammunition stack with units left that [weapon] shoots, or
  /// null when there is none.
  static AmmunitionStack? _firstFittingStack(
    Character character,
    RangedWeapon weapon,
  ) {
    return character.inventory.ammunitionStorage.stacks
        .where((stack) => stack.quantity > 0 && weapon.fits(stack))
        .firstOrNull;
  }

  /// Equips the bow or crossbow [weaponId] (null unequips it). It is not drawn,
  /// so the hands keep what they hold. When the ammunition equipped does not
  /// fit it or has run out, the first stack it shoots is equipped instead.
  /// With no such stack the equipped ammunition stays. For a thrown weapon see
  /// [equipThrownWeapon].
  static Character equipBow(Character character, String? weaponId) {
    var equipment = character.equipment.copyWith(
      equippedRangedWeaponId: weaponId,
      clearEquippedRangedWeaponId: weaponId == null,
    );

    final weapon = character.inventory.rangedWeapons
        .where((item) => item.id == weaponId)
        .firstOrNull;

    if (weapon != null && weapon.ammunitionType != null) {
      final equippedStack = character.inventory.ammunitionStorage.stacks
          .where((stack) => stack.id == equipment.equippedAmmunitionId)
          .firstOrNull;

      if (!weapon.canShoot(equippedStack)) {
        final fitting = _firstFittingStack(character, weapon);

        if (fitting != null) {
          equipment = equipment.copyWith(equippedAmmunitionId: fitting.id);
        }
      }
    }

    return character.copyWith(equipment: equipment);
  }

  /// [character] with the thrown weapon [weaponId] in the main hand, in place
  /// of what it held, or with none for null. The off-hand weapon goes too: it
  /// needs a melee weapon in the main hand.
  static Character equipThrownWeapon(Character character, String? weaponId) {
    final equipment = character.equipment;

    if (weaponId == null) {
      return character.copyWith(
        equipment: equipment.copyWith(clearEquippedThrownWeaponId: true),
      );
    }

    return takeOffShieldBlockedByWeapon(
      character.copyWith(
        equipment: equipment.copyWith(
          equippedThrownWeaponId: weaponId,
          clearEquippedMeleeWeaponId: true,
          clearEquippedOffHandWeaponId: true,
        ),
      ),
    );
  }

  /// [character] without the ranged weapons that do not belong in their slot:
  /// they are gone from the inventory, or were edited from a thrown weapon
  /// into a bow or back.
  static Character takeOffMisplacedWeapons(Character character) {
    final equipment = character.equipment;

    return character.copyWith(
      equipment: equipment.copyWith(
        clearEquippedThrownWeaponId:
            !(character.equippedThrownWeapon?.isThrown ?? false),
        clearEquippedRangedWeaponId: character.equippedBow?.isThrown ?? true,
      ),
    );
  }

  /// Adds a free copy of [weapon] without equipping it. A bow also adds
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
        startingWeaponIds: [...startingWeaponIds, newWeapon.id],
      );
    }

    if (weapon is RangedWeapon) {
      final newWeapon = createRangedWeapon(weapon);
      final ammunition = getStartingAmmunition(weapon);

      final stacks = [...inventory.ammunitionStorage.stacks];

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
        } else {
          stacks.add(
            AmmunitionStack(
              ammunition: ammunition,
              quantity: startingAmmunitionPerBow,
            ),
          );
        }
      }

      return character.copyWith(
        inventory: inventory.copyWith(
          rangedWeapons: [...inventory.rangedWeapons, newWeapon],
          ammunitionStorage: AmmunitionStorage(stacks: stacks),
        ),
        startingWeaponIds: [...startingWeaponIds, newWeapon.id],
      );
    }

    throw ArgumentError('Unsupported weapon type');
  }

  /// Removes the last free copy of [catalogId] chosen, with the free
  /// ammunition it brought. Bought ammunition stays. A removed weapon or
  /// ammunition that was equipped is unequipped, and nothing is equipped
  /// in its place. Returns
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
          ? character.equipment.copyWith(clearEquippedMeleeWeaponId: true)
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

      var equipment = takeOffMisplacedWeapons(
        character.copyWith(
          inventory: inventory.copyWith(rangedWeapons: rangedWeapons),
        ),
      ).equipment;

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

  /// Buys [armor] without equipping it. Returns
  /// [character] unchanged when [canBuyArmor] is false.
  static Character buyArmor(Character character, Armor armor) {
    if (!canBuyArmor(character, armor)) return character;

    final newArmor = createArmor(armor);

    return character.copyWith(
      inventory: character.inventory.copyWith(
        armors: [...character.inventory.armors, newArmor],
      ),
      money: CharacterMoney(
        totalCopperCoins: character.money.totalCopperCoins - armor.cost,
      ),
    );
  }

  /// Buys [shield] without equipping it. Returns
  /// [character] unchanged when [canBuyShield] is false.
  static Character buyShield(Character character, Shield shield) {
    if (!canBuyShield(character, shield)) return character;

    final newShield = createShield(shield);

    return character.copyWith(
      inventory: character.inventory.copyWith(
        shields: [...character.inventory.shields, newShield],
      ),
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
  /// one sold. When the sold copy was equipped, it is unequipped and no
  /// other armour is equipped in its place. Returns [character] unchanged when [canSellArmor]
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
        ? character.equipment.copyWith(clearEquippedArmorId: true)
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
  /// sold. When the sold copy was equipped, it is unequipped and no other
  /// shield is equipped in its place. Returns [character] unchanged when [canSellShield]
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
        ? character.equipment.copyWith(clearEquippedShieldId: true)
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

    if (newQuantity == 0) {
      stacks.removeAt(existingIndex);
    } else if (existing != null) {
      stacks[existingIndex] = AmmunitionStack(
        id: existing.id,
        ammunition: existing.ammunition,
        quantity: newQuantity,
        purchasedQuantity: newPurchasedQuantity,
      );
    } else {
      stacks.add(
        AmmunitionStack(
          ammunition: getAmmunition(catalogId),
          quantity: newQuantity,
          purchasedQuantity: newPurchasedQuantity,
        ),
      );
    }

    final equipment = character.equipment;

    // Unequip a stack that ran out. Bought ammunition is never equipped.
    final updatedEquipment =
        newQuantity == 0 && equipment.equippedAmmunitionId == existing?.id
        ? equipment.copyWith(clearEquippedAmmunitionId: true)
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
  //
  // Each copy gets a new id. Pass [cost] to store another price than the
  // original's, such as the amount the player paid.

  static Armor createArmor(Armor armor, {int? cost}) {
    return Armor(
      catalogId: armor.catalogId,
      name: armor.name,
      armorRating: armor.armorRating,
      armorPenalty: armor.armorPenalty,
      strain: armor.strain,
      cost: cost ?? armor.cost,
      details: armor.details,
      type: armor.type,
    );
  }

  static Shield createShield(Shield shield, {int? cost}) {
    return Shield(
      catalogId: shield.catalogId,
      name: shield.name,
      defenseBonus: shield.defenseBonus,
      cost: cost ?? shield.cost,
      details: shield.details,
    );
  }

  /// [character] with the shield [shieldId] equipped. The weapon of the main
  /// hand is taken off when it leaves no hand free for the shield (see
  /// [Weapon.excludesShield]), and so is the off-hand weapon. A bow stays: it
  /// is drawn in place of the shield.
  static Character equipShield(Character character, String? shieldId) {
    var equipment = character.equipment.copyWith(
      equippedShieldId: shieldId,
      clearEquippedShieldId: shieldId == null,
    );

    if (shieldId != null) {
      equipment = equipment.copyWith(clearEquippedOffHandWeaponId: true);

      if (_mainHandExcludesShield(character)) {
        equipment = equipment.copyWith(
          clearEquippedMeleeWeaponId: true,
          clearEquippedThrownWeaponId: true,
        );
      }
    }

    return character.copyWith(equipment: equipment);
  }

  /// [character] without the shield when the weapon of the main hand leaves no
  /// hand free for it (see [Weapon.excludesShield]). Called after a weapon is
  /// equipped or edited.
  static Character takeOffShieldBlockedByWeapon(Character character) {
    if (character.equipment.equippedShieldId == null ||
        !_mainHandExcludesShield(character)) {
      return character;
    }

    return character.copyWith(
      equipment: character.equipment.copyWith(clearEquippedShieldId: true),
    );
  }

  static bool _mainHandExcludesShield(Character character) =>
      character.equippedMeleeWeapon.excludesShield ||
      (character.equippedThrownWeapon?.excludesShield ?? false);

  static MeleeWeapon createMeleeWeapon(MeleeWeapon weapon, {int? cost}) {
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
      cost: cost ?? weapon.cost,
      isMageWeapon: weapon.isMageWeapon,
      strikeType: weapon.strikeType,
    );
  }

  static RangedWeapon createRangedWeapon(RangedWeapon weapon, {int? cost}) {
    return RangedWeapon(
      catalogId: weapon.catalogId,
      name: weapon.name,
      attackBonus: weapon.attackBonus,
      damageDice: weapon.damageDice,
      damageModifier: weapon.damageModifier,
      shortRange: weapon.shortRange,
      longRange: weapon.longRange,
      reload: weapon.reload,
      ammunitionType: weapon.ammunitionType,
      details: weapon.details,
      isTwoHanded: weapon.isTwoHanded,
      weaponGroup: weapon.weaponGroup,
      mainAttribute: weapon.mainAttribute,
      minStrength: weapon.minStrength,
      cost: cost ?? weapon.cost,
    );
  }
}
