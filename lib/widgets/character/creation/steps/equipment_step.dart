//lib/widgets/character/creation/steps/equipment_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';
import 'package:da_roller/widgets/character/money/money_section.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';

class EquipmentStep extends StatelessWidget {
  final Character character;
  final ValueChanged<Character> onChanged;
  final VoidCallback onRollStartingMoney;
  final bool isRolling;

  const EquipmentStep({
    super.key,
    required this.character,
    required this.onChanged,
    required this.onRollStartingMoney,
    required this.isRolling,
  });

  int _getMiscellaneousItemQuantity(String? catalogId) {
    return character.inventory.miscellaneousItems
        .where((item) => item.catalogId == catalogId)
        .fold(0, (total, item) => total + item.quantity);
  }

  String _itemName(String? catalogId, String name, String languageCode) {
    return getEquipmentName(
      catalogId: catalogId,
      name: name,
      languageCode: languageCode,
    );
  }

  bool get _hasStartingMoney => character.startingMoneyRoll != null;

  int get _strength {
    for (final attribute in character.attributes) {
      if (attribute.name == 'STRENGTH') {
        return attribute.value;
      }
    }

    return 0;
  }

  List<Weapon> get _availableWeapons {
    return [
      ...CharacterEquipmentService.getAvailableMeleeWeapons(character),
      ...CharacterEquipmentService.getAvailableRangedWeapons(character),
    ];
  }

  bool _ownsWeapon(Weapon weapon) {
    return [
      ...character.inventory.meleeWeapons,
      ...character.inventory.rangedWeapons,
    ].any((item) => item.catalogId == weapon.catalogId);
  }

  bool _ownsArmor(Armor armor) {
    return character.inventory.armors.any(
      (item) => item.catalogId == armor.catalogId,
    );
  }

  bool _ownsShield(Shield shield) {
    return character.inventory.shields.any(
      (item) => item.catalogId == shield.catalogId,
    );
  }

  String _formatCost(int cost, AppLocalizations l10n) {
    final silver = cost ~/ 100;
    final copper = cost % 100;
    final sc = l10n.silverCoinsAbbr;
    final cc = l10n.copperCoinsAbbr;

    if (silver == 0) return '$copper $cc';
    if (copper == 0) return '$silver $sc';

    return '$silver $sc $copper $cc';
  }

  String _getWeaponGroupName(WeaponGroup group, String languageCode) {
    return weaponGroupNameTranslations[languageCode]?[group] ??
        weaponGroupNameTranslations['en']![group]!;
  }

  void _addWeapon(Weapon weapon) {
    final updatedCharacter = CharacterEquipmentService.addSelectedWeapon(
      character,
      weapon,
    );

    if (weapon is RangedWeapon) {
      final ammunitionId = weapon.catalogId == 'crossbow'
          ? 'bolts'
          : weapon.weaponGroup == WeaponGroup.bows
          ? 'arrows'
          : null;

      final stack = ammunitionId == null
          ? null
          : updatedCharacter.inventory.ammunitionStorage.stacks
                .where((item) => item.ammunition.catalogId == ammunitionId)
                .firstOrNull;

      onChanged(
        updatedCharacter.copyWith(
          equipment: updatedCharacter.equipment.copyWith(
            equippedRangedWeaponId:
                updatedCharacter.inventory.rangedWeapons.last.id,
            equippedAmmunitionId: stack?.id,
          ),
        ),
      );

      return;
    }

    if (weapon is MeleeWeapon) {
      onChanged(
        updatedCharacter.copyWith(
          equipment: updatedCharacter.equipment.copyWith(
            equippedMeleeWeaponId:
                updatedCharacter.inventory.meleeWeapons.last.id,
          ),
        ),
      );
    }
  }

  void _equipMeleeWeapon(String id) {
    onChanged(
      character.copyWith(
        equipment: character.equipment.copyWith(equippedMeleeWeaponId: id),
      ),
    );
  }

  void _equipRangedWeapon(String id) {
    onChanged(
      character.copyWith(
        equipment: character.equipment.copyWith(equippedRangedWeaponId: id),
      ),
    );
  }

  void _equipArmor(String id) {
    onChanged(
      character.copyWith(
        equipment: character.equipment.copyWith(equippedArmorId: id),
      ),
    );
  }

  void _equipShield(String id) {
    onChanged(
      character.copyWith(
        equipment: character.equipment.copyWith(equippedShieldId: id),
      ),
    );
  }

