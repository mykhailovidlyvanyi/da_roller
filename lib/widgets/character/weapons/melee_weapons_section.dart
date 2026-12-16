//lib/widgets/character/weapons/melee_weapons_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/damage_roll_service.dart';
import 'package:da_roller/services/dual_weapon_service.dart';
import 'package:da_roller/services/expert_strike_service.dart';

import 'package:da_roller/widgets/character/common/melee_weapon_editor.dart';
import 'package:da_roller/widgets/character/common/editable_value_cell.dart';
import 'package:da_roller/widgets/character/common/editable_item_row.dart';
import 'package:da_roller/widgets/character/weapons/expert_strike_picker.dart';
import 'package:da_roller/widgets/character/weapons/weapon_hand_picker.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/common/table_header.dart';
import 'package:da_roller/widgets/common/contained_scroll.dart';

/// Melee weapons from the inventory, the [unarmedWeapon] (the Fist, or the
/// Gauntlet while plate armour is worn) and the Improvised Weapon.
///
/// The unarmed weapon is equipped when no other weapon is: [equippedWeaponId]
/// is then null. The Improvised Weapon is always at hand, so it can be
/// rolled whatever is equipped and has no equip radio.
///
/// With [offHandBlockOf] a second weapon can be held in the off hand: every
/// row then has a [WeaponHandPicker] instead of the equip radio. An attack
/// with the off-hand weapon is never the first one of the turn, so it gives no
/// stunt points.
///
/// The equipped weapon comes first, followed by the off-hand one, then the
/// Improvised Weapon, then the
/// other inventory weapons, and the unarmed weapon last unless it is
/// equipped.
///
/// Weapons that cannot be used while [isMounted] is as it is (see
/// [Weapon.isUsable]) are hidden: they count as an improvised weapon. When
/// the equipped melee weapon is hidden, or the character holds a ranged weapon
/// ([rangedWeaponInHands]), the Improvised Weapon comes first and shows that
/// weapon's name in parentheses. With a ranged weapon in the hands nothing else
/// can be rolled.
class MeleeWeaponsSection extends StatelessWidget {
  final List<MeleeWeapon> weapons;
  final ValueChanged<MeleeWeapon> onAddWeapon;
  final ValueChanged<MeleeWeapon> onUpdateWeapon;
  final ValueChanged<String> onRemoveWeapon;
  final ValueChanged<DiceRoll> onRoll;
  final String? equippedWeaponId;
  final ValueChanged<String?> onEquipWeapon;
  final MeleeWeapon unarmedWeapon;

  /// The weapon in the off hand, or null without one.
  final String? offHandWeaponId;
  final ValueChanged<String?>? onEquipOffHandWeapon;

  /// Why a weapon cannot go in the off hand. Null when the character cannot
  /// fight with a second weapon.
  final OffHandBlock? Function(MeleeWeapon weapon)? offHandBlockOf;

  /// Whether the weapon editor shows the Mage Weapon toggle: only for Mages.
  final bool showMageWeapon;

  /// Whether the character is mounted.
  final bool isMounted;

  /// Whether the character can act: a dying character cannot roll attacks
  /// or damage.
  final bool canAct;

  /// Damage talents add to every attack (see
  /// MountedCombatService.damageBonus).
  final int talentDamageBonus;

  /// The trade of Expert Strike (see ExpertStrikeService). Null without the
  /// power, when there is nothing to choose.
  final int? expertStrike;
  final ValueChanged<int>? onExpertStrikeChanged;

  /// The drawn bow or the thrown weapon of the main hand, which is an
  /// improvised weapon in melee. Null when the character holds neither.
  final RangedWeapon? rangedWeaponInHands;

  /// Whether the main hand has a thrown weapon, so it is not free for the
  /// unarmed one.
  final bool hasThrownWeapon;

  // Character attributes, for the attribute and focus of attack rolls
  // and the attribute of damage rolls.
  final List<CharacterAttribute> attributes;

  // Whether the rows are shown. Only used with onToggleExpanded.
  final bool expanded;

  // Folds or unfolds the rows. Null hides the arrow in the header.
  final VoidCallback? onToggleExpanded;

