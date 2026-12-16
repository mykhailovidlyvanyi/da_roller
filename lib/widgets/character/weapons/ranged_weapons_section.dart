//lib/widgets/character/weapons/ranged_weapons_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/damage_roll_service.dart';
import 'package:da_roller/services/reload_cost_service.dart';

import 'package:da_roller/widgets/character/common/range_weapon_editor.dart';
import 'package:da_roller/widgets/character/common/editable_value_cell.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/common/header_cell.dart';
import 'package:da_roller/widgets/character/common/editable_item_row.dart';
import 'package:da_roller/widgets/character/weapons/reload_cost_cell.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';

/// Ranged weapons from the inventory, and the Arcane Lance when
/// [hasArcaneLance] is true. The Arcane Lance is equipped when no other
/// weapon is: [equippedWeaponId] is then null. The equipped weapon comes
/// first, and the Arcane Lance comes last unless it is equipped.
///
/// Weapons that cannot be used while [isMounted] is as it is (the longbow
/// while mounted) are hidden: they count as an improvised weapon, which the
/// melee weapons section shows.
class RangedWeaponsSection extends StatelessWidget {
  final List<RangedWeapon> weapons;
  final ValueChanged<RangedWeapon> onAddWeapon;
  final ValueChanged<RangedWeapon> onUpdateWeapon;
  final ValueChanged<String> onRemoveWeapon;
  final ValueChanged<DiceRoll> onRoll;
  final String? equippedWeaponId;
  final ValueChanged<String?> onEquipWeapon;
  final ValueChanged<DiceRoll> onRangedAttack;

  /// The equipped ammunition stack. A weapon that shoots ammunition can
  /// attack only while it holds units of its type (see
  /// [RangedWeapon.canShoot]).
  final AmmunitionStack? equippedAmmunition;

  // Whether the character can attack with the Arcane Lance: a Mage holding
  // a Staff.
  final bool hasArcaneLance;

  /// Whether the character is mounted.
  final bool isMounted;

  /// Whether the character can act: a dying character cannot roll attacks
  /// or damage.
  final bool canAct;

  /// Damage talents add to every attack (see
  /// MountedCombatService.damageBonus).
  final int talentDamageBonus;

  /// Talents of the character, for the cost of reloading.
  final List<CharacterTalent> talents;

  /// Ids of the weapons that cannot attack until they are reloaded.
  final Set<String> unloadedWeaponIds;

  // Character attributes, for the attribute and focus of attack rolls
  // and the attribute of damage rolls.
  final List<CharacterAttribute> attributes;

  // Whether the rows are shown. Only used with onToggleExpanded.
  final bool expanded;

  // Folds or unfolds the rows. Null hides the arrow in the header.
  final VoidCallback? onToggleExpanded;

  const RangedWeaponsSection({
    super.key,
    required this.attributes,
    this.expanded = true,
    this.onToggleExpanded,
    required this.weapons,
    required this.onAddWeapon,
    required this.onUpdateWeapon,
    required this.onRemoveWeapon,
    required this.onRoll,
    required this.equippedWeaponId,
    required this.onEquipWeapon,
    required this.onRangedAttack,
    required this.equippedAmmunition,
    this.hasArcaneLance = false,
    this.isMounted = false,
    this.canAct = true,
    this.talentDamageBonus = 0,
    this.talents = const [],
    this.unloadedWeaponIds = const {},
  });

  static const double _weaponRowHeight = 80;

  Future<void> _editWeapon(
    BuildContext context, {
    RangedWeapon? existingWeapon,
  }) async {
    final weapon = await RangedWeaponEditor.show(
      context,
      existingWeapon: existingWeapon,
    );

    if (weapon == null) return;

    if (existingWeapon == null) {
      onAddWeapon(weapon);
    } else {
      onUpdateWeapon(weapon);
    }
  }

  // Id of the weapon the radio buttons show as equipped.
  String? get _equippedId =>
      equippedWeaponId ??
      (hasArcaneLance ? EquipmentCatalog.arcaneLanceId : null);

