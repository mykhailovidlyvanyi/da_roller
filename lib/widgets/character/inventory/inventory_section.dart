// lib/widgets/character/inventory/inventory_section.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/services/inventory_catalog_service.dart';

import 'package:da_roller/widgets/character/common/armor_type_name.dart';
import 'package:da_roller/widgets/character/common/melee_weapon_editor.dart';
import 'package:da_roller/widgets/character/common/range_weapon_editor.dart';
import 'package:da_roller/widgets/character/common/ammunition_editor.dart';
import 'package:da_roller/widgets/character/common/miscellaneous_item_editor.dart';
import 'package:da_roller/widgets/character/common/armor_editor.dart';
import 'package:da_roller/widgets/character/common/shield_editor.dart';
import 'package:da_roller/widgets/character/common/ammunition_type_label.dart';
import 'package:da_roller/widgets/character/common/cost_format.dart';
import 'package:da_roller/widgets/character/inventory/catalog_add_dialog.dart';
import 'package:da_roller/widgets/character/inventory/catalog_item_picker.dart';
import 'package:da_roller/widgets/character/weapons/off_hand_block_text.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';
import 'package:da_roller/widgets/common/tap_tooltip.dart';

/// Item types the inventory list can be filtered by.
enum InventoryItemType {
  meleeWeapon,
  rangedWeapon,
  ammunition,
  armor,
  shield,
  miscellaneous;

  String label(AppLocalizations l10n) => switch (this) {
    meleeWeapon => l10n.meleeWeapon,
    rangedWeapon => l10n.rangedWeapon,
    ammunition => l10n.ammunition,
    armor => l10n.armor,
    shield => l10n.shield,
    miscellaneous => l10n.miscellaneous,
  };
}

class InventorySection extends StatelessWidget {
  final CharacterInventory inventory;
  final CharacterEquipment equipment;

  final ValueChanged<MeleeWeapon> onAddMeleeWeapon;
  final ValueChanged<RangedWeapon> onAddRangedWeapon;

  final ValueChanged<MeleeWeapon> onUpdateMeleeWeapon;
  final ValueChanged<RangedWeapon> onUpdateRangedWeapon;
  final ValueChanged<String> onRemoveMeleeWeapon;
  final ValueChanged<String> onRemoveRangedWeapon;
  final ValueChanged<AmmunitionStorage> onAmmunitionStorageChanged;

  final ValueChanged<MiscellaneousItem> onAddMiscellaneousItem;
  final ValueChanged<MiscellaneousItem> onUpdateMiscellaneousItem;
  final ValueChanged<String> onRemoveMiscellaneousItem;

  final ValueChanged<String?> onEquipMeleeWeapon;

  /// Called with null to take the off-hand weapon off.
  final ValueChanged<String?>? onEquipOffHandWeapon;

  /// Why a weapon cannot go in the off hand. Null when the character cannot
  /// fight with a second weapon: there is then no button for it.
  final OffHandBlock? Function(MeleeWeapon weapon)? offHandBlockOf;
  final ValueChanged<String?> onEquipBow;
  final ValueChanged<String?> onEquipThrownWeapon;
  final ValueChanged<String?> onEquipAmmunition;
  final ValueChanged<String?> onEquipArmor;
  final ValueChanged<String?> onEquipShield;

  final ValueChanged<Armor> onAddArmor;
  final ValueChanged<Shield> onAddShield;
  final ValueChanged<Armor> onUpdateArmor;
  final ValueChanged<Shield> onUpdateShield;
  final ValueChanged<String> onRemoveArmor;
  final ValueChanged<String> onRemoveShield;

  /// Whether the melee weapon editor shows the Mage Weapon toggle: only
  /// for Mages.
  final bool showMageWeapon;

  /// Whether the armour editor shows armour strain: only for Mages.
  final bool showArmorStrain;

  /// The purse, paid from when an item is added from the catalog.
  final CharacterMoney money;
  final ValueChanged<CharacterMoney> onMoneyChanged;

  /// The character's Strength, to warn about weapons that need more.
  final int strength;

  /// Whether the table leaves out equipped items, which the hero next to it
  /// shows (see InventoryBoard).
  final bool hidesEquipped;

  /// Whether the rows fill the height given and scroll inside it.
  final bool fillsHeight;

  /// Wraps the row of an item that can be equipped, to make it draggable.
  final Widget Function(Object item, Widget row)? wrapRow;

  /// The main numbers of an item, shown under its name. Empty for an item
  /// without them.
  final String Function(Object item)? statsOf;

