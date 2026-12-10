//lib/services/inventory_catalog_service.dart

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';

/// Adds catalog items to the inventory during play.
///
/// The GM names the price, so the catalog price is never shown or used:
/// the copy stores what the player paid, 0 when the item was free.
class InventoryCatalogService {
  InventoryCatalogService._();

  static List<MeleeWeapon> get meleeWeapons => EquipmentCatalog.meleeWeapons;

  static List<RangedWeapon> get rangedWeapons => EquipmentCatalog.rangedWeapons;

  static List<Ammunition> get ammunition => [
    EquipmentCatalog.arrows,
    EquipmentCatalog.bolts,
  ];

  static List<Armor> get armors => EquipmentCatalog.armors;

  static List<Shield> get shields => EquipmentCatalog.shields;

  /// The other equipment by category, without services such as lodging:
  /// they are used on the spot, not carried.
  static Map<String, List<MiscellaneousItem>> get miscellaneousItems => {
    for (final category in EquipmentCatalog.otherEquipment.entries)
      if (category.value
              .where(
                (item) =>
                    !EquipmentCatalog.serviceItemIds.contains(item.catalogId),
              )
              .toList()
          case final items when items.isNotEmpty)
        category.key: items,
  };

  /// Whether [name] contains [query], ignoring case and the spaces around
  /// the query. An empty query matches every name.
  static bool matchesQuery(String name, String query) {
    final trimmed = query.trim().toLowerCase();

    return trimmed.isEmpty || name.toLowerCase().contains(trimmed);
  }

  /// [money] after paying [amount] copper coins, or null when it is not
  /// enough.
  static CharacterMoney? pay(CharacterMoney money, int amount) {
    if (amount < 0 || amount > money.totalCopperCoins) return null;

    return CharacterMoney(totalCopperCoins: money.totalCopperCoins - amount);
  }

  static MeleeWeapon createMeleeWeapon(MeleeWeapon weapon, int paid) =>
      CharacterEquipmentService.createMeleeWeapon(weapon, cost: paid);

  static RangedWeapon createRangedWeapon(RangedWeapon weapon, int paid) =>
      CharacterEquipmentService.createRangedWeapon(weapon, cost: paid);

  static Armor createArmor(Armor armor, int paid) =>
      CharacterEquipmentService.createArmor(armor, cost: paid);

  static Shield createShield(Shield shield, int paid) =>
      CharacterEquipmentService.createShield(shield, cost: paid);

  /// A new row of [quantity] copies of [item]. Its cost is the amount
  /// paid for the whole row.
  static MiscellaneousItem createMiscellaneousItem(
    MiscellaneousItem item, {
    required int quantity,
    required int paid,
  }) {
    return MiscellaneousItem(
      catalogId: item.catalogId,
      name: item.name,
      quantity: quantity,
      cost: paid,
      details: item.details,
    );
  }

  /// [storage] with [stack] added. A catalog stack joins the stack of the
  /// same catalog ammunition, if there is one, so arrows stay in one row.
  static AmmunitionStorage addAmmunition(
    AmmunitionStorage storage,
    AmmunitionStack stack,
  ) {
    final catalogId = stack.ammunition.catalogId;
    final stacks = [...storage.stacks];

    final index = catalogId == null
        ? -1
        : stacks.indexWhere(
            (existing) => existing.ammunition.catalogId == catalogId,
          );

    if (index < 0) return AmmunitionStorage(stacks: [...stacks, stack]);

    final existing = stacks[index];
    stacks[index] = AmmunitionStack(
      id: existing.id,
      ammunition: existing.ammunition,
      quantity: existing.quantity + stack.quantity,
      purchasedQuantity: existing.purchasedQuantity,
    );

    return AmmunitionStorage(stacks: stacks);
  }
}
