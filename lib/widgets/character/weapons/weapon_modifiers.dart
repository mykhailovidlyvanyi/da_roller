//lib/widgets/character/weapons/weapon_modifiers.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/damage_roll_service.dart';

/// A value such as +3, -1 or +0.
String formatSignedModifier(int value) => value >= 0 ? '+$value' : '$value';

/// Damage such as 2d6, 1d6 + 3 or 1d3 - 1.
String formatDamage(int dice, int modifier, {int sides = 6}) {
  if (modifier == 0) return '${dice}d$sides';
  return modifier > 0
      ? '${dice}d$sides + $modifier'
      : '${dice}d$sides - ${modifier.abs()}';
}

/// Everything the character adds to the attack and damage rolls of a
/// weapon: the attribute, the focus and the weapon's own bonuses.
class WeaponModifiers {
  final String? attackAttributeName;
  final int attackAttribute;
  final int focus;
  final int attackBonus;

  final int damageDice;
  final int damageDieSides;
  final String damageAttributeName;
  final int damageAttribute;
  final int damageBonus;

  /// What talents and class powers add to the attack, such as Thrown Weapon
  /// Style.
  final int talentAttackBonus;

  /// Damage talents add, such as Mounted Combat Style while mounted.
  final int talentDamageBonus;

  /// What Expert Strike adds to damage and takes off the attack.
  final int expertStrike;

  WeaponModifiers({
    required Weapon weapon,
    required List<CharacterAttribute> attributes,
    this.talentAttackBonus = 0,
    this.talentDamageBonus = 0,
    this.expertStrike = 0,
  }) : attackAttributeName = AttackRollService.attributeName(weapon),
       attackAttribute = AttackRollService.attributeValue(
         weapon: weapon,
         attributes: attributes,
       ),
       focus = AttackRollService.focusBonus(
         weapon: weapon,
         attributes: attributes,
       ),
       attackBonus = weapon.attackBonus,
       damageDice = weapon.damageDice,
       damageDieSides = weapon.damageDieSides,
       damageAttributeName = DamageRollService.attributeName(weapon),
       damageAttribute = DamageRollService.attributeValue(
         weapon: weapon,
         attributes: attributes,
       ),
       damageBonus = weapon.damageModifier;

  int get attackTotal =>
      attackAttribute + focus + attackBonus + talentAttackBonus - expertStrike;

  int get damageModifierTotal =>
      damageAttribute + damageBonus + talentDamageBonus + expertStrike;
}

/// Attack column of a weapon row: the total attack modifier and the
/// attribute, focus and weapon bonus it is made of, as +6 (+3Str +2F +1W).
class AttackModifiersCell extends StatelessWidget {
  final WeaponModifiers modifiers;
  final int flex;

  /// Null for a weapon the player cannot edit.
  final VoidCallback? onTap;

  const AttackModifiersCell({
    super.key,
    required this.modifiers,
    required this.flex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final attributeName = modifiers.attackAttributeName;

    return _ModifiersCell(
      flex: flex,
      onTap: onTap,
      total: formatSignedModifier(modifiers.attackTotal),
      parts: [
        if (attributeName != null)
          '${formatSignedModifier(modifiers.attackAttribute)}'
              '${getAttributeShortName(attributeName, languageCode)}',
        '${formatSignedModifier(modifiers.focus)}${l10n.focusShort}',
        '${formatSignedModifier(modifiers.attackBonus)}${l10n.weaponShort}',
        if (modifiers.talentAttackBonus != 0)
          '${formatSignedModifier(modifiers.talentAttackBonus)}'
              '${l10n.talentShort}',
        if (modifiers.expertStrike != 0)
          '${formatSignedModifier(-modifiers.expertStrike)}'
              '${l10n.expertStrikeShort}',
      ],
    );
  }
}

/// Damage column of a weapon row: the total damage and the attribute and
/// weapon bonus added to the weapon dice, as 2d6 + 2 (+3Str -1W), and the
/// talent bonus when there is one, as 2d6 + 3 (+3Str -1W +1T).
class DamageModifiersCell extends StatelessWidget {
  final WeaponModifiers modifiers;
  final int flex;

  /// Null for a weapon the player cannot edit.
  final VoidCallback? onTap;

  const DamageModifiersCell({
    super.key,
    required this.modifiers,
    required this.flex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return _ModifiersCell(
      flex: flex,
      onTap: onTap,
      total: formatDamage(
        modifiers.damageDice,
        modifiers.damageModifierTotal,
        sides: modifiers.damageDieSides,
      ),
      parts: [
        '${formatSignedModifier(modifiers.damageAttribute)}'
            '${getAttributeShortName(modifiers.damageAttributeName, languageCode)}',
        '${formatSignedModifier(modifiers.damageBonus)}'
            '${context.l10n.weaponShort}',
        if (modifiers.talentDamageBonus != 0)
          '${formatSignedModifier(modifiers.talentDamageBonus)}'
              '${context.l10n.talentShort}',
        if (modifiers.expertStrike != 0)
          '${formatSignedModifier(modifiers.expertStrike)}'
              '${context.l10n.expertStrikeShort}',
      ],
    );
  }
}

/// A total followed by the modifiers it is made of, in parentheses.
class _ModifiersCell extends StatelessWidget {
  final int flex;
  final VoidCallback? onTap;
  final String total;
  final List<String> parts;

  const _ModifiersCell({
    required this.flex,
    required this.onTap,
    required this.total,
    required this.parts,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: total),
                TextSpan(
                  text: ' (${parts.join(' ')})',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            // Room for the talents in a narrow column.
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