  const InventorySection({
    super.key,
    this.hidesEquipped = false,
    this.fillsHeight = false,
    this.wrapRow,
    this.statsOf,
    required this.inventory,
    required this.equipment,
    required this.onAddMeleeWeapon,
    required this.onAddRangedWeapon,
    required this.onUpdateMeleeWeapon,
    required this.onUpdateRangedWeapon,
    required this.onRemoveMeleeWeapon,
    required this.onRemoveRangedWeapon,
    required this.onAmmunitionStorageChanged,
    required this.onAddMiscellaneousItem,
    required this.onUpdateMiscellaneousItem,
    required this.onRemoveMiscellaneousItem,
    required this.onEquipMeleeWeapon,
    this.onEquipOffHandWeapon,
    this.offHandBlockOf,
    required this.onEquipBow,
    required this.onEquipThrownWeapon,
    required this.onEquipAmmunition,
    required this.onEquipArmor,
    required this.onEquipShield,
    required this.onAddArmor,
    required this.onAddShield,
    required this.onUpdateArmor,
    required this.onUpdateShield,
    required this.onRemoveArmor,
    required this.onRemoveShield,
    required this.money,
    required this.onMoneyChanged,
    required this.strength,
    this.showMageWeapon = false,
    this.showArmorStrain = false,
  });

  // The section after a dialog: shots and a turn taken back change the ammunition
  // while it is open.
  static InventorySection _now(BuildContext context) =>
      switch (context.widget) {
        final InventorySection now => now,
        _ => context.findAncestorWidgetOfExactType<InventorySection>()!,
      };

  Future<void> _addMeleeWeapon(BuildContext context) async {
    final weapon = await MeleeWeaponEditor.show(
      context,
      showMageWeapon: showMageWeapon,
    );

    if (weapon == null || !context.mounted) return;

    onAddMeleeWeapon(weapon);
  }

  Future<void> _addRangedWeapon(BuildContext context) async {
    final weapon = await RangedWeaponEditor.show(context);

    if (weapon == null || !context.mounted) return;

    onAddRangedWeapon(weapon);
  }

  Future<void> _addAmmunition(BuildContext context) async {
    final stack = await AmmunitionEditor.show(context);

    if (stack == null || !context.mounted) return;

    final now = _now(context);
    final updatedStacks = [...now.inventory.ammunitionStorage.stacks, stack];

    now.onAmmunitionStorageChanged(AmmunitionStorage(stacks: updatedStacks));
  }

  Future<void> _addArmor(BuildContext context) async {
    final armor = await ArmorEditor.show(context, showStrain: showArmorStrain);

    if (armor == null || !context.mounted) return;

    onAddArmor(armor);
  }

  Future<void> _addShield(BuildContext context) async {
    final shield = await ShieldEditor.show(context);

    if (shield == null || !context.mounted) return;

    onAddShield(shield);
  }

  Future<void> _addMiscellaneousItem(BuildContext context) async {
    final item = await MiscellaneousItemEditor.show(context);

    if (item == null || !context.mounted) return;

    onAddMiscellaneousItem(item);
  }

  // ---------------------------------------------------------------------------
  // Adding from the catalog
  // ---------------------------------------------------------------------------

  String _name(BuildContext context, String? catalogId, String name) {
    return getEquipmentName(
      catalogId: catalogId,
      name: name,
      languageCode: Localizations.localeOf(context).languageCode,
    );
  }

  /// [weapons] grouped by weapon group, in catalog order.
  List<CatalogGroup<T>> _groupWeapons<T extends Weapon>(
    BuildContext context,
    List<T> weapons,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final groups = <WeaponGroup?, List<T>>{};

    for (final weapon in weapons) {
      groups.putIfAbsent(weapon.weaponGroup, () => []).add(weapon);
    }

    return [
      for (final group in groups.entries)
        CatalogGroup(
          title: group.key == null
              ? null
              : getWeaponGroupName(group.key!, languageCode),
          items: group.value,
        ),
    ];
  }

  String? _strengthWarning(AppLocalizations l10n, Weapon weapon) {
    return CharacterEquipmentService.hasStrengthRequirementWarning(
          weapon,
          strength,
        )
        ? l10n.notEnoughStrengthTooltip
        : null;
  }

  /// Picks an item of the catalog and confirms it. Calls [createCustom]
  /// when the player chose to create their own item instead. Returns the
  /// picked item and the player's choices, or null when cancelled.
  Future<(T, CatalogAddResult)?> _pickFromCatalog<T>(
    BuildContext context, {
    required String title,
    required List<CatalogGroup<T>> groups,
    required String Function(T item) nameOf,
    required String Function(T item) statsOf,
    String? Function(T item)? warningOf,
    int? quantityStep,
    required Future<void> Function() createCustom,
  }) async {
    final pick = await CatalogItemPicker.show<T>(
      context,
      title: title,
      groups: groups,
      nameOf: nameOf,
      statsOf: statsOf,
      warningOf: warningOf,
    );

    if (pick == null || !context.mounted) return null;

    if (pick.isCustom) {
      await createCustom();
      return null;
    }

    final item = pick.item as T;
    final result = await CatalogAddDialog.show(
      context,
      itemName: nameOf(item),
      money: money,
      quantityStep: quantityStep,
    );

    if (result == null || !context.mounted) return null;

    return (item, result);
  }

