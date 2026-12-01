//lib/widgets/character/creation/steps/equipment_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';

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

  bool get _hasStartingMoney => character.money.totalCopperCoins > 0;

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

  String _formatMoney(CharacterMoney money) {
    final parts = <String>[];

    if (money.goldCoins > 0) {
      parts.add('${money.goldCoins} GC');
    }

    if (money.silverCoins > 0) {
      parts.add('${money.silverCoins} SC');
    }

    if (money.copperCoins > 0) {
      parts.add('${money.copperCoins} CC');
    }

    return parts.isEmpty ? '0 CC' : parts.join(' ');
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

  void _buyAmmunition(String name) {
    final cost = EquipmentCatalog.ammunitionCosts[name];

    if (cost == null || character.money.totalCopperCoins < cost) {
      return;
    }

    final ammunition = name == 'Arrows'
        ? EquipmentCatalog.arrows
        : EquipmentCatalog.bolts;

    final stacks = [...character.inventory.ammunitionStorage.stacks];

    final existingIndex = stacks.indexWhere(
      (stack) => stack.ammunition.name == name,
    );

    String stackId;

    if (existingIndex >= 0) {
      final existing = stacks[existingIndex];

      stacks[existingIndex] = AmmunitionStack(
        id: existing.id,
        ammunition: existing.ammunition,
        quantity: existing.quantity + 20,
      );

      stackId = existing.id;
    } else {
      final newStack = AmmunitionStack(ammunition: ammunition, quantity: 20);

      stacks.add(newStack);
      stackId = newStack.id;
    }

    onChanged(
      character.copyWith(
        inventory: character.inventory.copyWith(
          ammunitionStorage: AmmunitionStorage(stacks: stacks),
        ),
        equipment: character.equipment.copyWith(equippedAmmunitionId: stackId),
        money: CharacterMoney(
          totalCopperCoins: character.money.totalCopperCoins - cost,
        ),
      ),
    );
  }

  void _buyMiscellaneousItem(MiscellaneousItem item) {
    final cost = item.cost;

    if (cost == null || character.money.totalCopperCoins < cost) {
      return;
    }

    final items = [...character.inventory.miscellaneousItems];

    final existingIndex = items.indexWhere(
      (existing) => existing.name == item.name,
    );

    if (existingIndex >= 0) {
      final existing = items[existingIndex];

      items[existingIndex] = MiscellaneousItem(
        id: existing.id,
        name: existing.name,
        quantity: existing.quantity + 1,
        cost: item.cost,
        details: existing.details,
      );
    } else {
      items.add(
        MiscellaneousItem(name: item.name, quantity: 1, cost: item.cost),
      );
    }

    onChanged(
      character.copyWith(
        inventory: character.inventory.copyWith(miscellaneousItems: items),
        money: CharacterMoney(
          totalCopperCoins: character.money.totalCopperCoins - cost,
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
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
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
            Text(
              _hasStartingMoney
                  ? _formatMoney(character.money)
                  : '50 SC + 3d6 SC',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (!_hasStartingMoney)
              const Text('Roll 3d6 to determine your starting money.')
            else
              const Text(
                'Use your starting money to purchase additional equipment.',
              ),
            const SizedBox(height: 12),
            if (!_hasStartingMoney)
              FilledButton.icon(
                onPressed: isRolling ? null : onRollStartingMoney,
                icon: const Icon(Icons.casino),
                label: Text(isRolling ? 'Rolling...' : 'Roll 3d6'),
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
                      '${weapon.weaponGroup?.displayName ?? 'Unknown group'}'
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
          'Available for purchase (20 per pack)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...['Arrows', 'Bolts'].map((name) {
          final cost = EquipmentCatalog.ammunitionCosts[name]!;

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(_formatCost(cost)),
            trailing: TextButton(
              onPressed:
                  !_hasStartingMoney || character.money.totalCopperCoins < cost
                  ? null
                  : () => _buyAmmunition(name),
              child: const Text('Buy 20'),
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
                final canAfford = character.money.totalCopperCoins >= cost;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: Text(item.name),
                  subtitle: Text(_formatCost(cost)),
                  trailing: TextButton(
                    onPressed: !_hasStartingMoney || !canAfford
                        ? null
                        : () => _buyMiscellaneousItem(item),
                    child: const Text('Buy'),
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
