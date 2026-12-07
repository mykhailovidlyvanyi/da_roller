//lib/widgets/character/creation/steps/equipment_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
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

  String _itemName(String? catalogId, String name, String languageCode) {
    return getEquipmentName(
      catalogId: catalogId,
      name: name,
      languageCode: languageCode,
    );
  }

  bool get _hasStartingMoney => character.startingMoneyRoll != null;

  List<Weapon> get _availableWeapons {
    return [
      ...CharacterEquipmentService.getAvailableMeleeWeapons(character),
      ...CharacterEquipmentService.getAvailableRangedWeapons(character),
    ];
  }

  bool _canAfford(int cost) => character.money.totalCopperCoins >= cost;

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

  /// Reports [updated] unless the service left the character unchanged.
  void _apply(Character updated) {
    if (!identical(updated, character)) {
      onChanged(updated);
    }
  }

  void _changeItem(MiscellaneousItem item, int change) {
    _apply(
      CharacterEquipmentService.changeMiscellaneousItemQuantity(
        character,
        item,
        change,
      ),
    );
  }

  void _changeAmmunition(String catalogId, int change) {
    _apply(
      CharacterEquipmentService.changeAmmunitionQuantity(
        character,
        catalogId,
        change,
      ),
    );
  }

  Text? _includedAmmunitionText(RangedWeapon weapon, AppLocalizations l10n) {
    return switch (CharacterEquipmentService.getStartingAmmunition(weapon)
        ?.catalogId) {
      'bolts' => Text(l10n.includes20Bolts),
      'arrows' => Text(l10n.includes20Arrows),
      _ => null,
    };
  }

  void _equip(CharacterEquipment equipment) {
    onChanged(character.copyWith(equipment: equipment));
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
            final owned = CharacterEquipmentService.ownsWeapon(
              character,
              weapon,
            );
            final insufficientStrength =
                CharacterEquipmentService.hasStrengthRequirementWarning(
                  weapon,
                  CharacterEquipmentService.getStrength(character),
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
                    if (weapon is RangedWeapon)
                      ?_includedAmmunitionText(weapon, l10n),
                  ],
                ),
                trailing: owned
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      )
                    : TextButton(
                        onPressed: () => _apply(
                          CharacterEquipmentService.addAndEquipSelectedWeapon(
                            character,
                            weapon,
                          ),
                        ),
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
              if (id != null) {
                _equip(character.equipment.copyWith(equippedMeleeWeaponId: id));
              }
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
              if (id != null) {
                _equip(
                  character.equipment.copyWith(equippedRangedWeaponId: id),
                );
              }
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
            if (id != null) {
              _equip(character.equipment.copyWith(equippedArmorId: id));
            }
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
          final owned = CharacterEquipmentService.ownsArmor(character, armor);
          final canAfford = _canAfford(armor.cost);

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
                        : () => _apply(
                            CharacterEquipmentService.buyArmor(
                              character,
                              armor,
                            ),
                          ),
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
            if (id != null) {
              _equip(character.equipment.copyWith(equippedShieldId: id));
            }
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
          final owned = CharacterEquipmentService.ownsShield(character, shield);
          final canAfford = _canAfford(shield.cost);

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
                        : () => _apply(
                            CharacterEquipmentService.buyShield(
                              character,
                              shield,
                            ),
                          ),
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
          final unitCost = CharacterEquipmentService.getAmmunitionUnitCost(id);
          final quantity =
              CharacterEquipmentService.getAmmunitionPurchasedQuantity(
                character,
                id,
              );
          final purchaseCost =
              unitCost *
              CharacterEquipmentService.getNextAmmunitionPurchaseQuantity(
                character,
                id,
              );
          final canAfford = _canAfford(purchaseCost);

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
                        : () => _changeAmmunition(id, 1),
                    child: Text(l10n.buy20),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _changeAmmunition(id, -1),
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
                            : () => _changeAmmunition(id, 1),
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
                final quantity =
                    CharacterEquipmentService.getMiscellaneousItemQuantity(
                      character,
                      item.catalogId,
                    );
                final canAfford = _canAfford(cost);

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
                              : () => _changeItem(item, 1),
                          child: Text(l10n.buy),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _changeItem(item, -1),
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
                                  : () => _changeItem(item, 1),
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
