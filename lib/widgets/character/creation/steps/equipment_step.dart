//lib/widgets/character/creation/steps/equipment_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/l10n/strike_type_l10n.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/widgets/character/common/armor_type_name.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';
import 'package:da_roller/widgets/character/common/cost_format.dart';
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

  bool _canAfford(int cost) => character.money.totalCopperCoins >= cost;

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
      CharacterEquipmentService.changeAmmunitionPacks(
        character,
        catalogId,
        change,
      ),
    );
  }

  /// The -/+ counter of an item. A null callback disables its button.
  /// Each button has a tooltip, also when it is disabled: then it says
  /// why.
  Widget _buildCounter(
    int quantity, {
    required VoidCallback? onRemove,
    required String removeTooltip,
    required VoidCallback? onAdd,
    required String addTooltip,
    bool compact = false,
  }) {
    final density = compact ? VisualDensity.compact : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: removeTooltip,
          child: IconButton(
            visualDensity: density,
            onPressed: onRemove,
            icon: const Icon(Icons.remove),
          ),
        ),
        Text(
          '$quantity',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Tooltip(
          message: addTooltip,
          child: IconButton(
            visualDensity: density,
            onPressed: onAdd,
            icon: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  /// A text button with a tooltip, shown also when it is disabled.
  Widget _buildTextButton(
    String label, {
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: TextButton(onPressed: onPressed, child: Text(label)),
    );
  }

  /// Why a purchase is not possible now: money is not rolled yet, or
  /// there is not enough of it.
  String _purchaseBlockedTooltip(AppLocalizations l10n) {
    return _hasStartingMoney
        ? l10n.notEnoughFundsTooltip
        : l10n.rollStartingMoneyFirstTooltip;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMoneySection(l10n),
        const SizedBox(height: 24),
        _buildWeaponSelectionSection(l10n),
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

  Widget _buildWeaponSelectionSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    final options = CharacterEquipmentService.getFreeWeaponOptions(character);
    final total = CharacterEquipmentService.getFreeWeaponCount(character);
    final chosen = character.startingWeaponIds.length;

    // Options grouped by weapon group, in catalog order.
    final groups = <WeaponGroup, List<Weapon>>{};

    for (final weapon in options) {
      groups.putIfAbsent(weapon.weaponGroup!, () => []).add(weapon);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.chooseYourWeapons),
        Text(l10n.chooseWeaponsHint),
        if (CharacterEquipmentService.getRequiredStartingWeapon(character) !=
            null)
          Text(l10n.mageStaffHint),
        const SizedBox(height: 8),
        Text(
          l10n.freeWeaponsChosen(chosen, total),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (groups.isEmpty)
          Text(l10n.noWeaponsForClass)
        else
          ...groups.entries.map(
            (group) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              // The weapon cards set the row height. The group card is
              // positioned, so it stretches to that height without
              // measuring the cards twice.
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 100),
                    child: Column(
                      children: group.value
                          .map(
                            (weapon) => _buildFreeWeaponCard(
                              weapon,
                              l10n,
                              languageCode,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    width: 100,
                    bottom: 0,
                    child: Card(
                      // Same bottom margin as the weapon cards, so the
                      // bottoms line up.
                      margin: const EdgeInsets.only(right: 8, bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Center(
                          child: Text(
                            _getWeaponGroupName(group.key, languageCode),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFreeWeaponCard(
    Weapon weapon,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final chosenQuantity =
        CharacterEquipmentService.getChosenFreeWeaponQuantity(
          character,
          weapon.catalogId,
        );
    // The Mage's Staff is counted too, but only chosen copies can be
    // removed.
    final quantity =
        chosenQuantity +
        CharacterEquipmentService.getGivenWeaponQuantity(
          character,
          weapon.catalogId,
        );
    final strongEnough = CharacterEquipmentService.meetsStrengthRequirement(
      character,
      weapon,
    );
    final canChoose = CharacterEquipmentService.canChooseFreeWeapon(
      character,
      weapon,
    );

    void choose() =>
        _apply(CharacterEquipmentService.chooseFreeWeapon(character, weapon));

    final name = _itemName(weapon.catalogId, weapon.name, languageCode);

    // Why the weapon cannot be chosen now.
    final chooseBlockedTooltip = strongEnough
        ? l10n.freeWeaponLimitReachedTooltip
        : l10n.notEnoughStrengthTooltip;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        enabled: strongEnough,
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        title: Text(name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${weapon.damageDice}d6'
              '${weapon.damageModifier >= 0 ? '+' : ''}'
              '${weapon.damageModifier}',
            ),
            if (weapon.isTwoHanded) Text(l10n.twoHandedWeapon),
            if (weapon case MeleeWeapon(:final strikeType?))
              Text(l10n.strikeTypeName(strikeType)),
            if (weapon.minStrength != null)
              Text(
                l10n.minimumStrength(weapon.minStrength!),
                style: strongEnough
                    ? null
                    : const TextStyle(color: AppColors.warning),
              ),
          ],
        ),
        trailing: quantity == 0
            ? _buildTextButton(
                l10n.addFree,
                onPressed: canChoose ? choose : null,
                tooltip: canChoose
                    ? l10n.chooseFreeWeaponTooltip
                    : chooseBlockedTooltip,
              )
            : _buildCounter(
                quantity,
                compact: true,
                onRemove: chosenQuantity == 0
                    ? null
                    : () => _apply(
                        CharacterEquipmentService.removeFreeWeapon(
                          character,
                          weapon.catalogId,
                        ),
                      ),
                removeTooltip: chosenQuantity == 0
                    ? l10n.freeWeaponCannotBeRemovedTooltip
                    : l10n.removeFreeWeaponTooltip(name),
                onAdd: canChoose ? choose : null,
                addTooltip: canChoose
                    ? l10n.addFreeWeaponTooltip(name)
                    : chooseBlockedTooltip,
              ),
      ),
    );
  }

  Widget _buildArmorSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.armour),
        ...EquipmentCatalog.armors.map((armor) {
          final quantity = CharacterEquipmentService.getArmorQuantity(
            character,
            armor,
          );
          final canBuy =
              _hasStartingMoney &&
              CharacterEquipmentService.canBuyArmor(character, armor);

          void buy() =>
              _apply(CharacterEquipmentService.buyArmor(character, armor));

          final name = _itemName(armor.catalogId, armor.name, languageCode);
          final canSell = CharacterEquipmentService.canSellArmor(
            character,
            armor,
          );

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(
              '${armorTypeName(l10n, armor.type)} • '
              '${l10n.armorStats(armor.armorRating, armor.armorPenalty)} • '
              '${formatCost(armor.cost, l10n)}',
            ),
            // Any number of copies can be bought. The starting armour
            // always keeps one copy.
            trailing: quantity == 0
                ? _buildTextButton(
                    l10n.buy,
                    onPressed: canBuy ? buy : null,
                    tooltip: canBuy
                        ? l10n.buyItemTooltip(name)
                        : _purchaseBlockedTooltip(l10n),
                  )
                : _buildCounter(
                    quantity,
                    onRemove: canSell
                        ? () => _apply(
                            CharacterEquipmentService.sellArmor(
                              character,
                              armor,
                            ),
                          )
                        : null,
                    removeTooltip: canSell
                        ? l10n.sellOneTooltip(name)
                        : l10n.cannotSellClassItemTooltip,
                    onAdd: canBuy ? buy : null,
                    addTooltip: canBuy
                        ? l10n.buyOneMoreTooltip(name)
                        : _purchaseBlockedTooltip(l10n),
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
        ...EquipmentCatalog.shields.map((shield) {
          final quantity = CharacterEquipmentService.getShieldQuantity(
            character,
            shield,
          );
          final canBuy =
              _hasStartingMoney &&
              CharacterEquipmentService.canBuyShield(character, shield);

          void buy() =>
              _apply(CharacterEquipmentService.buyShield(character, shield));

          final name = _itemName(shield.catalogId, shield.name, languageCode);
          final canSell = CharacterEquipmentService.canSellShield(
            character,
            shield,
          );

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(
              '${l10n.defenseBonus(shield.defenseBonus)} • '
              '${formatCost(shield.cost, l10n)}',
            ),
            // Any number of copies can be bought. The starting shield
            // always keeps one copy.
            trailing: quantity == 0
                ? _buildTextButton(
                    l10n.buy,
                    onPressed: canBuy ? buy : null,
                    tooltip: canBuy
                        ? l10n.buyItemTooltip(name)
                        : _purchaseBlockedTooltip(l10n),
                  )
                : _buildCounter(
                    quantity,
                    onRemove: canSell
                        ? () => _apply(
                            CharacterEquipmentService.sellShield(
                              character,
                              shield,
                            ),
                          )
                        : null,
                    removeTooltip: canSell
                        ? l10n.sellOneTooltip(name)
                        : l10n.cannotSellClassItemTooltip,
                    onAdd: canBuy ? buy : null,
                    addTooltip: canBuy
                        ? l10n.buyOneMoreTooltip(name)
                        : _purchaseBlockedTooltip(l10n),
                  ),
          );
        }),
      ],
    );
  }

  Widget _buildAmmunitionSection(AppLocalizations l10n) {
    final languageCode = l10n.localeName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(l10n.ammunition),
        ...[EquipmentCatalog.arrows, EquipmentCatalog.bolts].map((ammunition) {
          final id = ammunition.catalogId!;
          final packCost = CharacterEquipmentService.getAmmunitionPackCost(id);
          // Bought packs only: free arrows from a bow cannot be sold.
          final packs = CharacterEquipmentService.getAmmunitionPurchasedPacks(
            character,
            id,
          );
          final canBuy = _hasStartingMoney && _canAfford(packCost);
          final name = _itemName(
            ammunition.catalogId,
            ammunition.name,
            languageCode,
          );
          final packName = l10n.ammunitionPackName(name);

          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(packName),
            subtitle: Text(formatCost(packCost, l10n)),
            trailing: packs == 0
                ? _buildTextButton(
                    l10n.buy,
                    onPressed: canBuy ? () => _changeAmmunition(id, 1) : null,
                    tooltip: canBuy
                        ? l10n.buyItemTooltip(packName)
                        : _purchaseBlockedTooltip(l10n),
                  )
                : _buildCounter(
                    packs,
                    onRemove: () => _changeAmmunition(id, -1),
                    removeTooltip: l10n.sellOnePackTooltip(name),
                    onAdd: canBuy ? () => _changeAmmunition(id, 1) : null,
                    addTooltip: canBuy
                        ? l10n.buyOneMorePackTooltip(name)
                        : _purchaseBlockedTooltip(l10n),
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
        ...CharacterEquipmentService.getPurchasableOtherEquipment().entries.map(
          (category) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ExpansionTile(
                title: Text(
                  getEquipmentCategoryName(category.key, languageCode),
                ),
                children: category.value.map((item) {
                  final cost = item.cost!;
                  final quantity =
                      CharacterEquipmentService.getMiscellaneousItemQuantity(
                        character,
                        item.catalogId,
                      );
                  final canBuy = _hasStartingMoney && _canAfford(cost);
                  // Free starting items, such as the Backpack, keep their
                  // copies.
                  final canSell =
                      CharacterEquipmentService.canSellMiscellaneousItem(
                        character,
                        item.catalogId,
                      );
                  final name = _itemName(
                    item.catalogId,
                    item.name,
                    languageCode,
                  );

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    title: Text(name),
                    subtitle: Text(formatCost(cost, l10n)),
                    trailing: quantity == 0
                        ? _buildTextButton(
                            l10n.buy,
                            onPressed: canBuy
                                ? () => _changeItem(item, 1)
                                : null,
                            tooltip: canBuy
                                ? l10n.buyItemTooltip(name)
                                : _purchaseBlockedTooltip(l10n),
                          )
                        : _buildCounter(
                            quantity,
                            onRemove: canSell
                                ? () => _changeItem(item, -1)
                                : null,
                            removeTooltip: canSell
                                ? l10n.sellOneTooltip(name)
                                : l10n.startingItemCannotBeSoldTooltip,
                            onAdd: canBuy ? () => _changeItem(item, 1) : null,
                            addTooltip: canBuy
                                ? l10n.buyOneMoreTooltip(name)
                                : _purchaseBlockedTooltip(l10n),
                          ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }
}