  void _buyArmor(Armor armor) {
    if (character.money.totalCopperCoins < armor.cost || _ownsArmor(armor)) {
      return;
    }

    final newArmor = CharacterEquipmentService.createArmor(armor);

    onChanged(
      character.copyWith(
        inventory: character.inventory.copyWith(
          armors: [...character.inventory.armors, newArmor],
        ),
        equipment: character.equipment.copyWith(equippedArmorId: newArmor.id),
        money: CharacterMoney(
          totalCopperCoins: character.money.totalCopperCoins - armor.cost,
        ),
      ),
    );
  }

  void _buyShield(Shield shield) {
    if (character.money.totalCopperCoins < shield.cost || _ownsShield(shield)) {
      return;
    }

    final newShield = CharacterEquipmentService.createShield(shield);

    onChanged(
      character.copyWith(
        inventory: character.inventory.copyWith(
          shields: [...character.inventory.shields, newShield],
        ),
        equipment: character.equipment.copyWith(equippedShieldId: newShield.id),
        money: CharacterMoney(
          totalCopperCoins: character.money.totalCopperCoins - shield.cost,
        ),
      ),
    );
  }

  // Ammunition purchase and pricing.

  int _getAmmunitionUnitCost(String catalogId) {
    final packCost = EquipmentCatalog.ammunitionCosts[catalogId]!;
    return (packCost + 19) ~/ 20;
  }

  int _getAmmunitionPurchasedQuantity(String catalogId) {
    return character.inventory.ammunitionStorage.stacks
        .where((stack) => stack.ammunition.catalogId == catalogId)
        .fold(0, (total, stack) => total + stack.purchasedQuantity);
  }

  void _changeAmmunitionQuantity(String catalogId, int change) {
    if (change != 1 && change != -1) return;

    final unitCost = _getAmmunitionUnitCost(catalogId);
    final stacks = [...character.inventory.ammunitionStorage.stacks];

    final existingIndex = stacks.indexWhere(
      (stack) => stack.ammunition.catalogId == catalogId,
    );

    final existing = existingIndex >= 0 ? stacks[existingIndex] : null;
    final purchasedQuantity = existing?.purchasedQuantity ?? 0;

    // The first purchase adds 20 units. Further purchases add one.
    final quantityChange = change > 0 ? (purchasedQuantity == 0 ? 20 : 1) : -1;

    // Free ammunition cannot be sold.
    if (change < 0 && purchasedQuantity == 0) {
      return;
    }

    final transactionCost = quantityChange > 0
        ? quantityChange * unitCost
        : -unitCost;

    if (transactionCost > 0 &&
        character.money.totalCopperCoins < transactionCost) {
      return;
    }

    final ammunition = catalogId == 'arrows'
        ? EquipmentCatalog.arrows
        : EquipmentCatalog.bolts;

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
        ammunition: ammunition,
        quantity: newQuantity,
        purchasedQuantity: newPurchasedQuantity,
      );