  /// Takes [paid] copper coins from the purse. Returns false when the
  /// purse no longer holds enough.
  bool _pay(int paid) {
    if (paid == 0) return true;

    final updated = InventoryCatalogService.pay(money, paid);
    if (updated == null) return false;

    onMoneyChanged(updated);
    return true;
  }

  Future<void> _addMeleeWeaponFromCatalog(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await _pickFromCatalog<MeleeWeapon>(
      context,
      title: l10n.meleeWeapon,
      groups: _groupWeapons(context, InventoryCatalogService.meleeWeapons),
      nameOf: (weapon) => _name(context, weapon.catalogId, weapon.name),
      statsOf: (weapon) =>
          formatDamage(weapon.damageDice, weapon.damageModifier),
      warningOf: (weapon) => _strengthWarning(l10n, weapon),
      createCustom: () => _addMeleeWeapon(context),
    );

    if (picked == null || !context.mounted) return;
    final (catalogWeapon, result) = picked;

    var weapon = InventoryCatalogService.createMeleeWeapon(
      catalogWeapon,
      result.paid,
    );

    if (result.editFirst) {
      final edited = await MeleeWeaponEditor.show(
        context,
        existingWeapon: weapon,
        showMageWeapon: showMageWeapon,
      );
      if (edited == null || !context.mounted) return;
      weapon = edited;
    }

    if (_pay(result.paid)) onAddMeleeWeapon(weapon);
  }

  Future<void> _addRangedWeaponFromCatalog(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await _pickFromCatalog<RangedWeapon>(
      context,
      title: l10n.rangedWeapon,
      groups: _groupWeapons(context, InventoryCatalogService.rangedWeapons),
      nameOf: (weapon) => _name(context, weapon.catalogId, weapon.name),
      statsOf: (weapon) =>
          '${formatDamage(weapon.damageDice, weapon.damageModifier)}'
          ' • ${l10n.rangeLabel} ${weapon.shortRange}/${weapon.longRange}',
      warningOf: (weapon) => _strengthWarning(l10n, weapon),
      createCustom: () => _addRangedWeapon(context),
    );

    if (picked == null || !context.mounted) return;
    final (catalogWeapon, result) = picked;

    var weapon = InventoryCatalogService.createRangedWeapon(
      catalogWeapon,
      result.paid,
    );

    if (result.editFirst) {
      final edited = await RangedWeaponEditor.show(
        context,
        existingWeapon: weapon,
      );
      if (edited == null || !context.mounted) return;
      weapon = edited;
    }

    if (_pay(result.paid)) onAddRangedWeapon(weapon);
  }

  Future<void> _addAmmunitionFromCatalog(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await _pickFromCatalog(
      context,
      title: l10n.ammunition,
      groups: [CatalogGroup(items: InventoryCatalogService.ammunition)],
      nameOf: (ammunition) =>
          _name(context, ammunition.catalogId, ammunition.name),
      statsOf: (ammunition) => ammunition.type == null
          ? ''
          : ammunitionTypeLabel(ammunition.type!, l10n),
      warningOf: (ammunition) =>
          inventory.rangedWeapons.any(
            (weapon) => weapon.ammunitionType == ammunition.type,
          )
          ? null
          : l10n.noFittingWeaponTooltip,
      quantityStep: CharacterEquipmentService.ammunitionPackSize,
      createCustom: () => _addAmmunition(context),
    );

    if (picked == null || !context.mounted) return;
    final (ammunition, result) = picked;

    var stack = AmmunitionStack(
      ammunition: ammunition,
      quantity: result.quantity,
    );

    if (result.editFirst) {
      final edited = await AmmunitionEditor.show(context, existingStack: stack);
      if (edited == null || !context.mounted) return;
      stack = edited;
    }

    if (!_pay(result.paid)) return;

    final now = _now(context);
    now.onAmmunitionStorageChanged(
      InventoryCatalogService.addAmmunition(
        now.inventory.ammunitionStorage,
        stack,
      ),
    );
  }

  Future<void> _addArmorFromCatalog(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await _pickFromCatalog<Armor>(
      context,
      title: l10n.armor,
      groups: [CatalogGroup(items: InventoryCatalogService.armors)],
      nameOf: (armor) => _name(context, armor.catalogId, armor.name),
      statsOf: (armor) {
        final stats =
            '${armorTypeName(l10n, armor.type)} • '
            '${l10n.armorStats(armor.armorRating, armor.armorPenalty)}';
        // Strain only costs Mages Mana, so others do not see it.
        return showArmorStrain
            ? '$stats • ${l10n.armorStrainStat(armor.strain)}'
            : stats;
      },
      createCustom: () => _addArmor(context),
    );

    if (picked == null || !context.mounted) return;
    final (catalogArmor, result) = picked;

    var armor = InventoryCatalogService.createArmor(catalogArmor, result.paid);

    if (result.editFirst) {
      final edited = await ArmorEditor.show(
        context,
        existingArmor: armor,
        showStrain: showArmorStrain,
      );
      if (edited == null || !context.mounted) return;
      armor = edited;
    }

    if (_pay(result.paid)) onAddArmor(armor);
  }

