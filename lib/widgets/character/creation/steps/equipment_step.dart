//lib/widgets/character/creation/steps/equipment_step.dart

import 'package:material_ui/material_ui.dart';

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

  int _getMiscellaneousItemQuantity(String name) {
    return character.inventory.miscellaneousItems
        .where((item) => item.name == name)
        .fold(0, (total, item) => total + item.quantity);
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
    ].any((item) => item.name == weapon.name);
  }

  bool _ownsArmor(Armor armor) {
    return character.inventory.armors.any((item) => item.name == armor.name);
  }

  bool _ownsShield(Shield shield) {
    return character.inventory.shields.any((item) => item.name == shield.name);
  }

  String _formatCost(int cost) {
    final silver = cost ~/ 100;
    final copper = cost % 100;

    if (silver == 0) return '$copper CC';
    if (copper == 0) return '$silver SC';

    return '$silver SC $copper CC';
  }

  String _getWeaponGroupName(WeaponGroup group) {
    return weaponGroupNameTranslations['en']![group]!;
  }

  void _addWeapon(Weapon weapon) {
    final updatedCharacter = CharacterEquipmentService.addSelectedWeapon(
      character,
      weapon,
    );

    if (weapon is RangedWeapon) {
      final ammunitionName = weapon.name == 'Crossbow'
          ? 'Bolts'
          : weapon.weaponGroup == WeaponGroup.bows
          ? 'Arrows'
          : null;

      final stack = ammunitionName == null
          ? null
          : updatedCharacter.inventory.ammunitionStorage.stacks
                .where((item) => item.ammunition.name == ammunitionName)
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

  int _getAmmunitionUnitCost(String name) {
    final packCost = EquipmentCatalog.ammunitionCosts[name]!;
    return (packCost + 19) ~/ 20;
  }

  int _getAmmunitionPurchasedQuantity(String name) {
    return character.inventory.ammunitionStorage.stacks
        .where((stack) => stack.ammunition.name == name)
        .fold(0, (total, stack) => total + stack.purchasedQuantity);
  }

  void _changeAmmunitionQuantity(String name, int change) {
    if (change != 1 && change != -1) return;

    final unitCost = _getAmmunitionUnitCost(name);
    final stacks = [...character.inventory.ammunitionStorage.stacks];

    final existingIndex = stacks.indexWhere(
      (stack) => stack.ammunition.name == name,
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

    final ammunition = name == 'Arrows'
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
      (existing) => existing.name == item.name,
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
        name: existing.name,
        quantity: newQuantity,
        cost: existing.cost,
        details: existing.details,
      );
    } else {
      items.add(
        MiscellaneousItem(name: item.name, quantity: newQuantity, cost: cost),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMoneySection(),
        const SizedBox(height: 24),
        _buildStartingEquipmentSection(),
        const SizedBox(height: 24),
        _buildWeaponSelectionSection(),
        const SizedBox(height: 24),
        _buildOwnedWeaponsSection(),
        const SizedBox(height: 24),
        _buildArmorSection(),
        const SizedBox(height: 24),
        _buildShieldSection(),
        const SizedBox(height: 24),
        _buildAmmunitionSection(),
        const SizedBox(height: 24),
        _buildOtherEquipmentSection(),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CreationSectionTitle(title),
    );
  }

  Widget _buildMoneySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Starting Money'),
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
                  subject: 'starting money',
                  isRolling: isRolling,
                  isRolled: _hasStartingMoney,
                  onPressed: onRollStartingMoney,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (!_hasStartingMoney)
              const Text('Roll 3d6 to determine your starting money.')
            else
              const Text(
                'Use your starting money to purchase additional equipment.',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartingEquipmentSection() {
    final items = character.inventory.miscellaneousItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Starting Equipment'),
        if (items.isEmpty)
          const Text('No starting equipment.')
        else
          ...items.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.backpack_outlined),
              title: Text(item.name),
              subtitle: item.quantity > 1
                  ? Text('Quantity: ${item.quantity}')
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildWeaponSelectionSection() {
    final availableWeapons = _availableWeapons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Choose Your Weapons'),
        const Text(
          'Weapons available to your class are free. '
          'You can choose as many as you want.',
        ),
        const SizedBox(height: 12),
        if (availableWeapons.isEmpty)
          const Text('No weapons available for this class.')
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
                title: Text(weapon.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weapon.weaponGroup == null ? 'Unknown group' : _getWeaponGroupName(weapon.weaponGroup!)}'
                      ' • ${weapon.damageDice}d6'
                      '${weapon.damageModifier >= 0 ? '+' : ''}'
                      '${weapon.damageModifier}',
                    ),
                    if (weapon.minStrength != null)
                      Text('Minimum Strength: ${weapon.minStrength}'),
                    if (insufficientStrength)
                      const Text(
                        'Your Strength is below the requirement.',
                        style: TextStyle(color: Colors.orange),
                      ),
                    if (weapon is RangedWeapon)
                      Text('Range: ${weapon.shortRange}/${weapon.longRange}'),
                    if (weapon is RangedWeapon &&
                        weapon.weaponGroup == WeaponGroup.bows)
                      Text(
                        weapon.name == 'Crossbow'
                            ? 'Includes 20 bolts'
                            : 'Includes 20 arrows',
                      ),
                  ],
                ),
                trailing: owned
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : TextButton(
                        onPressed: () => _addWeapon(weapon),
                        child: const Text('Add free'),
                      ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildOwnedWeaponsSection() {
    final meleeWeapons = character.inventory.meleeWeapons;
    final rangedWeapons = character.inventory.rangedWeapons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Your Weapons'),
        if (meleeWeapons.isNotEmpty) ...[
          const Text(
            'Melee Weapons',
            style: TextStyle(fontWeight: FontWeight.bold),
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
                      title: Text(weapon.name),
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
          const Text(
            'Ranged Weapons',
            style: TextStyle(fontWeight: FontWeight.bold),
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
                      title: Text(weapon.name),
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

  Widget _buildArmorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Armour'),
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
                    title: Text(armor.name),
                    subtitle: Text(
                      'AR ${armor.armorRating} • Penalty ${armor.armorPenalty}',
                    ),
                    value: armor.id,
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(),
        const Text(
          'Available for purchase',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...EquipmentCatalog.armors.map((armor) {
          final owned = _ownsArmor(armor);
          final canAfford = character.money.totalCopperCoins >= armor.cost;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(armor.name),
            subtitle: Text(
              'AR ${armor.armorRating} • '
              'Penalty ${armor.armorPenalty} • '
              '${_formatCost(armor.cost)}',
            ),
            trailing: owned
                ? const Icon(Icons.check)
                : TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _buyArmor(armor),
                    child: const Text('Buy'),
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildShieldSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Shields'),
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
                    title: Text(shield.name),
                    subtitle: Text('+${shield.defenseBonus} Defense'),
                    value: shield.id,
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(),
        const Text(
          'Available for purchase',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...EquipmentCatalog.shields.map((shield) {
          final owned = _ownsShield(shield);
          final canAfford = character.money.totalCopperCoins >= shield.cost;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(shield.name),
            subtitle: Text(
              '+${shield.defenseBonus} Defense • '
              '${_formatCost(shield.cost)}',
            ),
            trailing: owned
                ? const Icon(Icons.check)
                : TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _buyShield(shield),
                    child: const Text('Buy'),
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildAmmunitionSection() {
    final stacks = character.inventory.ammunitionStorage.stacks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Ammunition'),
        if (stacks.isEmpty)
          const Text('No ammunition.')
        else
          ...stacks.map(
            (stack) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(stack.ammunition.name),
              subtitle: Text('Quantity: ${stack.quantity}'),
              trailing: character.equipment.equippedAmmunitionId == stack.id
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
            ),
          ),
        const Divider(),
        const Text(
          'Available for purchase',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...['Arrows', 'Bolts'].map((name) {
          final unitCost = _getAmmunitionUnitCost(name);
          final quantity = _getAmmunitionPurchasedQuantity(name);
          final purchaseQuantity = quantity == 0 ? 20 : 1;
          final purchaseCost = unitCost * purchaseQuantity;
          final canAfford = character.money.totalCopperCoins >= purchaseCost;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(
              quantity == 0
                  ? '${_formatCost(purchaseCost)} for 20'
                  : '${_formatCost(unitCost)} per unit',
            ),
            trailing: quantity == 0
                ? TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _changeAmmunitionQuantity(name, 1),
                    child: const Text('Buy 20'),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _changeAmmunitionQuantity(name, -1),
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
                            : () => _changeAmmunitionQuantity(name, 1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildOtherEquipmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Other Equipment'),
        ...EquipmentCatalog.otherEquipment.entries.map((category) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              title: Text(category.key),
              children: category.value.map((item) {
                final cost = item.cost!;
                final quantity = _getMiscellaneousItemQuantity(item.name);
                final canAfford = character.money.totalCopperCoins >= cost;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(item.name),
                  subtitle: Text(_formatCost(cost)),
                  trailing: quantity == 0
                      ? TextButton(
                          onPressed: !_hasStartingMoney || !canAfford
                              ? null
                              : () => _changeMiscellaneousItemQuantity(item, 1),
                          child: const Text('Buy'),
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