  const MeleeWeaponsSection({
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
    required this.unarmedWeapon,
    this.offHandWeaponId,
    this.onEquipOffHandWeapon,
    this.offHandBlockOf,
    this.showMageWeapon = false,
    this.isMounted = false,
    this.canAct = true,
    this.talentDamageBonus = 0,
    this.expertStrike,
    this.onExpertStrikeChanged,
    this.rangedWeaponInHands,
    this.hasThrownWeapon = false,
  });

  static const double _weaponRowHeight = 76;

  Future<void> _editWeapon(
    BuildContext context, {
    MeleeWeapon? existingWeapon,
  }) async {
    final weapon = await MeleeWeaponEditor.show(
      context,
      existingWeapon: existingWeapon,
      showMageWeapon: showMageWeapon,
    );

    if (weapon == null) return;

    if (existingWeapon == null) {
      onAddWeapon(weapon);
    } else {
      onUpdateWeapon(weapon);
    }
  }

  // Null while the main hand has a thrown weapon.
  String? get _equippedId =>
      equippedWeaponId ?? (hasThrownWeapon ? null : unarmedWeapon.id);

  void _equip(String weaponId) =>
      onEquipWeapon(weaponId == unarmedWeapon.id ? null : weaponId);

  Widget _equipControl(MeleeWeapon weapon) {
    final offHandBlockOf = this.offHandBlockOf;

    if (offHandBlockOf == null) return Radio<String>(value: weapon.id);

    final isUnarmed = weapon.id == unarmedWeapon.id;
    final isInOffHand = weapon.id == offHandWeaponId;

    return WeaponHandPicker(
      weapon: weapon,
      isInMainHand: weapon.id == _equippedId,
      isInOffHand: isInOffHand,
      onTakeInMainHand: () => _equip(weapon.id),
      onToggleOffHand: isUnarmed
          ? null
          : () => onEquipOffHandWeapon?.call(isInOffHand ? null : weapon.id),
      offHandBlock: isUnarmed ? null : offHandBlockOf(weapon),
    );
  }

  bool _isHidden(Weapon? weapon) =>
      weapon != null && !weapon.isUsable(isMounted: isMounted);

  String _name(BuildContext context, Weapon weapon) => getEquipmentName(
    catalogId: weapon.catalogId,
    name: weapon.name,
    languageCode: Localizations.localeOf(context).languageCode,
  );