  Future<void> _addShieldFromCatalog(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await _pickFromCatalog<Shield>(
      context,
      title: l10n.shield,
      groups: [CatalogGroup(items: InventoryCatalogService.shields)],
      nameOf: (shield) => _name(context, shield.catalogId, shield.name),
      statsOf: (shield) => l10n.defenseBonus(shield.defenseBonus),
      createCustom: () => _addShield(context),
    );

    if (picked == null || !context.mounted) return;
    final (catalogShield, result) = picked;

    var shield = InventoryCatalogService.createShield(
      catalogShield,
      result.paid,
    );

    if (result.editFirst) {
      final edited = await ShieldEditor.show(context, existingShield: shield);
      if (edited == null || !context.mounted) return;
      shield = edited;
    }

    if (_pay(result.paid)) onAddShield(shield);
  }

  Future<void> _addMiscellaneousItemFromCatalog(BuildContext context) async {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final picked = await _pickFromCatalog<MiscellaneousItem>(
      context,
      title: l10n.miscellaneous,
      groups: [
        for (final category
            in InventoryCatalogService.miscellaneousItems.entries)
          CatalogGroup(
            title: getEquipmentCategoryName(category.key, languageCode),
            items: category.value,
          ),
      ],
      nameOf: (item) => _name(context, item.catalogId, item.name),
      statsOf: (item) => item.details,
      quantityStep: 1,
      createCustom: () => _addMiscellaneousItem(context),
    );

    if (picked == null || !context.mounted) return;
    final (catalogItem, result) = picked;

    var item = InventoryCatalogService.createMiscellaneousItem(
      catalogItem,
      quantity: result.quantity,
      paid: result.paid,
    );

    if (result.editFirst) {
      final edited = await MiscellaneousItemEditor.show(
        context,
        existingItem: item,
      );
      if (edited == null || !context.mounted) return;
      item = edited;
    }

    if (_pay(result.paid)) onAddMiscellaneousItem(item);
  }

  Future<void> _editMeleeWeapon(
    BuildContext context,
    MeleeWeapon weapon,
  ) async {
    final updatedWeapon = await MeleeWeaponEditor.show(
      context,
      existingWeapon: weapon,
      showMageWeapon: showMageWeapon,
    );

    if (updatedWeapon == null || !context.mounted) return;

    onUpdateMeleeWeapon(updatedWeapon);
  }

  Future<void> _editRangedWeapon(
    BuildContext context,
    RangedWeapon weapon,
  ) async {
    final updatedWeapon = await RangedWeaponEditor.show(
      context,
      existingWeapon: weapon,
    );

    if (updatedWeapon == null || !context.mounted) return;

    onUpdateRangedWeapon(updatedWeapon);
  }

  Future<void> _editAmmunition(
    BuildContext context,
    AmmunitionStack stack,
  ) async {
    final updatedStack = await AmmunitionEditor.show(
      context,
      existingStack: stack,
    );

    if (updatedStack == null || !context.mounted) return;

    final now = _now(context);
    final updatedStacks = now.inventory.ammunitionStorage.stacks.map((item) {
      return item.id == stack.id
          ? updatedStack.editedOn(item, before: stack)
          : item;
    }).toList();

    now.onAmmunitionStorageChanged(AmmunitionStorage(stacks: updatedStacks));
  }

  Future<void> _editMiscellaneousItem(
    BuildContext context,
    MiscellaneousItem item,
  ) async {
    final updatedItem = await MiscellaneousItemEditor.show(
      context,
      existingItem: item,
    );

    if (updatedItem == null || !context.mounted) return;

    onUpdateMiscellaneousItem(updatedItem);
  }

  Future<void> _editArmor(BuildContext context, Armor armor) async {
    final updatedArmor = await ArmorEditor.show(
      context,
      existingArmor: armor,
      showStrain: showArmorStrain,
    );

    if (updatedArmor == null || !context.mounted) return;

    onUpdateArmor(updatedArmor);
  }

  Future<void> _editShield(BuildContext context, Shield shield) async {
    final updatedShield = await ShieldEditor.show(
      context,
      existingShield: shield,
    );

    if (updatedShield == null || !context.mounted) return;

    onUpdateShield(updatedShield);
  }

  /// Opens the editor of an item that can be equipped. The hero next to the
  /// table uses it for the items in the slots.
  Future<void> editItem(BuildContext context, Object item) async {
    switch (item) {
      case MeleeWeapon():
        await _editMeleeWeapon(context, item);
      case RangedWeapon():
        await _editRangedWeapon(context, item);
      case AmmunitionStack():
        await _editAmmunition(context, item);
      case Armor():
        await _editArmor(context, item);
      case Shield():
        await _editShield(context, item);
    }
  }

