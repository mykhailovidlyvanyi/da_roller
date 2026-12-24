//lib/widgets/character/actions_section/turn_controls.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/services/action_roll_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// Follows the encounter of the hero: the initiative roll that starts it, then
// the buttons for a new turn, the end of the round and of the encounter, with
// the actions left in this turn. The same block is on the sheet and on the
// battle map.
class TurnControls extends StatelessWidget {
  // Attributes as rolls use them, the armour penalty included.
  final List<CharacterAttribute> attributes;

  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onCombatChanged;

  // The metres paid for this turn and how many of them are left. Null before
  // the hero moves.
  final ({int left, int paid})? meters;

  // What the actions and spells in effect add to a roll.
  final List<RollEffect> Function(DiceRoll roll) effectsOn;

  // Rolls initiative, which starts the encounter.
  final ValueChanged<DiceRoll> onRollInitiative;

  // The turn or the encounter is over: what was rolled no longer counts.
  final VoidCallback onTurnReset;

  // Called first when the encounter ends: what still waits is given up.
  final VoidCallback? onEncounterEnd;

  // Which side the buttons keep to.
  final WrapAlignment alignment;

  const TurnControls({
    super.key,
    required this.attributes,
    required this.combat,
    required this.onCombatChanged,
    this.meters,
    required this.effectsOn,
    required this.onRollInitiative,
    required this.onTurnReset,
    this.onEncounterEnd,
    this.alignment = WrapAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: combat.isInEncounter
          ? _buildTurn(context.l10n)
          : [_buildInitiative(context)],
    );
  }

  // The tooltip tells what is rolled.
  Widget _buildInitiative(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final roll = ActionRollService.initiativeRoll(
      attributes: attributes,
      attributeLabel: l10n.attribute,
      focusLabel: l10n.focus,
    );
    final modifier = roll.withEffects(effectsOn(roll)).totalModifier;
    final hasFocus = roll.extraModifier != null;
    final name = hasFocus
        ? getCharacterFocusName(
            ActionRollService.initiativeFocusId,
            languageCode,
          )
        : getAttributeName('DEXTERITY', languageCode);

    return _button(
      key: 'roll-initiative',
      label: l10n.rollInitiative,
      icon: Icons.casino_outlined,
      tooltip:
          '$name ${formatSignedModifier(modifier)}\n'
          '${l10n.rollInitiativeTooltip}',
      onPressed: () => onRollInitiative(roll),
    );
  }

  List<Widget> _buildTurn(AppLocalizations l10n) {
    final hasRoundEffect = combat.effects.any(
      (effect) => effect.kind.duration == EffectDuration.round,
    );

    return [
      _button(
        key: 'new-turn',
        label: l10n.newTurn,
        icon: Icons.replay,
        tooltip: l10n.newTurnTooltip,
        onPressed: () {
          onTurnReset();
          onCombatChanged(combat..startTurn());
        },
      ),
      // A round can end before the next turn of the hero starts.
      if (hasRoundEffect)
        _button(
          key: 'end-round',
          label: l10n.endRound,
          tooltip: l10n.endRoundTooltip,
          icon: Icons.hourglass_bottom,
          onPressed: () => onCombatChanged(combat..endRound()),
        ),
      _button(
        key: 'end-encounter',
        label: l10n.endEncounter,
        icon: Icons.flag_outlined,
        tooltip: l10n.endEncounterTooltip,
        onPressed: () {
          onEncounterEnd?.call();
          onTurnReset();
          onCombatChanged(combat..endEncounter());
        },
      ),
      _buildActionCounter(l10n),
    ];
  }

  Widget _button({
    required String key,
    required String label,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: OutlinedButton.icon(
        key: ValueKey(key),
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.action,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  // What is left of the turn: a major and a minor action, or two minor ones,
  // and the metres of the move that is not over. Both ways show while both are
  // open.
  Widget _buildActionCounter(AppLocalizations l10n) {
    final major = combat.majorActionsUsed;
    final minor = combat.minorActionsUsed;

    TextSpan count(String text, int left) => TextSpan(
      text: text,
      style: TextStyle(
        color: left <= 0 ? AppColors.warning : AppColors.foreground,
        fontWeight: FontWeight.w500,
      ),
    );

    final majorLeft = max(0, 1 - major);
    final minorLeft = max(0, 1 - minor);
    final twoMinorLeft = max(0, 2 - minor);
    const separator = TextSpan(text: ' · ');
    final walk = [
      if (meters case (:final left, :final paid)) ...[
        separator,
        count(l10n.metersLeftCount(left, paid), left),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Tooltip(
        message: l10n.actionCounterTooltip,
        child: Text.rich(
          key: const ValueKey('action-counter'),
          TextSpan(
            children: [
              if (major > 0 || minor < 2) ...[
                count(l10n.majorActionCount(majorLeft), majorLeft),
                separator,
                count(l10n.minorActionCount(minorLeft), minorLeft),
                ...walk,
              ],
              if (major == 0 && minor < 2)
                TextSpan(text: ' ${l10n.actionCountOr} '),
              if (major == 0) ...[
                count(l10n.twoMinorActionCount(twoMinorLeft), twoMinorLeft),
                ...walk,
              ],
            ],
          ),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ),
    );
  }
}
