//lib/widgets/character/weapons/melee_weapons_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/damage_roll_service.dart';

import 'package:da_roller/widgets/character/common/melee_weapon_editor.dart';
import 'package:da_roller/widgets/character/common/editable_value_cell.dart';
import 'package:da_roller/widgets/character/common/editable_item_row.dart';
import 'package:da_roller/widgets/character/common/table_header.dart';

/// Melee weapons from the inventory and the Fist. The Fist is equipped
/// when no other weapon is: [equippedWeaponId] is then null. The equipped
/// weapon comes first, and the Fist comes last unless it is equipped.
class MeleeWeaponsSection extends StatelessWidget {
  final List<MeleeWeapon> weapons;
  final ValueChanged<MeleeWeapon> onAddWeapon;
  final ValueChanged<MeleeWeapon> onUpdateWeapon;
  final ValueChanged<String> onRemoveWeapon;
  final ValueChanged<DiceRoll> onRoll;
  final String? equippedWeaponId;
  final ValueChanged<String?> onEquipWeapon;

  // Character attributes, for the attribute and focus of attack rolls
  // and the attribute of damage rolls.
  final List<CharacterAttribute> attributes;

  const MeleeWeaponsSection({
    super.key,
    required this.attributes,
    required this.weapons,
    required this.onAddWeapon,
    required this.onUpdateWeapon,
    required this.onRemoveWeapon,
    required this.onRoll,
    required this.equippedWeaponId,
    required this.onEquipWeapon,
  });

  static const double _weaponRowHeight = 76;

  Future<void> _editWeapon(
    BuildContext context, {
    MeleeWeapon? existingWeapon,
  }) async {
    final weapon = await MeleeWeaponEditor.show(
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

  String get _equippedId => equippedWeaponId ?? EquipmentCatalog.fistId;

  Widget _weaponRow(BuildContext context, MeleeWeapon weapon) {
    final canRoll = weapon.id == _equippedId;
    final isFist = weapon.id == EquipmentCatalog.fistId;
    final l10n = context.l10n;
    final VoidCallback? edit = isFist
        ? null
        : () => _editWeapon(context, existingWeapon: weapon);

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
        EditableValueCell(
          value: weapon.attackBonus >= 0
              ? '+${weapon.attackBonus}'
              : weapon.attackBonus.toString(),
          flex: 1,
          onTap: edit,
        ),
        EditableValueCell(
          value:
              '${weapon.damageDice}d6'
              '${weapon.damageModifier == 0
                  ? ''
                  : weapon.damageModifier > 0
                  ? ' + ${weapon.damageModifier}'
                  : ' - ${weapon.damageModifier.abs()}'}',
          flex: 2,
          onTap: edit,
        ),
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
                  color: canRoll ? Colors.orangeAccent : Colors.white24,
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
                          ),
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.heart_broken,
                  color: canRoll ? Colors.redAccent : Colors.white24,
                  size: 18,
                ),
              ),
              if (isFist)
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
                    color: Colors.white38,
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
    final fistEquipped = equippedWeaponId == null;
    final displayedWeapons = [
      if (fistEquipped) EquipmentCatalog.fist,
      ...weapons.where((weapon) => weapon.id == _equippedId),
      ...weapons.where((weapon) => weapon.id != _equippedId),
      if (!fistEquipped) EquipmentCatalog.fist,
    ];
    final visibleRows = displayedWeapons.length > 3
        ? 3
        : displayedWeapons.length;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF242424),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF383838)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TableHeader(
            title: l10n.meleeWeapons.toUpperCase(),
            showUnequip: equippedWeaponId != null,
            onUnequip: () => onEquipWeapon(null),
          ),
          SizedBox(
            height: _weaponRowHeight * visibleRows,
            child: RadioGroup<String>(
              groupValue: _equippedId,
              onChanged: (value) {
                onEquipWeapon(value == EquipmentCatalog.fistId ? null : value);
              },
              child: ListView.builder(
                itemCount: displayedWeapons.length,
                itemExtent: _weaponRowHeight,
                itemBuilder: (context, index) =>
                    _weaponRow(context, displayedWeapons[index]),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFF383838))),
            ),
            child: TextButton.icon(
              onPressed: () => _editWeapon(context),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addWeapon),
              style: TextButton.styleFrom(
                foregroundColor: Colors.greenAccent,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