  Future<void> _showAddItemDialog(BuildContext context) async {
    final l10n = context.l10n;
    final selectedType = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: Text(
          l10n.addItem,
          style: const TextStyle(color: AppColors.foreground, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildItemTypeOption(dialogContext, l10n.meleeWeapon, 'melee'),
            _buildItemTypeOption(dialogContext, l10n.rangedWeapon, 'ranged'),
            _buildItemTypeOption(dialogContext, l10n.ammunition, 'ammunition'),
            _buildItemTypeOption(dialogContext, l10n.armor, 'armor'),
            _buildItemTypeOption(dialogContext, l10n.shield, 'shield'),
            _buildItemTypeOption(
              dialogContext,
              l10n.miscellaneous,
              'miscellaneous',
            ),
          ],
        ),
      ),
    );

    if (selectedType == null || !context.mounted) return;

    switch (selectedType) {
      case 'melee':
        await _addMeleeWeaponFromCatalog(context);
      case 'ranged':
        await _addRangedWeaponFromCatalog(context);
      case 'ammunition':
        await _addAmmunitionFromCatalog(context);
      case 'armor':
        await _addArmorFromCatalog(context);
      case 'shield':
        await _addShieldFromCatalog(context);
      case 'miscellaneous':
        await _addMiscellaneousItemFromCatalog(context);
    }
  }

  Widget _buildItemTypeOption(
    BuildContext context,
    String title,
    String value,
  ) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: AppColors.foreground)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      contentPadding: EdgeInsets.zero,
      onTap: () => Navigator.pop(context, value),
    );
  }

  Widget _buildAddItemButton(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: TextButton.icon(
        onPressed: () => _showAddItemDialog(context),
        icon: const Icon(Icons.add, size: 18),
        label: Text(context.l10n.addItem),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.action,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCell(
    String text, {
    int flex = 1,
    int maxLines = 1,
    VoidCallback? onTap,
    String details = '',
  }) {
    final name = Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: onTap != null ? AppColors.action : AppColors.foreground,
        fontSize: 12,
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
    final content = details.isEmpty
        ? name
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              name,
              Text(
                details,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          );

    return Expanded(
      flex: flex,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              child: Center(child: content),
            ),
    );
  }

  Widget _buildCostCell(String cost) => _buildCell(cost, flex: 2, maxLines: 2);

  String _formatCost(AppLocalizations l10n, int? cost) =>
      cost == null ? '-' : formatCost(cost, l10n);

  Widget _buildEquipButton(
    AppLocalizations l10n, {
    required bool isEquipped,
    required VoidCallback onPressed,
    Widget? offHandButton,
  }) {
    final button = TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isEquipped ? AppColors.actionUndo : AppColors.action,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(0, 36),
      ),
      child: Text(
        isEquipped ? l10n.unequip : l10n.equip,
        maxLines: 1,
        style: const TextStyle(fontSize: 11),
      ),
    );

    return Expanded(
      flex: 2,
      child: offHandButton == null
          ? button
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(children: [button, offHandButton]),
            ),
    );
  }

  // Takes the weapon in the off hand. One that cannot go there tells why on a
  // tap.
  Widget? _buildOffHandButton(AppLocalizations l10n, MeleeWeapon weapon) {
    final offHandBlockOf = this.offHandBlockOf;
    final onEquipOffHandWeapon = this.onEquipOffHandWeapon;
    if (offHandBlockOf == null || onEquipOffHandWeapon == null) return null;

    final block = offHandBlockOf(weapon);
    final key = ValueKey('take-in-off-hand-${weapon.id}');
    final icon = Transform.flip(
      flipX: true,
      child: Icon(
        Icons.back_hand_outlined,
        size: 16,
        color: block == null ? AppColors.action : AppColors.disabled,
      ),
    );

    if (block != null) {
      return TapTooltip(
        key: key,
        message: offHandBlockText(l10n, block, weapon),
        child: SizedBox.square(dimension: 36, child: icon),
      );
    }

    return IconButton(
      key: key,
      tooltip: l10n.takeInOffHand,
      onPressed: () => onEquipOffHandWeapon(weapon.id),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      icon: icon,
    );
  }

  Widget _buildDeleteButton(AppLocalizations l10n, VoidCallback onPressed) {
    return Expanded(
      flex: 1,
      child: IconButton(
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        tooltip: l10n.deleteItem,
        onPressed: onPressed,
        icon: const Icon(
          Icons.delete_outline,
          color: AppColors.faint,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildRow(
    AppLocalizations l10n, {
    required Object item,
    required String name,
    required String type,
    required int quantity,
    required String cost,
    required bool isEquipped,
    required VoidCallback onEquip,
    required VoidCallback onDelete,
    VoidCallback? onNameTap,
    Widget? offHandButton,
  }) {
    final row = Container(
      // Higher when the system text is large, for the name and the numbers.
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          _buildEquipButton(
            l10n,
            isEquipped: isEquipped,
            onPressed: onEquip,
            offHandButton: offHandButton,
          ),
          _buildCell(
            name,
            flex: 3,
            onTap: onNameTap,
            details: statsOf?.call(item) ?? '',
          ),
          _buildCell(type, flex: 2),
          _buildCell(quantity.toString()),
          _buildCostCell(cost),
          _buildDeleteButton(l10n, onDelete),
        ],
      ),
    );

    return wrapRow?.call(item, row) ?? row;
  }

  Widget _buildMiscellaneousRow(BuildContext context, MiscellaneousItem item) {
    final l10n = context.l10n;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Expanded(flex: 2, child: SizedBox()),
          _buildCell(
            getEquipmentName(
              catalogId: item.catalogId,
              name: item.name,
              languageCode: Localizations.localeOf(context).languageCode,
            ),
            flex: 3,
            onTap: () => _editMiscellaneousItem(context, item),
          ),
          _buildCell(l10n.miscellaneous, flex: 2),
          _buildCell(item.quantity.toString()),
          _buildCostCell(_formatCost(l10n, item.cost)),
          _buildDeleteButton(l10n, () => onRemoveMiscellaneousItem(item.id)),
        ],
      ),
    );
  }

  Widget _buildMeleeWeaponRow(BuildContext context, MeleeWeapon weapon) {
    final l10n = context.l10n;
    final isInMainHand = weapon.id == equipment.equippedMeleeWeaponId;
    final isInOffHand = weapon.id == equipment.equippedOffHandWeaponId;
    final isEquipped = isInMainHand || isInOffHand;
    // With a weapon in each hand the rows tell which is which.
    final hand = equipment.equippedOffHandWeaponId == null || !isEquipped
        ? null
        : (isInMainHand ? l10n.mainHand : l10n.offHand);

    return _buildRow(
      l10n,
      item: weapon,
      name: getEquipmentName(
        catalogId: weapon.catalogId,
        name: weapon.name,
        languageCode: Localizations.localeOf(context).languageCode,
      ),
      type: hand == null
          ? l10n.meleeWeapon
          : '${l10n.meleeWeapon} (${hand.toLowerCase()})',
      quantity: 1,
      cost: _formatCost(l10n, weapon.cost),
      isEquipped: isEquipped,
      onEquip: () => isInOffHand
          ? onEquipOffHandWeapon?.call(null)
          : onEquipMeleeWeapon(isEquipped ? null : weapon.id),
      onDelete: () => onRemoveMeleeWeapon(weapon.id),
      onNameTap: () => _editMeleeWeapon(context, weapon),
      offHandButton: isEquipped ? null : _buildOffHandButton(l10n, weapon),
    );
  }

  bool _isRangedEquipped(RangedWeapon weapon) =>
      weapon.id == equipment.equippedRangedWeaponId ||
      weapon.id == equipment.equippedThrownWeaponId;

  Widget _buildRangedWeaponRow(BuildContext context, RangedWeapon weapon) {
    final l10n = context.l10n;
    final isEquipped = _isRangedEquipped(weapon);
    final onEquip = weapon.isThrown ? onEquipThrownWeapon : onEquipBow;

    return _buildRow(
      l10n,
      item: weapon,
      name: getEquipmentName(
        catalogId: weapon.catalogId,
        name: weapon.name,
        languageCode: Localizations.localeOf(context).languageCode,
      ),
      type: l10n.rangedWeapon,
      quantity: 1,
      cost: _formatCost(l10n, weapon.cost),
      isEquipped: isEquipped,
      onEquip: () => onEquip(isEquipped ? null : weapon.id),
      onDelete: () => onRemoveRangedWeapon(weapon.id),
      onNameTap: () => _editRangedWeapon(context, weapon),
    );
  }

  Widget _buildAmmunitionRow(BuildContext context, AmmunitionStack stack) {
    final l10n = context.l10n;
    final isEquipped = stack.id == equipment.equippedAmmunitionId;

    return _buildRow(
      l10n,
      item: stack,
      name: getEquipmentName(
        catalogId: stack.ammunition.catalogId,
        name: stack.ammunition.name,
        languageCode: Localizations.localeOf(context).languageCode,
      ),
      type: l10n.ammunition,
      quantity: stack.quantity,
      cost: '-',
      isEquipped: isEquipped,
      onEquip: () => onEquipAmmunition(isEquipped ? null : stack.id),
      onDelete: () => _deleteAmmunitionStack(stack),
      onNameTap: () => _editAmmunition(context, stack),
    );
  }

  Widget _buildArmorRow(BuildContext context, Armor armor) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isEquipped = armor.id == equipment.equippedArmorId;

    return _buildRow(
      l10n,
      item: armor,
      name: getEquipmentName(
        catalogId: armor.catalogId,
        name: armor.name,
        languageCode: languageCode,
      ),
      type: l10n.armorOfType(armorTypeName(l10n, armor.type)),
      quantity: 1,
      cost: _formatCost(l10n, armor.cost),
      isEquipped: isEquipped,
      onEquip: () => onEquipArmor(isEquipped ? null : armor.id),
      onDelete: () => onRemoveArmor(armor.id),
      onNameTap: () => _editArmor(context, armor),
    );
  }

  Widget _buildShieldRow(BuildContext context, Shield shield) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isEquipped = shield.id == equipment.equippedShieldId;

    return _buildRow(
      l10n,
      item: shield,
      name: getEquipmentName(
        catalogId: shield.catalogId,
        name: shield.name,
        languageCode: languageCode,
      ),
      type: l10n.shield,
      quantity: 1,
      cost: _formatCost(l10n, shield.cost),
      isEquipped: isEquipped,
      onEquip: () => onEquipShield(isEquipped ? null : shield.id),
      onDelete: () => onRemoveShield(shield.id),
      onNameTap: () => _editShield(context, shield),
    );
  }

  Widget _buildTableHeader(AppLocalizations l10n, Widget typeHeaderCell) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          _buildHeaderCell(hidesEquipped ? '' : l10n.equipped, flex: 2),
          _buildHeaderCell(l10n.itemName, flex: 3),
          Expanded(flex: 2, child: typeHeaderCell),
          _buildHeaderCell(l10n.quantityShort),
          _buildHeaderCell(l10n.cost, flex: 2),
          _buildHeaderCell(l10n.actions),
        ],
      ),
    );
  }

  void _deleteAmmunitionStack(AmmunitionStack stack) {
    final updatedStacks = inventory.ammunitionStorage.stacks
        .where((item) => item.id != stack.id)
        .toList();

    onAmmunitionStorageChanged(AmmunitionStorage(stacks: updatedStacks));
  }

  // Without the equipped items when the table leaves them out.
  CharacterInventory get _shownInventory {
    if (!hidesEquipped) return inventory;

    return inventory.copyWith(
      meleeWeapons: inventory.meleeWeapons.whereNot(_isMeleeEquipped).toList(),
      rangedWeapons: inventory.rangedWeapons
          .whereNot(_isRangedEquipped)
          .toList(),
      ammunitionStorage: AmmunitionStorage(
        stacks: inventory.ammunitionStorage.stacks
            .whereNot(_isAmmunitionEquipped)
            .toList(),
      ),
      armors: inventory.armors.whereNot(_isArmorEquipped).toList(),
      shields: inventory.shields.whereNot(_isShieldEquipped).toList(),
    );
  }

  bool _isMeleeEquipped(MeleeWeapon weapon) =>
      weapon.id == equipment.equippedMeleeWeaponId ||
      weapon.id == equipment.equippedOffHandWeaponId;

  bool _isAmmunitionEquipped(AmmunitionStack stack) =>
      stack.id == equipment.equippedAmmunitionId;

  bool _isArmorEquipped(Armor armor) => armor.id == equipment.equippedArmorId;

  bool _isShieldEquipped(Shield shield) =>
      shield.id == equipment.equippedShieldId;

  @override
  Widget build(BuildContext context) {
    final shown = _shownInventory;
    final presentTypes = {
      if (shown.meleeWeapons.isNotEmpty) InventoryItemType.meleeWeapon,
      if (shown.rangedWeapons.isNotEmpty) InventoryItemType.rangedWeapon,
      if (shown.ammunitionStorage.stacks.isNotEmpty)
        InventoryItemType.ammunition,
      if (shown.armors.isNotEmpty) InventoryItemType.armor,
      if (shown.shields.isNotEmpty) InventoryItemType.shield,
      if (shown.miscellaneousItems.isNotEmpty) InventoryItemType.miscellaneous,
    };

    return _InventoryTypeFilter(
      presentTypes: presentTypes,
      builder: (context, typeHeaderCell, selectedType) =>
          _buildTable(context, typeHeaderCell, selectedType),
    );
  }

  Widget _buildTable(
    BuildContext context,
    Widget typeHeaderCell,
    InventoryItemType? selectedType,
  ) {
    final shown = _shownInventory;
    bool shows(InventoryItemType type) =>
        selectedType == null || selectedType == type;

    final meleeWeapons = shows(InventoryItemType.meleeWeapon)
        ? shown.meleeWeapons
        : const <MeleeWeapon>[];
    final rangedWeapons = shows(InventoryItemType.rangedWeapon)
        ? shown.rangedWeapons
        : const <RangedWeapon>[];
    final ammunitionStacks = shows(InventoryItemType.ammunition)
        ? shown.ammunitionStorage.stacks
        : const <AmmunitionStack>[];
    final armors = shows(InventoryItemType.armor)
        ? shown.armors
        : const <Armor>[];
    final shields = shows(InventoryItemType.shield)
        ? shown.shields
        : const <Shield>[];
    final miscellaneousItems = shows(InventoryItemType.miscellaneous)
        ? shown.miscellaneousItems
        : const <MiscellaneousItem>[];
    final l10n = context.l10n;
    List<Widget> weaponRows({required bool equipped}) => [
      ...meleeWeapons
          .where((weapon) => _isMeleeEquipped(weapon) == equipped)
          .map((weapon) => _buildMeleeWeaponRow(context, weapon)),
      ...rangedWeapons
          .where((weapon) => _isRangedEquipped(weapon) == equipped)
          .map((weapon) => _buildRangedWeaponRow(context, weapon)),
      ...ammunitionStacks
          .where((stack) => _isAmmunitionEquipped(stack) == equipped)
          .map((stack) => _buildAmmunitionRow(context, stack)),
    ];

    List<Widget> armorRows({required bool equipped}) => armors
        .where((armor) => _isArmorEquipped(armor) == equipped)
        .map((armor) => _buildArmorRow(context, armor))
        .toList();

    List<Widget> shieldRows({required bool equipped}) => shields
        .where((shield) => _isShieldEquipped(shield) == equipped)
        .map((shield) => _buildShieldRow(context, shield))
        .toList();

    final totalItems =
        meleeWeapons.length +
        rangedWeapons.length +
        ammunitionStacks.length +
        armors.length +
        shields.length +
        miscellaneousItems.length;

    final rows = [
      if (totalItems == 0)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
            l10n.noItemsInInventory,
            style: const TextStyle(color: AppColors.faint, fontSize: 12),
          ),
        )
      else ...[
        ...weaponRows(equipped: true),
        ...armorRows(equipped: true),
        ...shieldRows(equipped: true),
        ...weaponRows(equipped: false),
        ...armorRows(equipped: false),
        ...shieldRows(equipped: false),
        ...miscellaneousItems.map(
          (item) => _buildMiscellaneousRow(context, item),
        ),
      ],
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTableHeader(l10n, typeHeaderCell),
          if (fillsHeight)
            Expanded(
              child: ContainedScroll(child: ListView(children: rows)),
            )
          else
            ...rows,
          _buildAddItemButton(context),
        ],
      ),
    );
  }
}

