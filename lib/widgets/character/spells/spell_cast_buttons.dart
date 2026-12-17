//lib/widgets/character/spells/spell_cast_buttons.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';

// Why the spell cannot be cast, or that its action is already used. Null when
// there is nothing to tell.
String? spellCastNote(
  AppLocalizations l10n,
  SpellCasting casting,
  Spell spell,
) {
  return switch (casting.blockOf(spell)) {
    null when casting.isActionUsed(spell) =>
      '${l10n.majorAction} - ${l10n.actionUsed}',
    null => null,
    ActionBlock.dying => l10n.actionBlockDying,
    _ => l10n.notEnoughManaForSpell(
      casting.costOf(spell),
      casting.combat.availableMana,
    ),
  };
}

// "Constitution (Stamina) vs 17": the test of the targets against the
// spellpower. Null for a spell without a test.
String? spellResistText(
  AppLocalizations l10n,
  String languageCode,
  SpellCasting casting,
  Spell spell,
) {
  if (!spell.hasTest) return null;

  final attribute = focuses
      .firstWhereOrNull((focus) => focus.id == spell.testFocusIds.first)
      ?.attribute;
  final focusNames = spell.testFocusIds
      .map((id) => getCharacterFocusName(id, languageCode))
      .join(' / ');
  final test = attribute == null
      ? focusNames
      : '${getAttributeShortName(attribute, languageCode)} ($focusNames)';

  return l10n.spellResistAgainst(test, casting.spellpower(spell));
}

// The damage or healing of the spell as "2d6 + 3 pen.", or null.
String? spellEffectText(
  AppLocalizations l10n,
  SpellCasting casting,
  Spell spell,
) {
  final text = casting.effectText(spell);
  final isPenetrating = casting.effectOf(spell)?.isPenetrating ?? false;

  return text != null && isPenetrating
      ? '$text ${l10n.spellPenetratingShort}'
      : text;
}

// The button that casts the spell and, for a spell that deals damage or heals,
// the one that rolls it. The cast button is grey but still works when the
// action of the spell is already used.
class SpellCastButtons extends StatelessWidget {
  static const double _iconButtonSize = 36;

  final Spell spell;
  final SpellCasting casting;

  // Start of the keys, so the buttons of a spell can be in several places.
  final String keyPrefix;

  // Buttons with the Mana and the dice on them instead of icons alone.
  final bool isLabelled;

  // Keeps the room of a missing roll button, so the buttons line up in a table.
  final bool keepsRollRoom;

  const SpellCastButtons({
    super.key,
    required this.spell,
    required this.casting,
    required this.keyPrefix,
    this.isLabelled = false,
    this.keepsRollRoom = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cost = casting.costOf(spell);
    final isBlocked = casting.blockOf(spell) != null;
    final note = spellCastNote(l10n, casting, spell);
    final effect = casting.effectOf(spell);
    final isHealing = effect?.kind == SpellRollKind.healing;
    final rollLabel = isHealing ? l10n.spellRollHealing : l10n.rollDamage;

    final buttons = [
      _button(
        key: '$keyPrefix-cast-${spell.id}',
        label: '${l10n.spellCast} (${l10n.actionManaCost(cost)})',
        tooltip: [
          if (!isBlocked) l10n.spellCastTooltip(cost),
          ?note,
        ].join('\n'),
        icon: Icons.auto_fix_high,
        color: casting.isActionUsed(spell)
            ? AppColors.disabled
            : AppColors.mana,
        onPressed: isBlocked ? null : () => casting.onCast(spell),
      ),
      if (effect != null)
        _button(
          key: '$keyPrefix-effect-roll-${spell.id}',
          label: '$rollLabel (${spellEffectText(l10n, casting, spell)})',
          tooltip: rollLabel,
          icon: isHealing ? Icons.favorite : Icons.heart_broken,
          color: isHealing ? AppColors.health : AppColors.damageRoll,
          onPressed: casting.canRollEffect
              ? () => casting.onRollEffect(spell)
              : null,
        )
      else if (keepsRollRoom)
        const SizedBox.square(dimension: _iconButtonSize),
    ];

    return isLabelled
        ? Wrap(spacing: 8, runSpacing: 8, children: buttons)
        : Row(mainAxisSize: MainAxisSize.min, children: buttons);
  }

  Widget _button({
    required String key,
    required String label,
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    final shownColor = onPressed == null ? AppColors.disabled : color;

    if (isLabelled) {
      return Tooltip(
        message: tooltip,
        child: OutlinedButton.icon(
          key: ValueKey(key),
          onPressed: onPressed,
          icon: Icon(icon, size: 18, color: shownColor),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: shownColor,
            disabledForegroundColor: shownColor,
            side: BorderSide(color: shownColor),
          ),
        ),
      );
    }

    return IconButton(
      key: ValueKey(key),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: _iconButtonSize,
        height: _iconButtonSize,
      ),
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 19, color: shownColor),
    );
  }
}