  Widget _weaponRow(
    BuildContext context,
    MeleeWeapon weapon, {
    Weapon? improvisedFrom,
  }) {
    final isImprovised = weapon.id == EquipmentCatalog.improvisedWeaponId;
    final isInOffHand = weapon.id == offHandWeaponId;
    final canRoll =
        canAct &&
        (isImprovised ||
            rangedWeaponInHands == null &&
                (isInOffHand || weapon.id == _equippedId));
    final isBuiltIn = isImprovised || weapon.id == unarmedWeapon.id;
    final l10n = context.l10n;
    final VoidCallback? edit = isBuiltIn
        ? null
        : () => _editWeapon(context, existingWeapon: weapon);
    final modifiers = WeaponModifiers(
      weapon: weapon,
      attributes: attributes,
      talentDamageBonus: talentDamageBonus,
      expertStrike: expertStrike ?? 0,
    );
    final expertStrikeName = getClassPowerName(
      ExpertStrikeService.powerId,
      Localizations.localeOf(context).languageCode,
    );

    return EditableItemRow(
      cells: [
        Expanded(
          flex: 2,
          child: isImprovised
              ? const SizedBox.shrink()
              : Center(child: _equipControl(weapon)),
        ),
        EditableValueCell(
          value: improvisedFrom == null
              ? _name(context, weapon)
              : '${_name(context, weapon)} (${_name(context, improvisedFrom)})',
          flex: 3,
          onTap: edit,
        ),
        AttackModifiersCell(modifiers: modifiers, flex: 2, onTap: edit),
        DamageModifiersCell(modifiers: modifiers, flex: 2, onTap: edit),
        Expanded(
          flex: 3,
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
                tooltip: l10n.rollAttack,
                onPressed: canRoll
                    ? () {
                        onRoll(
                          ExpertStrikeService.attackRoll(
                            AttackRollService.createAttackRoll(
                              weapon: weapon,
                              attributes: attributes,
                              attributeLabel: l10n.attribute,
                              focusLabel: l10n.focus,
                              weaponBonusLabel: l10n.attackBonus,
                              givesStuntPoints: !isInOffHand,
                            ),
                            expertStrike ?? 0,
                            expertStrikeName,
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.sports_martial_arts,
                  color: canRoll ? AppColors.attackRoll : AppColors.disabled,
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
                          ExpertStrikeService.damageRoll(
                            DamageRollService.createDamageRoll(
                              weapon: weapon,
                              attributes: attributes,
                              attributeLabel: l10n.attribute,
                              weaponBonusLabel: l10n.damageModifier,
                              talentBonus: talentDamageBonus,
                              talentBonusLabel: l10n.talent,
                            ),
                            expertStrike ?? 0,
                            expertStrikeName,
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
              if (isBuiltIn)
                const SizedBox(width: 28, height: 36)
              else
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 36,
                  ),
                  tooltip: l10n.removeWeapon,
                  onPressed: () => onRemoveWeapon(weapon.id),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.faint,
                    size: 17,
                  ),
                ),
            ],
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
    final unarmedEquipped = _equippedId == unarmedWeapon.id;
    final equippedMelee = weapons
        .where((weapon) => weapon.id == equippedWeaponId)
        .firstOrNull;
    final meleeHidden = _isHidden(equippedMelee);
    final Weapon? improvisedFrom =
        rangedWeaponInHands ?? (meleeHidden ? equippedMelee : null);
    final improvisedFirst = improvisedFrom != null;
    final usable = weapons.where(
      (weapon) => weapon.isUsable(isMounted: isMounted),
    );
    final equippedRows = [
      if (unarmedEquipped) unarmedWeapon,
      ...usable.where((weapon) => weapon.id == _equippedId),
      ...usable.where((weapon) => weapon.id == offHandWeaponId),
    ];
    final displayedWeapons = [
      if (improvisedFirst) EquipmentCatalog.improvisedWeapon,
      ...equippedRows,
      if (!improvisedFirst) EquipmentCatalog.improvisedWeapon,
      ...usable.where(
        (weapon) => weapon.id != _equippedId && weapon.id != offHandWeaponId,
      ),
      if (!unarmedEquipped) unarmedWeapon,
    ];
    final visibleRows = displayedWeapons.length > 3
        ? 3
        : displayedWeapons.length;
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
              title: l10n.meleeWeapons.toUpperCase(),
              onUnfold: onToggleExpanded ?? () {},
            )
          else
            TableHeader(
              title: l10n.meleeWeapons.toUpperCase(),
              showUnequip: equippedWeaponId != null,
              onUnequip: () => onEquipWeapon(null),
              trailing: onToggleExpanded == null
                  ? null
                  : FoldToggle(
                      expanded: expanded,
                      onPressed: onToggleExpanded!,
                    ),
            ),
          if (expanded) ...[
            if (expertStrike case final value?)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: ExpertStrikePicker(
                  value: value,
                  onChanged: onExpertStrikeChanged ?? (_) {},
                ),
              ),
            SizedBox(
              height: _weaponRowHeight * visibleRows,
              child: RadioGroup<String>(
                groupValue: _equippedId,
                onChanged: (value) {
                  if (value != null) _equip(value);
                },
                child: ContainedScroll(
                  child: ListView.builder(
                    itemCount: displayedWeapons.length,
                    itemExtent: _weaponRowHeight,
                    itemBuilder: (context, index) {
                      final weapon = displayedWeapons[index];

                      return _weaponRow(
                        context,
                        weapon,
                        improvisedFrom:
                            weapon.id == EquipmentCatalog.improvisedWeaponId
                            ? improvisedFrom
                            : null,
                      );
                    },
                  ),
                ),
              ),
            ),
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
        ],
      ),
    );
  }
}