/// Keeps the selected item type and builds the "Type" header cell, which
/// opens a dropdown for filtering the inventory by item type.
class _InventoryTypeFilter extends StatefulWidget {
  final Set<InventoryItemType> presentTypes;
  final Widget Function(
    BuildContext context,
    Widget typeHeaderCell,
    InventoryItemType? selectedType,
  )
  builder;

  const _InventoryTypeFilter({
    required this.presentTypes,
    required this.builder,
  });

  @override
  State<_InventoryTypeFilter> createState() => _InventoryTypeFilterState();
}

class _InventoryTypeFilterState extends State<_InventoryTypeFilter> {
  InventoryItemType? _selectedType;

  static const _headerStyle = TextStyle(
    color: AppColors.muted,
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  Widget _buildMenuItem({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return MenuItemButton(
      key: key,
      onPressed: onPressed,
      trailingIcon: selected
          ? const Icon(Icons.check, size: 16, color: AppColors.selected)
          : null,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: selected ? AppColors.selected : AppColors.foreground,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final presentTypes = widget.presentTypes;

    // Fall back to all items once the selected type is gone from the
    // inventory, so the list never ends up empty behind a hidden option.
    final selectedType = presentTypes.contains(_selectedType)
        ? _selectedType
        : null;

    final typeHeaderCell = MenuAnchor(
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surfaceRaised),
      ),
      menuChildren: [
        _buildMenuItem(
          key: const ValueKey('inventory-filter-all'),
          label: l10n.allItemTypes,
          selected: selectedType == null,
          onPressed: () => setState(() => _selectedType = null),
        ),
        for (final type in InventoryItemType.values)
          if (presentTypes.contains(type))
            _buildMenuItem(
              key: ValueKey('inventory-filter-${type.name}'),
              label: type.label(l10n),
              selected: selectedType == type,
              onPressed: () => setState(() => _selectedType = type),
            ),
      ],
      builder: (context, controller, _) {
        return InkWell(
          key: const ValueKey('inventory-type-filter'),
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  l10n.typeFilter(
                    selectedType?.label(l10n) ?? l10n.allItemTypes,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _headerStyle.copyWith(
                    color: selectedType == null
                        ? AppColors.muted
                        : AppColors.selected,
                  ),
                ),
              ),
              Icon(
                controller.isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                size: 18,
                color: AppColors.muted,
              ),
            ],
          ),
        );
      },
    );

    return widget.builder(context, typeHeaderCell, selectedType);
  }
}