      stacks.add(newStack);
      stackId = newStack.id;
    }

    final equipment =
        newQuantity == 0 &&
            character.equipment.equippedAmmunitionId == existing?.id
        ? character.equipment.copyWith(clearEquippedAmmunitionId: true)
        : character.equipment.equippedAmmunitionId == null && stackId != null
        ? character.equipment.copyWith(equippedAmmunitionId: stackId)
        : character.equipment;

    onChanged(
      character.copyWith(
        inventory: character.inventory.copyWith(
          ammunitionStorage: AmmunitionStorage(stacks: stacks),
        ),
        equipment: equipment,
        money: CharacterMoney(
          totalCopperCoins: character.money.totalCopperCoins - transactionCost,
        ),
      ),
    );
  }

  void _changeMiscellaneousItemQuantity(MiscellaneousItem item, int change) {
    final cost = item.cost;

    if (cost == null) return;

    final items = [...character.inventory.miscellaneousItems];

    final existingIndex = items.indexWhere(
      (existing) => existing.catalogId == item.catalogId,
    );

    final currentQuantity = existingIndex >= 0
        ? items[existingIndex].quantity
        : 0;

    if (change > 0 && character.money.totalCopperCoins < cost) {
      return;
    }

    if (change < 0 && currentQuantity == 0) {
      return;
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

    onChanged(
      character.copyWith(
        inventory: character.inventory.copyWith(miscellaneousItems: items),
        money: CharacterMoney(
          totalCopperCoins: character.money.totalCopperCoins - (change * cost),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMoneySection(l10n),
        const SizedBox(height: 24),
        _buildStartingEquipmentSection(l10n),
        const SizedBox(height: 24),
        _buildWeaponSelectionSection(l10n),
        const SizedBox(height: 24),
        _buildOwnedWeaponsSection(l10n),
        const SizedBox(height: 24),
        _buildArmorSection(l10n),
        const SizedBox(height: 24),
        _buildShieldSection(l10n),
        const SizedBox(height: 24),
        _buildAmmunitionSection(l10n),
        const SizedBox(height: 24),
        _buildOtherEquipmentSection(l10n),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CreationSectionTitle(title),
    );
  }

  Widget _buildMoneySection(AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(l10n.startingMoney),
            Row(
              children: [
                Expanded(
                  child: MoneySection(
                    money: character.money,
                    onChanged: (_) {},
                    readOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                DiceRollButton(
                  diceCount: 3,
                  subject: l10n.startingMoneySubject,
                  isRolling: isRolling,
                  isRolled: _hasStartingMoney,
                  onPressed: onRollStartingMoney,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (!_hasStartingMoney)
              Text(l10n.startingMoneyHint)
            else
              Text(l10n.startingMoneyUseHint),
          ],
        ),
      ),
    );
  }

  Widget _buildStartingEquipmentSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    final items = character.inventory.miscellaneousItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.startingEquipment),
        if (items.isEmpty)
          Text(l10n.noStartingEquipment)
        else
          ...items.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.backpack_outlined),
              title: Text(_itemName(item.catalogId, item.name, languageCode)),
              subtitle: item.quantity > 1
                  ? Text(l10n.quantity(item.quantity))
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildWeaponSelectionSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    final availableWeapons = _availableWeapons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.chooseYourWeapons),
        Text(l10n.chooseWeaponsHint),
        const SizedBox(height: 12),
        if (availableWeapons.isEmpty)
          Text(l10n.noWeaponsForClass)
        else
          ...availableWeapons.map((weapon) {
            final owned = _ownsWeapon(weapon);
            final insufficientStrength =
                CharacterEquipmentService.hasStrengthRequirementWarning(
                  weapon,
                  _strength,
                );

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(
                  _itemName(weapon.catalogId, weapon.name, languageCode),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weapon.weaponGroup == null ? l10n.unknownGroup : _getWeaponGroupName(weapon.weaponGroup!, languageCode)}'
                      ' • ${weapon.damageDice}d6'
                      '${weapon.damageModifier >= 0 ? '+' : ''}'
                      '${weapon.damageModifier}',
                    ),
                    if (weapon.minStrength != null)
                      Text(l10n.minimumStrength(weapon.minStrength!)),
                    if (insufficientStrength)
                      Text(
                        l10n.strengthBelowRequirement,
                        style: const TextStyle(color: Colors.orange),
                      ),
                    if (weapon is RangedWeapon)
                      Text(l10n.range(weapon.shortRange, weapon.longRange)),
                    if (weapon is RangedWeapon &&
                        weapon.weaponGroup == WeaponGroup.bows)
                      Text(
                        weapon.catalogId == 'crossbow'
                            ? l10n.includes20Bolts
                            : l10n.includes20Arrows,
                      ),
                  ],
                ),
                trailing: owned
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      )
                    : TextButton(
                        onPressed: () => _addWeapon(weapon),
                        child: Text(l10n.addFree),
                      ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildOwnedWeaponsSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    final meleeWeapons = character.inventory.meleeWeapons;
    final rangedWeapons = character.inventory.rangedWeapons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.yourWeapons),
        if (meleeWeapons.isNotEmpty) ...[
          Text(
            l10n.meleeWeapons,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          RadioGroup<String>(
            groupValue: character.equipment.equippedMeleeWeaponId,
            onChanged: (id) {
              if (id != null) _equipMeleeWeapon(id);
            },
            child: Column(
              children: meleeWeapons
                  .map(
                    (weapon) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _itemName(weapon.catalogId, weapon.name, languageCode),
                      ),
                      subtitle: Text(
                        '${weapon.damageDice}d6'
                        '${weapon.damageModifier >= 0 ? '+' : ''}'
                        '${weapon.damageModifier}',
                      ),
                      value: weapon.id,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (rangedWeapons.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            l10n.rangedWeapons,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          RadioGroup<String>(
            groupValue: character.equipment.equippedRangedWeaponId,
            onChanged: (id) {
              if (id != null) _equipRangedWeapon(id);
            },
            child: Column(
              children: rangedWeapons
                  .map(
                    (weapon) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _itemName(weapon.catalogId, weapon.name, languageCode),
                      ),
                      subtitle: Text(
                        '${weapon.damageDice}d6'
                        '${weapon.damageModifier >= 0 ? '+' : ''}'
                        '${weapon.damageModifier}',
                      ),
                      value: weapon.id,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildArmorSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.armour),
        RadioGroup<String>(
          groupValue: character.equipment.equippedArmorId,
          onChanged: (id) {
            if (id != null) _equipArmor(id);
          },
          child: Column(
            children: character.inventory.armors
                .map(
                  (armor) => RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _itemName(armor.catalogId, armor.name, languageCode),
                    ),
                    subtitle: Text(
                      l10n.armorStats(armor.armorRating, armor.armorPenalty),
                    ),
                    value: armor.id,
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(),
        Text(
          l10n.availableForPurchase,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        ...EquipmentCatalog.armors.map((armor) {
          final owned = _ownsArmor(armor);
          final canAfford = character.money.totalCopperCoins >= armor.cost;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_itemName(armor.catalogId, armor.name, languageCode)),
            subtitle: Text(
              '${l10n.armorStats(armor.armorRating, armor.armorPenalty)} • '
              '${_formatCost(armor.cost, l10n)}',
            ),
            trailing: owned
                ? const Icon(Icons.check)
                : TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _buyArmor(armor),
                    child: Text(l10n.buy),
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildShieldSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.shields),
        RadioGroup<String>(
          groupValue: character.equipment.equippedShieldId,
          onChanged: (id) {
            if (id != null) _equipShield(id);
          },
          child: Column(
            children: character.inventory.shields
                .map(
                  (shield) => RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _itemName(shield.catalogId, shield.name, languageCode),
                    ),
                    subtitle: Text(l10n.defenseBonus(shield.defenseBonus)),
                    value: shield.id,
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(),
        Text(
          l10n.availableForPurchase,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        ...EquipmentCatalog.shields.map((shield) {
          final owned = _ownsShield(shield);
          final canAfford = character.money.totalCopperCoins >= shield.cost;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_itemName(shield.catalogId, shield.name, languageCode)),
            subtitle: Text(
              '${l10n.defenseBonus(shield.defenseBonus)} • '
              '${_formatCost(shield.cost, l10n)}',
            ),
            trailing: owned
                ? const Icon(Icons.check)
                : TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _buyShield(shield),
                    child: Text(l10n.buy),
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildAmmunitionSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    final stacks = character.inventory.ammunitionStorage.stacks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.ammunition),
        if (stacks.isEmpty)
          Text(l10n.noAmmunition)
        else
          ...stacks.map(
            (stack) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _itemName(
                  stack.ammunition.catalogId,
                  stack.ammunition.name,
                  languageCode,
                ),
              ),
              subtitle: Text(l10n.quantity(stack.quantity)),
              trailing: character.equipment.equippedAmmunitionId == stack.id
                  ? const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 20,
                    )
                  : null,
            ),
          ),
        const Divider(),
        Text(
          l10n.availableForPurchase,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        ...[EquipmentCatalog.arrows, EquipmentCatalog.bolts].map((ammunition) {
          final id = ammunition.catalogId!;
          final unitCost = _getAmmunitionUnitCost(id);
          final quantity = _getAmmunitionPurchasedQuantity(id);
          final purchaseQuantity = quantity == 0 ? 20 : 1;
          final purchaseCost = unitCost * purchaseQuantity;
          final canAfford = character.money.totalCopperCoins >= purchaseCost;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              _itemName(ammunition.catalogId, ammunition.name, languageCode),
            ),
            subtitle: Text(
              quantity == 0
                  ? l10n.costFor20(_formatCost(purchaseCost, l10n))
                  : l10n.costPerUnit(_formatCost(unitCost, l10n)),
            ),
            trailing: quantity == 0
                ? TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _changeAmmunitionQuantity(id, 1),
                    child: Text(l10n.buy20),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _changeAmmunitionQuantity(id, -1),
                        icon: const Icon(Icons.remove),
                      ),
                      Text(
                        '$quantity',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        onPressed: !_hasStartingMoney || !canAfford
                            ? null
                            : () => _changeAmmunitionQuantity(id, 1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildOtherEquipmentSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.otherEquipment),
        ...EquipmentCatalog.otherEquipment.entries.map((category) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              title: Text(getEquipmentCategoryName(category.key, languageCode)),
              children: category.value.map((item) {
                final cost = item.cost!;
                final quantity = _getMiscellaneousItemQuantity(item.catalogId);
                final canAfford = character.money.totalCopperCoins >= cost;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(
                    _itemName(item.catalogId, item.name, languageCode),
                  ),
                  subtitle: Text(_formatCost(cost, l10n)),
                  trailing: quantity == 0
                      ? TextButton(
                          onPressed: !_hasStartingMoney || !canAfford
                              ? null
                              : () => _changeMiscellaneousItemQuantity(item, 1),
                          child: Text(l10n.buy),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () =>
                                  _changeMiscellaneousItemQuantity(item, -1),
                              icon: const Icon(Icons.remove),
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              onPressed: !_hasStartingMoney || !canAfford
                                  ? null
                                  : () => _changeMiscellaneousItemQuantity(
                                      item,
                                      1,
                                    ),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}
