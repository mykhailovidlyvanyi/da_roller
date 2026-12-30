//lib/widgets/battle_map/spell_turn_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/spell_turn_roller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/widgets/character/attributes/allowed_test_rolls.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// What the spells on the map still wait for: a button for every roll of this screen,
// and a word on whom the others are awaited from. The turn goes on beside it.
class SpellTurnPanel extends StatelessWidget {
  static const double width = 300;

  final SpellTurnRoller roller;
  final List<SpellTurnStep> steps;

  // Whom the spells pushed into something, for the game master, who puts them away.
  final List<SpellBump> bumps;

  // False while other dice are still rolling.
  final bool canRoll;

  const SpellTurnPanel({
    super.key,
    required this.roller,
    required this.steps,
    this.bumps = const [],
    required this.canRoll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (steps.firstOrNull) {
      SpellTurnTest(:final target) ||
      SpellTurnRoll(:final target) => l10n.spellTurnTitle(target.label),
      SpellHoldTest() ||
      SpellWardStep() ||
      SpellBlastStep() ||
      SpellMoveStep() => l10n.spellHealthPanelTitle,
      _ => l10n.spellZonesPanelTitle,
    };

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
              title,
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            for (final step in steps) _buildStep(context, step),
            for (final bump in bumps) _buildBump(bump, l10n),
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
          SpellTurnTest() => _buildTest(
            step,
            l10n,
            isRerollAwaited: step.isRerollAwaited,
            onRoll: (roll) => roller.rollTest(step.effect, roll, l10n),
          ),
          SpellTurnRoll() => _buildRoll(
            step,
            l10n,
            caster: step.caster,
            kind: step.roll.kind,
            isReady: step.isReady,
            roll: () => roller.rollOf(step, l10n),
            onRoll: () => roller.rollEffect(step, l10n),
          ),
          SpellZoneTestStep() => [
            _note(
              spellZoneRules[step.zone.spellId]?.triggerMeters != null
                  ? l10n.zoneEventCaught(step.target.label)
                  : _whatHappened(step.event.trigger, step.target.label, l10n),
            ),
            ..._buildTest(
              step,
              l10n,
              isRerollAwaited: step.isRerollAwaited,
              onRoll: (roll) => roller.rollZoneTest(step, roll, l10n),
            ),
          ],
          SpellZoneRollStep() => [
            _note(_whoIsIn(step, l10n)),
            ..._buildRoll(
              step,
              l10n,
              caster: step.caster,
              kind: step.roll.kind,
              isReady: step.isReady,
              roll: () => roller.zoneRollOf(step, l10n),
              onRoll: () => roller.rollZone(step, l10n),
            ),
          ],
          SpellHoldTest() => [
            _note(l10n.spellHoldFrom(step.target.label)),
            ..._buildTest(
              step,
              l10n,
              isRerollAwaited: step.isRerollAwaited,
              onRoll: (roll) => roller.rollHoldTest(step, roll, l10n),
            ),
          ],
          SpellWardStep() => [
            _note(l10n.spellWardFired(step.target.label)),
            ..._buildRoll(
              step,
              l10n,
              caster: step.caster,
              kind: step.roll.kind,
              isReady: true,
              roll: () => roller.wardRollOf(step, l10n),
              onRoll: () => roller.rollWard(step, l10n),
            ),
          ],
          SpellBlastStep() => [
            _note(
              l10n.spellBlastFrom(
                step.target.label,
                [for (final target in step.targets) target.label].join(', '),
              ),
            ),
            ..._buildRoll(
              step,
              l10n,
              caster: step.caster,
              kind: step.roll.kind,
              isReady: true,
              roll: () => roller.blastRollOf(step, l10n),
              onRoll: () => roller.rollBlast(step, l10n),
            ),
            ..._buildDrop(step, step.caster, l10n),
          ],
          SpellMoveStep() => [
            ..._buildMove(step, l10n),
            ..._buildDrop(step, step.caster, l10n),
          ],
        },
      ],
    );
  }

  List<Widget> _buildMove(SpellMoveStep step, AppLocalizations l10n) {
    if (!roller.rollsFor(step.caster)) {
      return [_note(l10n.spellMoveWaiting(step.caster.label))];
    }

    return [
      _note(l10n.spellMoveFrom(step.target.label)),
      if (step.targets.isEmpty) _note(l10n.spellMoveNobody),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final target in step.targets)
            _button(
              key: 'spell-turn-${step.key}-${target.id}',
              label: target.label,
              onPressed: () => roller.moveOn(step, target),
            ),
        ],
      ),
    ];
  }

  // The caster may let it come to nothing, and so may the game master for one who is
  // away.
  List<Widget> _buildDrop(
    SpellTurnStep step,
    BattleMapToken caster,
    AppLocalizations l10n,
  ) => [
    if (roller.rollsFor(caster) || roller.by().isGameMaster)
      TextButton(
        key: ValueKey('drop-${step.key}'),
        onPressed: () => roller.drop(step),
        child: Text(l10n.spellReactionDrop),
      ),
  ];

  static String _whoIsIn(SpellZoneRollStep step, AppLocalizations l10n) {
    final names = [for (final target in step.targets) target.label].join(', ');
    // Only one of them has come to a glyph, and it works on all around it.
    final isGlyph = spellZoneRules[step.zone.spellId]?.triggerMeters != null;

    return isGlyph
        ? l10n.zoneEventCaught(names)
        : _whatHappened(step.events.first.trigger, names, l10n);
  }

  static String _whatHappened(
    SpellZoneTrigger trigger,
    String name,
    AppLocalizations l10n,
  ) => switch (trigger) {
    SpellZoneTrigger.entered => l10n.zoneEventEntered(name),
    SpellZoneTrigger.turnStarted => l10n.zoneEventTurnStarted(name),
    SpellZoneTrigger.moved => l10n.zoneEventMoved(name),
    SpellZoneTrigger.ignited => l10n.zoneEventIgnited(name),
    SpellZoneTrigger.bumped => l10n.zoneEventBumped(name),
    // Nobody rolls for it.
    SpellZoneTrigger.left => name,
  };

  Widget _buildBump(SpellBump bump, AppLocalizations l10n) => Column(
    key: ValueKey('spell-bump-${bump.event.id}'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        getSpellName(bump.spell, l10n.localeName),
        style: const TextStyle(
          color: AppColors.foreground,
          fontWeight: FontWeight.bold,
        ),
      ),
      _note(_whatHappened(bump.event.trigger, bump.target.label, l10n)),
      TextButton(
        key: ValueKey('dismiss-${bump.event.id}'),
        onPressed: () => roller.dismiss(bump.event),
        child: Text(l10n.zoneEventDismiss),
      ),
    ],
  );

  List<Widget> _buildTest(
    SpellTurnStep step,
    AppLocalizations l10n, {
    required bool isRerollAwaited,
    required void Function(DiceRoll roll) onRoll,
  }) {
    final character = roller.characterOf(step.target);
    if (character == null) {
      return [
        _note(
          isRerollAwaited
              ? l10n.targetTestMayReroll(step.target.label)
              : l10n.targetTestWaitingFor(step.target.label),
        ),
      ];
    }
    if (isRerollAwaited) return [_note(l10n.testMayReroll)];

    return [
      _note(
        l10n.spellTurnTest(
          SpellTurnRoller.targetNumberOf(step.source, step.spell),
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
              onPressed: () => onRoll(roll),
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildRoll(
    SpellTurnStep step,
    AppLocalizations l10n, {
    required BattleMapToken caster,
    required SpellRollKind kind,
    required bool isReady,
    required DiceRoll Function() roll,
    required VoidCallback onRoll,
  }) {
    if (!roller.rollsFor(caster)) {
      return [
        _note(
          isReady
              ? l10n.spellTurnWaitingForRoll(caster.label)
              : l10n.spellTurnAfterTest(step.target.label),
        ),
      ];
    }

    final dice = _diceText(roll());
    return [
      if (!isReady) _note(l10n.spellTurnAfterTest(step.target.label)),
      _button(
        key: 'spell-turn-${step.key}',
        label: switch (kind) {
          SpellRollKind.damage => l10n.spellTurnDamage(dice),
          SpellRollKind.healing => l10n.spellTurnHealing(dice),
          SpellRollKind.manaGain ||
          SpellRollKind.manaLoss => l10n.spellTurnMana(dice),
        },
        onPressed: isReady ? onRoll : null,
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
