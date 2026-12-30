//lib/widgets/character/spells/spell_cast_buttons.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/widgets/character/common/captioned_icon_button.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:da_roller/widgets/character/spells/test_label.dart';

// Why the spell cannot be cast, or that its action is already used. Null when
// there is nothing to tell.
String? spellCastNote(
  AppLocalizations l10n,
  SpellCasting casting,
  Spell spell,
) {
  final restriction = spellRestrictionOf(l10n, casting, spell);

  return switch (casting.blockOf(spell)) {
    null when restriction != null => restriction,
    null when casting.isActionUsed(spell) => actionUsedNote(
      l10n,
      casting.combat,
      ActionCost.major,
    ),
    null when casting.isTooLongForFight(spell) => l10n.spellCastOutOfFight,
    null => null,
    ActionBlock.dying => l10n.actionBlockDying,
    _ => l10n.notEnoughManaForSpell(
      casting.costOf(spell),
      casting.combat.availableMana,
    ),
  };
}

// The spell on the caster that does not let them cast [spell] in a fight. It still
// can be cast, as the GM may allow it.
String? spellRestrictionOf(
  AppLocalizations l10n,
  SpellCasting casting,
  Spell spell,
) => switch (casting.spellsInEffect.forbiddingCasts.firstOrNull) {
  final forbidding? => l10n.actionForbiddenBySpell(
    getSpellName(forbidding.spell, l10n.localeName),
  ),
  null => spellRestrictionNote(
    l10n,
    casting.spellsInEffect,
    casting.combat,
    cost: casting.takesMajorAction(spell) ? ActionCost.major : ActionCost.free,
    isAttack: spell.type == SpellType.attack,
  ),
};

