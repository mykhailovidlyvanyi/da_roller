//lib/widgets/character/actions_section/turn_controls.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/services/action_roll_service.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/awaited_button.dart';
import 'package:da_roller/widgets/battle_map/turn_dialogs.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// Follows the encounter of the hero: the initiative roll that starts it, then
// the buttons for a new turn, the end of the round and of the encounter, with
// the actions left in this turn. The same block is on the sheet and on the
// battle map.
class TurnControls extends StatelessWidget {
  static const _border = BorderSide(color: AppColors.border);

  // Attributes as rolls use them, the armour penalty included.
  final List<CharacterAttribute> attributes;

  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onCombatChanged;

  // The metres paid for this turn and how many of them are left. Null before
  // the hero moves.
  final ({int left, int paid})? meters;

  // What the spells in effect take out of the turn.
  final ForbiddenActions forbidden;

  // What the actions and spells in effect add to a roll.
  final List<RollEffect> Function(DiceRoll roll) effectsOn;

  // Rolls initiative, which starts the encounter.
  final ValueChanged<DiceRoll> onRollInitiative;

  // The turn or the encounter is over: what was rolled no longer counts.
  final VoidCallback onTurnReset;

  // Called first when the encounter ends: what still waits is given up.
  final VoidCallback? onEncounterEnd;

  // The turn in the fight on the battle map. Null when the hero counts the turns
  // by themselves.
  final SharedTurn? sharedTurn;

  // On the battle map the buttons keep to the right, and those of the fight on
  // it are in the top bar, see InitiativeStrip.
  final bool isOnMap;

  const TurnControls({
    super.key,
    required this.attributes,
    required this.combat,
    required this.onCombatChanged,
    this.meters,
    this.forbidden = (major: false, minor: false),
    required this.effectsOn,
    required this.onRollInitiative,
    required this.onTurnReset,
    this.onEncounterEnd,
    this.sharedTurn,
    this.isOnMap = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: isOnMap ? WrapAlignment.end : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: isOnMap && sharedTurn != null
          ? _buildOnSharedMap(context.l10n, sharedTurn!.stage)
          : switch (sharedTurn) {
              // The top bar of the map has the button.
              _ when canRollInitiative(combat, sharedTurn) => [
                if (!isOnMap) ...[
                  _buildInitiative(context),
                  if (sharedTurn case final shared?)
                    ..._buildTurnButtons(context.l10n, shared),
                ],
              ],
              null || SharedTurn(stage: SharedTurnStage.away) => _buildTurn(
                context.l10n,
              ),
              final shared => _buildSharedTurn(context.l10n, shared),
            },
    );
  }

  // The top bar of the map has all the rest, see InitiativeStrip.
  List<Widget> _buildOnSharedMap(
    AppLocalizations l10n,
    SharedTurnStage stage,
  ) => switch (stage) {
    SharedTurnStage.gathering ||
    SharedTurnStage.own => [_buildActionCounter(l10n)],
    SharedTurnStage.away ||
    SharedTurnStage.toRoll ||
    SharedTurnStage.waiting => const [],
  };

  // The fight on the map starts the turns and ends the rounds.
  List<Widget> _buildSharedTurn(AppLocalizations l10n, SharedTurn shared) {
    final note = switch (shared) {
      SharedTurn(stage: SharedTurnStage.gathering, onEnd: null) =>
        l10n.turnAwaitsBeginning,
      SharedTurn(stage: SharedTurnStage.waiting, currentName: final name?) =>
        l10n.turnOfOther(name),
      _ => null,
    };

    return [
      ..._buildTurnButtons(l10n, shared),
      if (note != null)
        Text(
          note,
          key: const ValueKey('shared-turn-note'),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      _buildActionCounter(l10n),
    ];
  }

  // They stay in the turn of another one too, and only do nothing then.
  List<Widget> _buildTurnButtons(AppLocalizations l10n, SharedTurn shared) => [
    if (shared.onEnd case final onEnd?)
      Builder(
        builder: (context) => AwaitedButton(
          isWaiting: onEnd.isWaiting,
          color: AppColors.action,
          builder: (color) => _button(
            key: 'end-turn',
            label: l10n.endTurn,
            icon: Icons.skip_next,
            tooltip: switch (onEnd.block) {
              final block? => turnBlockText(l10n, block),
              null when shared.stage == SharedTurnStage.own =>
                l10n.endTurnTooltip,
              null => l10n.newTurnTooltip,
            },
            color: color,
            onPressed: onEnd.block == null
                ? () => endTurn(context, onEnd)
                : null,
          ),
        ),
      ),
    if (shared.onRewind case final onRewind?)
      Builder(
        builder: (context) => AwaitedButton(
          isWaiting: onRewind.isWaiting,
          color: AppColors.action,
          builder: (color) => _button(
            key: 'rewind-turn',
            label: l10n.rewindTurn,
            icon: rewindTurnIcon,
            tooltip: switch (onRewind.block) {
              final block? => turnBlockText(l10n, block),
              null => l10n.rewindTurnTooltip,
            },
            color: color,
            onPressed: onRewind.block == null
                ? () => rewindTurn(context, onRewind)
                : null,
          ),
        ),
      ),
  ];

  static bool canRollInitiative(CharacterCombat combat, SharedTurn? shared) =>
      shared == null || shared.stage == SharedTurnStage.away
      ? !combat.isInEncounter
      : shared.stage == SharedTurnStage.toRoll;

  // The initiative roll, and the tooltip that tells what is rolled.
  static ({DiceRoll roll, String tooltip}) initiativeOf(
    BuildContext context, {
    required List<CharacterAttribute> attributes,
    required List<RollEffect> Function(DiceRoll roll) effectsOn,
  }) {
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

    return (
      roll: roll,
      tooltip:
          '$name ${formatSignedModifier(modifier)}\n'
          '${l10n.rollInitiativeTooltip}',
    );
  }

  Widget _buildInitiative(BuildContext context) {
    final (:roll, :tooltip) = initiativeOf(
      context,
      attributes: attributes,
      effectsOn: effectsOn,
    );

    return _button(
      key: 'roll-initiative',
      label: context.l10n.rollInitiative,
      icon: Icons.casino_outlined,
      tooltip: tooltip,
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
    required VoidCallback? onPressed,
    Color color = AppColors.action,
  }) {
    return Tooltip(
      message: tooltip,
      child: OutlinedButton.icon(
        key: ValueKey(key),
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: OutlinedButton.styleFrom(foregroundColor: color, side: _border),
      ),
    );
  }

  // What is left of the turn: a major and a minor action, or two minor ones,
  // and the metres of the move that is not over. Both ways show while both are
  // open. A forbidden action shows as spent.
  Widget _buildActionCounter(AppLocalizations l10n) {
    final hasNothing = forbidden.major && forbidden.minor;
    final major = hasNothing ? 1 : combat.majorActionsUsed;
    final minor = hasNothing ? 1 : combat.minorActionsUsed;

    TextSpan count(String text, int left) => TextSpan(
      text: text,
      style: TextStyle(
        color: left <= 0 ? AppColors.warning : AppColors.foreground,
        fontWeight: FontWeight.w500,
      ),
    );

    final majorLeft = forbidden.major ? 0 : max(0, 1 - major);
    final minorLeft = max(0, 1 - minor);
    final twoMinorLeft = max(0, 2 - minor);
    const separator = TextSpan(text: ' · ');
    final walk = [
      if (meters case (:final left, :final paid) when !forbidden.major) ...[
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