  Widget _weaponRow(BuildContext context, RangedWeapon weapon) {
    final canRoll =
        canAct &&
        weapon.id == _equippedId &&
        weapon.canShoot(equippedAmmunition);
    // Damage is rolled after the shot, so it does not need a loaded weapon.
    final isLoaded = weapon.isLoaded(unloadedWeaponIds);
    final canAttack = canRoll && isLoaded;
    final isArcaneLance = weapon.id == EquipmentCatalog.arcaneLanceId;
    final l10n = context.l10n;
    final VoidCallback? edit = isArcaneLance
        ? null
        : () => _editWeapon(context, existingWeapon: weapon);
    final modifiers = WeaponModifiers(
      weapon: weapon,
      attributes: attributes,
      talentDamageBonus: talentDamageBonus,
    );

    return EditableItemRow(
      cells: [
        Expanded(
          flex: 2,
          child: Center(child: Radio<String>(value: weapon.id)),
        ),
        EditableValueCell(
          value: getEquipmentName(
            catalogId: weapon.catalogId,
            name: weapon.name,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
          flex: 3,
          onTap: edit,
        ),
        AttackModifiersCell(modifiers: modifiers, flex: 2, onTap: edit),
        DamageModifiersCell(modifiers: modifiers, flex: 2, onTap: edit),
        EditableValueCell(
          value: '${weapon.shortRange}/${weapon.longRange}',
          flex: 2,
          onTap: edit,
        ),
        ReloadCostCell(
          reloadCost: ReloadCostService.of(weapon, talents),
          flex: 2,
          onTap: edit,
        ),
        SizedBox(
          width: 88,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 36,
                  height: 36,
                ),
                tooltip: isLoaded ? l10n.rollAttack : l10n.actionBlockNotLoaded,
                onPressed: canAttack
                    ? () {
                        onRangedAttack(
                          AttackRollService.createAttackRoll(
                            weapon: weapon,
                            attributes: attributes,
                            attributeLabel: l10n.attribute,
                            focusLabel: l10n.focus,
                            weaponBonusLabel: l10n.attackBonus,
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.sports_martial_arts,
                  color: canAttack ? AppColors.attackRoll : AppColors.disabled,
                  size: 19,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 36,
                  height: 36,
                ),
                tooltip: l10n.rollDamage,
                onPressed: canRoll
                    ? () {
                        onRoll(
                          DamageRollService.createDamageRoll(
                            weapon: weapon,
                            attributes: attributes,
                            attributeLabel: l10n.attribute,
                            weaponBonusLabel: l10n.damageModifier,
                            talentBonus: talentDamageBonus,
                            talentBonusLabel: l10n.talent,
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.heart_broken,
                  color: canRoll ? AppColors.damageRoll : AppColors.disabled,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
        if (isArcaneLance)
          const SizedBox(width: 28, height: 36)
        else
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 28, height: 36),
            tooltip: l10n.removeWeapon,
            onPressed: () => onRemoveWeapon(weapon.id),
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.faint,
              size: 17,
            ),
          ),
      ],
      details: getWeaponDetails(
        catalogId: weapon.catalogId,
        details: weapon.details,
        languageCode: Localizations.localeOf(context).languageCode,
      ),
      emptyDetailsText: l10n.addWeaponDetails,
      onDetailsTap: edit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lanceEquipped = hasArcaneLance && equippedWeaponId == null;
    final usable = weapons.where(
      (weapon) => weapon.isUsable(isMounted: isMounted),
    );
    final displayedWeapons = [
      if (lanceEquipped) EquipmentCatalog.arcaneLance,
      ...usable.where((weapon) => weapon.id == equippedWeaponId),
      ...usable.where((weapon) => weapon.id != equippedWeaponId),
      if (hasArcaneLance && !lanceEquipped) EquipmentCatalog.arcaneLance,
    ];
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!expanded)
            FoldedTableHeader(
              title: l10n.rangedWeapons.toUpperCase(),
              onUnfold: onToggleExpanded ?? () {},
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: equippedWeaponId != null
                          ? TextButton(
                              onPressed: () => onEquipWeapon(null),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                foregroundColor: AppColors.muted,
                                textStyle: const TextStyle(fontSize: 12),
                              ),
                              child: Text(l10n.unequip),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  HeaderCell(text: l10n.rangedWeapons.toUpperCase(), flex: 3),
                  for (final label in [
                    l10n.attack,
                    l10n.damage,
                    l10n.rangeLabel,
                    l10n.reload,
                  ])
                    HeaderCell(text: label.toUpperCase(), flex: 2),
                  SizedBox(
                    width: 116,
                    child: onToggleExpanded == null
                        ? null
                        : Align(
                            alignment: Alignment.centerRight,
                            child: FoldToggle(
                              expanded: expanded,
                              onPressed: onToggleExpanded!,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          if (!expanded)
            const SizedBox.shrink()
          else if (displayedWeapons.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  l10n.noRangedWeapons,
                  style: const TextStyle(color: AppColors.faint, fontSize: 12),
                ),
              ),
            )
          else
            RadioGroup<String>(
              groupValue: _equippedId,
              onChanged: (value) {
                onEquipWeapon(
                  value == EquipmentCatalog.arcaneLanceId ? null : value,
                );
              },
              child: SizedBox(
                height:
                    _weaponRowHeight *
                    (displayedWeapons.length > 3 ? 3 : displayedWeapons.length),
                child: ContainedScroll(
                  child: ListView.builder(
                    itemCount: displayedWeapons.length,
                    itemExtent: _weaponRowHeight,
                    itemBuilder: (context, index) =>
                        _weaponRow(context, displayedWeapons[index]),
                  ),
                ),
              ),
            ),
          if (expanded)
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: TextButton.icon(
                onPressed: () => _editWeapon(context),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.addWeapon),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.action,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