// "Constitution (Stamina) vs 17": the test of the targets against the
// spellpower, or "Strength (Might) vs Magic (Spirit)" for an opposed test.
// Null for a spell without a test.
String? spellResistText(
  AppLocalizations l10n,
  String languageCode,
  SpellCasting casting,
  Spell spell,
) {
  final test = spell.test;
  if (test == null) return null;

  final targetTest = testLabel(test.focusIds, languageCode, short: true);

  return switch (test.difficulty) {
    AgainstSpellpower() => l10n.spellResistAgainst(
      targetTest,
      casting.spellpower(spell),
    ),
    OpposedSpellTest(:final casterFocusIds) => l10n.spellOpposedAgainst(
      targetTest,
      testLabel(casterFocusIds, languageCode, short: true),
    ),
  };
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

enum SpellCastButtonStyle {
  // Icons alone, for a table.
  icon,

  // Icons with a short name under them.
  captioned,

  // Buttons with the Mana and the dice on them.
  labelled,
}

// The button that casts the spell and, for a spell that deals damage or heals,
// the one that rolls it. The cast button is grey but still works when the
// action of the spell is already used, and so is the roll button until the
// spell is cast and after its effect is rolled.
class SpellCastButtons extends StatelessWidget {
  static const double _iconButtonSize = 36;

  final Spell spell;
  final SpellCasting casting;

  // Start of the keys, so the buttons of a spell can be in several places.
  final String keyPrefix;

  final SpellCastButtonStyle style;

  // Keeps the room of a missing roll button, so the buttons line up in a table.
  final bool keepsRollRoom;

  // Why the spell cannot be cast on the target of the battle map, see
  // ActionsSection.target. The cast button does not work then.
  final String? targetNote;

  // Who the spell is cast against, when it reaches a token of the battle map.
  final RollTarget? target;

  // Who a spell with Spell.secondaryTargets goes on to after [target], and
  // how they are picked on the map. Null picking hides the pick button. For a
  // spell with PickedTargets, all its targets.
  final List<RollTarget> secondaryTargets;
  final SecondaryTargetPicking? picking;

  // Lets the caster pick the area of the spell on the battle map. A button for it
  // takes the place of the cast button then, or in the grimoire the cast button
  // does it.
  final AreaPickStarter? onPickArea;

  const SpellCastButtons({
    super.key,
    required this.spell,
    required this.casting,
    required this.keyPrefix,
    this.style = SpellCastButtonStyle.icon,
    this.keepsRollRoom = false,
    this.targetNote,
    this.target,
    this.secondaryTargets = const [],
    this.picking,
    this.onPickArea,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final areaButton = _areaButton(l10n);
    final cost = casting.costOf(spell);
    final isBlocked = casting.blockOf(spell) != null || targetNote != null;
    final note = casting.blockOf(spell) == null
        ? targetNote ?? spellCastNote(l10n, casting, spell)
        : spellCastNote(l10n, casting, spell);
    final effect = casting.effectOf(spell);
    final isHealing = effect?.kind == SpellRollKind.healing;
    final testBlock = casting.effectBlockOf(spell);
    final canRollEffect = casting.canRollEffect && testBlock == null;
    final isLate =
        casting.isActionUsed(spell) ||
        casting.isTooLongForFight(spell) ||
        spellRestrictionOf(l10n, casting, spell) != null;
    final rollLabel = isHealing ? l10n.spellRollHealing : l10n.rollDamage;

    final castButton =
        areaButton ??
        _button(
          key: '$keyPrefix-cast-${spell.id}',
          label: '${l10n.spellCast} (${l10n.actionManaCost(cost)})',
          caption: l10n.spellCast,
          tooltip: actionTooltip(
            l10n,
            l10n.spellCastTooltip(cost),
            reasons: [?note],
            stillWorks: !isBlocked,
          ),
          icon: Icons.auto_fix_high,
          color: AppColors.mana,
          looksDisabled: isLate || targetNote != null,
          onPressed: isBlocked
              ? null
              : () => casting.onCast(
                  spell,
                  target: target,
                  secondaries: secondaryTargets,
                ),
        );
    // The map asks for the roll itself.
    final isLeftToMap =
        casting.isLeftToMap(spell) ||
        onPickArea != null &&
            (style == SpellCastButtonStyle.labelled &&
                    casting.isEffectOfZone(spell) ||
                casting.isEffectLater(spell));
    // On the map the caster picks themselves by their token.
    final underCast = [
      if (areaButton == null || style == SpellCastButtonStyle.labelled)
        ?_selfButton(l10n, isLate: isLate),
      ?_pickButton(l10n),
    ];

    final buttons = [
      // The targets are picked before the cast, under its button.
      if (underCast.isEmpty)
        castButton
      else if (style == SpellCastButtonStyle.labelled) ...[
        castButton,
        ...underCast,
      ] else
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [castButton, ...underCast],
        ),
      if (effect != null && !isLeftToMap)
        _button(
          key: '$keyPrefix-effect-roll-${spell.id}',
          label: '$rollLabel (${spellEffectText(l10n, casting, spell)})',
          caption: isHealing ? l10n.healingShort : l10n.damage,
          tooltip: actionTooltip(
            l10n,
            rollLabel,
            reasons: [
              if (!casting.canRollEffect)
                l10n.actionBlockDying
              else if (testBlock != null)
                switch (testBlock) {
                  TargetTestStage.passed => l10n.targetTestPassed,
                  TargetTestStage.awaited ||
                  TargetTestStage.failed => l10n.targetTestAwaited,
                }
              else if (!casting.isEffectReady(spell))
                switch (casting.effectStageOf(spell)) {
                  EffectRollStage.failed => l10n.effectCastFailed,
                  EffectRollStage.done => l10n.effectAlreadyRolled,
                  EffectRollStage.ready ||
                  EffectRollStage.awaited ||
                  null => l10n.effectNeedsCast,
                },
            ],
            stillWorks: canRollEffect,
          ),
          icon: isHealing ? Icons.favorite : Icons.heart_broken,
          color: isHealing ? AppColors.health : AppColors.damageRoll,
          looksDisabled: !casting.isEffectReady(spell),
          onPressed: canRollEffect ? () => casting.onRollEffect(spell) : null,
        )
      else if (keepsRollRoom)
        const SizedBox.square(dimension: _iconButtonSize),
    ];

    return style == SpellCastButtonStyle.labelled
        ? Wrap(spacing: 8, runSpacing: 8, children: buttons)
        : Row(
            mainAxisSize: MainAxisSize.min,
            // The damage stands beside the cast, not beside the targets.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: buttons,
          );
  }

  // Goes to the battle map, where the caster picks the area of the spell or its
  // targets and casts it. Null when there is nothing to pick or nowhere to do it.
  Widget? _areaButton(AppLocalizations l10n) {
    final onPickArea = this.onPickArea;
    final area = spell.area;
    if (onPickArea == null ||
        area == null ||
        !spell.isPickedOnMap ||
        casting.isPickedInGrimoire(spell)) {
      return null;
    }

    AreaPickTerms termsOf(int targets) {
      final now = (casting.latest?.call() ?? casting).withTargets(
        spell,
        max(1, targets),
      );
      return (
        cost: now.costOf(spell),
        isBlocked: now.blockOf(spell) != null,
        isLate:
            now.isActionUsed(spell) ||
            spellRestrictionOf(l10n, now, spell) != null,
        note: spellCastNote(l10n, now, spell),
      );
    }

    // With one target, whatever step the sheet has for it.
    final first = casting.withTargets(spell, 1);
    final isBlocked = first.blockOf(spell) != null;
    final isLate =
        casting.isActionUsed(spell) ||
        spellRestrictionOf(l10n, casting, spell) != null;
    final isInGrimoire = style == SpellCastButtonStyle.labelled;
    final caption = area is PickedTargets
        ? l10n.areaPickTargetsButton
        : l10n.areaPickButton;

    return Builder(
      builder: (context) => _button(
        key: isInGrimoire
            ? '$keyPrefix-cast-${spell.id}'
            : '$keyPrefix-pick-area-${spell.id}',
        label:
            '${l10n.spellCast} (${l10n.actionManaCost(first.costOf(spell))})',
        caption: caption,
        tooltip: actionTooltip(
          l10n,
          l10n.areaPickTooltip(first.costOf(spell)),
          reasons: [?spellCastNote(l10n, first, spell)],
          stillWorks: !isBlocked,
        ),
        icon: isInGrimoire
            ? Icons.auto_fix_high
            : area is PickedTargets
            ? Icons.group_add
            : Icons.my_location,
        color: AppColors.mana,
        looksDisabled: isLate,
        onPressed: isBlocked
            ? null
            : () => onPickArea(
                AreaPickRequest(
                  spellName: getSpellName(
                    spell,
                    Localizations.localeOf(context).languageCode,
                  ),
                  area: area,
                  reach: spell.reach,
                  maxTargets: () =>
                      (casting.latest?.call() ?? casting).maxTargetsOf(spell),
                  canPickSelf: spell.canTargetSelf,
                  termsOf: termsOf,
                  onCast: (targets, {mainTargetId, place}) => casting.onCast(
                    spell,
                    secondaries: targets,
                    mainTargetId: mainTargetId,
                    place: place,
                  ),
                ),
              ),
      ),
    );
  }

  // Casts the spell on the caster, whoever the target on the map is. The table of
  // the spells has no room for it.
  //
  // TODO: Let the caster be picked as the target of the cast like anyone else,
  // by a tap on their own token on the map and in the grimoire, and remove this
  // button. BattleMapTarget.reachOf calls the own cell too close now: it should
  // be in reach of the spells with Spell.canTargetSelf only. A mage without a
  // token needs a way to pick themselves too.
  Widget? _selfButton(AppLocalizations l10n, {required bool isLate}) {
    final self = casting.selfTarget;
    if (!spell.canTargetSelf ||
        self == null ||
        style == SpellCastButtonStyle.icon) {
      return null;
    }

    final cost = casting.costOf(spell);
    final isBlocked = casting.blockOf(spell) != null;

    return _button(
      key: '$keyPrefix-cast-self-${spell.id}',
      label: '${l10n.spellCastOnSelf} (${l10n.actionManaCost(cost)})',
      caption: l10n.spellCastOnSelf,
      tooltip: actionTooltip(
        l10n,
        l10n.spellCastOnSelfTooltip(cost),
        reasons: [?spellCastNote(l10n, casting, spell)],
        stillWorks: !isBlocked,
      ),
      icon: Icons.self_improvement,
      color: AppColors.mana,
      looksDisabled: isLate,
      onPressed: isBlocked ? null : () => casting.onCast(spell, target: self),
    );
  }

  // Starts or ends the picking of the secondary targets on the map, see
  // SecondaryTargetPicking. Each one picked raises the power step, which pays
  // for it.
  Widget? _pickButton(AppLocalizations l10n) {
    final secondary = spell.secondaryTargets;
    final picking = this.picking;
    if (secondary == null || picking == null || target == null) return null;

    final pickerId = '$keyPrefix-${spell.id}';
    final isPicking = picking.pickerId == pickerId;
    final max = casting.maxAffordableStep(spell);

    return _button(
      key: '$keyPrefix-pick-secondary-${spell.id}',
      label: l10n.spellSecondaryTargets(secondaryTargets.length),
      caption: l10n.spellSecondaryTargets(secondaryTargets.length),
      tooltip: isPicking
          ? l10n.spellPickSecondaryDone
          : l10n.spellPickSecondaryTooltip(max, secondary.meters),
      icon: isPicking ? Icons.check : Icons.call_split,
      color: AppColors.mapActive,
      looksDisabled: false,
      onPressed: isPicking
          ? picking.stop
          : () => picking.start(
              pickerId,
              meters: secondary.meters,
              max: max,
              onCount: (count) => casting.onStepChanged(spell, count),
            ),
    );
  }

  Widget _button({
    required String key,
    required String label,
    required String caption,
    required String tooltip,
    required IconData icon,
    required Color color,
    required bool looksDisabled,
    required VoidCallback? onPressed,
  }) {
    if (style == SpellCastButtonStyle.captioned) {
      return CaptionedIconButton(
        key: ValueKey(key),
        icon: icon,
        caption: caption,
        tooltip: tooltip,
        color: color,
        looksDisabled: looksDisabled,
        onPressed: onPressed,
      );
    }

    final shownColor = onPressed == null || looksDisabled
        ? AppColors.disabled
        : color;

    if (style == SpellCastButtonStyle.labelled) {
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
