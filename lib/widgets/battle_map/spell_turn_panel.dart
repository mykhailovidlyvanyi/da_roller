//lib/widgets/battle_map/spell_turn_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/spell_turn_roller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/widgets/character/attributes/allowed_test_rolls.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';
import 'package:da_roller/data/spells/spells.dart';

// What the spells on the one whose turn goes on still wait for: a button for every
// roll of this screen, and a word on whom the others are awaited from. The turn goes
// on beside it.
class SpellTurnPanel extends StatelessWidget {
  static const double width = 300;

  final SpellTurnRoller roller;
  final List<SpellTurnStep> steps;

  // False while other dice are still rolling.
  final bool canRoll;

  const SpellTurnPanel({
    super.key,
    required this.roller,
    required this.steps,
    required this.canRoll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('spell-turn-panel'),
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.testRequest),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              context.l10n.spellTurnTitle(steps.first.target.label),
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            for (final step in steps) _buildStep(context, step),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, SpellTurnStep step) {
    final l10n = context.l10n;

    return Column(
      key: ValueKey('spell-turn-${step.key}'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          getSpellName(step.spell, l10n.localeName),
          style: const TextStyle(
            color: AppColors.foreground,
            fontWeight: FontWeight.bold,
          ),
        ),
        ...switch (step) {
          SpellTurnTest() => _buildTest(step, l10n),
          SpellTurnRoll() => _buildRoll(step, l10n),
        },
      ],
    );
  }

  List<Widget> _buildTest(SpellTurnTest step, AppLocalizations l10n) {
    final character = roller.characterOf(step.target);
    if (character == null) {
      return [
        _note(
          step.isRerollAwaited
              ? l10n.targetTestMayReroll(step.target.label)
              : l10n.targetTestWaitingFor(step.target.label),
        ),
      ];
    }
    if (step.isRerollAwaited) return [_note(l10n.testMayReroll)];

    return [
      _note(
        l10n.spellTurnTest(
          SpellTurnRoller.targetNumberOf(step.effect, step.spell),
        ),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final (:key, :label, :roll) in allowedSpellTestRolls(
            step.spell.test?.focusIds ?? const [],
            character,
            l10n,
          ))
            _button(
              key: 'spell-turn-${step.key}-$key',
              label: label,
              onPressed: () => roller.rollTest(step.effect, roll, l10n),
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildRoll(SpellTurnRoll step, AppLocalizations l10n) {
    if (!roller.rollsFor(step.caster)) {
      return [
        _note(
          step.isReady
              ? l10n.spellTurnWaitingForRoll(step.caster.label)
              : l10n.spellTurnAfterTest(step.target.label),
        ),
      ];
    }

    final dice = _diceText(roller.rollOf(step, l10n));
    return [
      if (!step.isReady) _note(l10n.spellTurnAfterTest(step.target.label)),
      _button(
        key: 'spell-turn-${step.key}',
        label: step.roll.kind == SpellRollKind.healing
            ? l10n.spellTurnHealing(dice)
            : l10n.spellTurnDamage(dice),
        onPressed: step.isReady ? () => roller.rollEffect(step, l10n) : null,
      ),
    ];
  }

  static String _diceText(DiceRoll roll) => [
    '${roll.diceCount}d${roll.diceSides}',
    if (roll.totalModifier != 0) formatSignedModifier(roll.totalModifier),
  ].join();

  static Widget _note(String text) => Text(
    text,
    style: const TextStyle(color: AppColors.secondary, fontSize: 12),
  );

  Widget _button({
    required String key,
    required String label,
    required VoidCallback? onPressed,
  }) => OutlinedButton(
    key: ValueKey(key),
    onPressed: canRoll ? onPressed : null,
    child: Text(label),
  );
}

// A try to break free of a spell, a button on its chip. Without [onPressed] it is
// not the time for it, as [tooltip] tells.
typedef SpellEscapeButton = ({
  String key,
  String label,
  String tooltip,
  VoidCallback? onPressed,
});

// The ways the one with the effect [one] on them may break free of it.
//
// TODO: Block a way out that costs an action while another spell forbids all of them.
// One who is paralysed cannot act, but still climbs out of a Pit or breaks free of
// Stone's Embrace for a minor action. The free tests stay: that of the start of the turn
// and the one against Petrify. Then CharacterStatusService.forbiddenActions has to take
// the minor actions away too, so that the counter shows 0 of them.
// To see it: in a fight cast Pit and Mass Paralysis on a hero and fail both tests, then
// fail the test at the start of their turn. "Climb out" on the chip of Pit is active.
List<SpellEscapeButton> spellEscapeButtons(
  SpellTurnRoller roller,
  TokenEffect one,
  AppLocalizations l10n,
) {
  final escape = roller.escapeOf(one);
  final spell = findSpellById(one.effect.spellId);
  final target = roller.battleMap.map.tokenById(one.effect.targetId);
  final character = target == null ? null : roller.characterOf(target);
  if (escape == null || spell == null || character == null) return const [];

  final (:rule, :state) = escape;
  final what = switch (rule.escape) {
    SpellEscape.minorAction => l10n.spellEscapeMinorTooltip,
    SpellEscape.minorActionWithoutTest => l10n.spellEscapeWithoutTestTooltip,
    SpellEscape.onlyAction => l10n.spellEscapeOnlyTooltip,
    SpellEscape.none ||
    SpellEscape.startOfTurn ||
    SpellEscape.freeAction => l10n.spellEscapeFreeTooltip,
  };
  final blocked = switch (state) {
    SpellEscapeState.open => null,
    SpellEscapeState.otherTurn => l10n.spellEscapeOtherTurn,
    SpellEscapeState.tried => l10n.spellEscapeTried,
    SpellEscapeState.mayReroll => l10n.testMayReroll,
  };
  final tooltip = actionTooltip(
    l10n,
    what,
    reasons: [
      blocked ?? actionUsedNote(l10n, character.combat, rule.escape.cost),
    ].nonNulls.toList(),
    stillWorks: blocked == null,
  );

  if (!rule.escape.hasTest) {
    return [
      (
        key: one.effect.id,
        label: l10n.spellEscapeWithoutTest,
        tooltip: tooltip,
        onPressed: blocked == null ? () => roller.leave(one.effect) : null,
      ),
    ];
  }

  return [
    for (final (:key, :label, :roll) in allowedSpellTestRolls(
      spell.test?.focusIds ?? const [],
      character,
      l10n,
    ))
      (
        key: '${one.effect.id}-$key',
        label: l10n.spellEscapeTest(label),
        tooltip: tooltip,
        onPressed: blocked == null
            ? () => roller.rollTest(one.effect, roll, l10n)
            : null,
      ),
  ];
}
