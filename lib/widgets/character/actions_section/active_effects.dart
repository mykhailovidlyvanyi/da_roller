//lib/widgets/character/actions_section/active_effects.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/action_roll_service.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// A detail of a chip. [change] is above 0 for a bonus, below 0 for a penalty
// and 0 for what is neither, such as the duration.
typedef _EffectDetail = ({String text, int change});

// The effects of actions and the spells that still last, a chip each: what it
// changes and until when. The cross ends it early. A spell whose round is over
// asks for its upkeep.
class ActiveEffects extends StatelessWidget {
  final List<ActiveEffect> effects;
  final List<SpellInEffect> spells;
  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onChanged;

  // What ends a spell of somebody else, see CharacterController.endSpell.
  final VoidCallback? Function(TokenEffect effect)? endSpell;

  // The tries to break free of a spell, see spellEscapeButtons.
  final List<SpellEscapeButton> Function(TokenEffect effect)? escapesOf;

  // Pays the upkeep of a spell that others may stop.
  final SpellCaster? caster;

  // Attributes as rolls use them, for the tests of Stand Firm.
  final List<CharacterAttribute> attributes;
  final ValueChanged<DiceRoll> onRoll;

  // The tests to hold your ground, of which the player picks one.
  static const List<ActionTest> _standFirmTests = [
    ActionTest('strength_might'),
    ActionTest('dexterity_acrobatics'),
  ];

  const ActiveEffects({
    super.key,
    required this.effects,
    required this.spells,
    required this.combat,
    required this.onChanged,
    this.endSpell,
    this.escapesOf,
    this.caster,
    required this.attributes,
    required this.onRoll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final active in effects)
          _chip(
            key: 'effect-${active.effect.kind.name}',
            name: getCombatEffectName(active.effect.kind, languageCode),
            details: _effectDetails(active, l10n),
            isWorking: active.isWorking,
            color: AppColors.selected,
            removeKey: 'remove-effect-${active.effect.kind.name}',
            removeTooltip: l10n.removeEffect,
            onRemove: () =>
                _change(() => combat.removeEffect(active.effect.kind)),
            actions: [
              if (active.effect.kind == CombatEffectKind.standFirm)
                for (final test in _standFirmTests)
                  _testButton(test, l10n, languageCode),
            ],
          ),
        for (final inEffect in spells) _spellChip(inEffect, l10n, languageCode),
      ],
    );
  }

  void _change(VoidCallback change) {
    change();
    onChanged(combat);
  }

  // The focus with everything the roll will add, the effects included.
  Widget _testButton(
    ActionTest test,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final roll = ActionRollService.testRoll(
      test: test,
      attributes: attributes,
      attributeLabel: l10n.attribute,
      focusLabel: l10n.focus,
    );
    final bonus =
        effects.fold(
          roll.totalModifier,
          (sum, active) => sum + active.modifiers.tests,
        ) +
        spells.total((m) => m.tests);

    return _textButton(
      key: 'stand-firm-${test.focusId}',
      label:
          '${getCharacterFocusName(test.focusId, languageCode)} '
          '${formatSignedModifier(bonus)}',
      tooltip: l10n.actionRollTest,
      onPressed: () => onRoll(roll),
    );
  }

  // TODO: Give the chips of two casts of one spell different keys. An attack spell
  // cast again does not replace the first one, see ActiveSpellService.start, so
  // two Hallucinations in effect fail with "Duplicate keys found" and most of the
  // sheet turns into the red error screen of a debug build.
  //
  // TODO: Tell the zones of one spell apart, as two Entropic Clouds of a mage look the
  // same here: light up the one on the map whose chip is under the mouse, or number them.
  Widget _spellChip(
    SpellInEffect inEffect,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final (:active, :spell, modifiers: _, :hasChoiceOfTarget, :onToken) =
        inEffect;
    if (active == null) return _tokenChip(spell, inEffect, l10n, languageCode);

    final needsUpkeep = active.needsUpkeep;
    // Several casts of one spell may last on the battle map at once.
    final key = active.isOnMap ? '${spell.id}-${active.castId}' : spell.id;

    return _chip(
      key: 'spell-effect-chip-$key',
      name: getSpellName(spell, languageCode),
      details: _spellDetails(inEffect, l10n),
      isWorking: !needsUpkeep && !(onToken?.isOverruled ?? false),
      color: needsUpkeep ? AppColors.warning : AppColors.mana,
      removeKey: 'end-spell-$key',
      removeTooltip: l10n.removeEffect,
      onRemove: () => _change(() => combat.endSpell(active)),
      actions: [
        if (hasChoiceOfTarget)
          _textButton(
            key: 'spell-target-${spell.id}',
            label: active.onSelf ? l10n.spellOnSelf : l10n.spellOnOther,
            tooltip: l10n.spellTargetTooltip,
            onPressed: () => _change(
              () => combat.setSpellOnSelf(active, onSelf: !active.onSelf),
            ),
          ),
        if (onToken != null) ..._escapes(onToken),
        if (needsUpkeep)
          _textButton(
            key: 'extend-spell-$key',
            label: l10n.spellExtend(active.upkeep!),
            tooltip: active.upkeep! > combat.availableMana
                ? '${l10n.spellExtendTooltip}\n'
                      '${l10n.actionBlockNotEnoughMana}'
                : l10n.spellExtendTooltip,
            onPressed:
                active.upkeep! > combat.availableMana ||
                    (caster?.isUpkeepHeld(active) ?? false)
                ? null
                : () {
                    if (caster?.holdUpkeep(active) ?? false) return;
                    _change(() => combat.extendSpell(active));
                  },
          ),
      ],
    );
  }

  // A spell somebody else keeps on the character.
  Widget _tokenChip(
    Spell spell,
    SpellInEffect inEffect,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final onToken = inEffect.onToken!;
    final key = '${spell.id}-${onToken.effect.castId}';

    return _chip(
      key: 'spell-effect-chip-$key',
      name: getSpellName(spell, languageCode),
      details: _spellDetails(inEffect, l10n),
      isWorking: onToken.isWorking,
      color: AppColors.mana,
      removeKey: 'end-spell-$key',
      removeTooltip: l10n.removeEffect,
      onRemove: onToken.isFromZone ? null : endSpell?.call(onToken),
      actions: _escapes(onToken),
    );
  }

  List<Widget> _escapes(TokenEffect onToken) => [
    for (final (:key, :label, :tooltip, :onPressed)
        in escapesOf?.call(onToken) ?? const <SpellEscapeButton>[])
      _textButton(
        key: 'escape-$key',
        label: label,
        tooltip: tooltip,
        onPressed: onPressed,
      ),
  ];

  Widget _chip({
    required String key,
    required String name,
    required List<_EffectDetail> details,
    required bool isWorking,
    required Color color,
    required String removeKey,
    required String removeTooltip,
    // Without it the chip has no cross.
    required VoidCallback? onRemove,
    List<Widget> actions = const [],
  }) {
    return Container(
      key: ValueKey(key),
      padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWorking || color == AppColors.warning
              ? color
              : AppColors.disabled,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: name,
                        style: TextStyle(
                          color: isWorking
                              ? AppColors.foreground
                              : AppColors.faint,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      for (final (:text, :change) in details) ...[
                        const TextSpan(text: ' · '),
                        TextSpan(
                          text: text,
                          style: change == 0
                              ? null
                              : TextStyle(color: AppColors.ofChange(change)),
                        ),
                      ],
                    ],
                  ),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                ...actions,
              ],
            ),
          ),
          if (onRemove == null)
            const SizedBox(width: 12, height: 32)
          else
            IconButton(
              key: ValueKey(removeKey),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              tooltip: removeTooltip,
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 15, color: AppColors.muted),
            ),
        ],
      ),
    );
  }

  Widget _textButton({
    required String key,
    required String label,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    final button = TextButton(
      key: ValueKey(key),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.action,
        disabledForegroundColor: AppColors.disabled,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );

    return Tooltip(message: tooltip, child: button);
  }

  // A detail with [value] in it, or nothing for 0.
  static List<_EffectDetail> _changeDetail(
    int value,
    String Function(String bonus) text,
  ) => [
    if (value != 0) (text: text(formatSignedModifier(value)), change: value),
  ];

  List<_EffectDetail> _spellDetails(
    SpellInEffect inEffect,
    AppLocalizations l10n,
  ) {
    final (:active, :spell, :modifiers, hasChoiceOfTarget: _, :onToken) =
        inEffect;
    final amount = spell.amountAt(active?.step ?? onToken?.effect.step ?? 0);
    // Nobody counts rounds out of a fight.
    final rounds = active == null
        ? onToken?.roundsLeft
        : active.isOfMinutes && !combat.isInEncounter
        ? null
        : active.roundsLeft;
    final endsWithEncounter =
        active?.endsWithEncounter ??
        onToken?.effect.span == SpellEffectSpan.encounter;
    final castingCost = modifiers.castingCost;

    final duration = active?.needsUpkeep ?? false
        ? l10n.spellNeedsUpkeep
        : active == null && (onToken?.needsUpkeep ?? false)
        ? l10n.effectAwaitsUpkeep
        : rounds != null
        ? l10n.spellRoundsLeft(rounds)
        : endsWithEncounter
        ? l10n.effectEncounter
        : onToken?.effect.span == SpellEffectSpan.targetTurn
        ? l10n.effectNextTurn
        : switch (spell.scaling?.unit) {
            SpellScalingUnit.minute when amount != null && amount > 0 =>
              l10n.spellMinutes(amount),
            SpellScalingUnit.hour when amount != null && amount > 0 =>
              l10n.spellHours(amount),
            _ => l10n.effectUntilRemoved,
          };

    return [
      if (onToken?.isOverruled ?? false)
        (text: l10n.effectOverruled, change: 0),
      if (modifiers.shieldDefence case final defence?)
        (text: l10n.effectShieldDefence(defence), change: 1),
      ..._changeDetail(modifiers.defence, l10n.effectDefence),
      ..._changeDetail(modifiers.rangedDefence, l10n.effectRangedDefence),
      ..._changeDetail(modifiers.armor, l10n.effectArmor),
      ..._changeDetail(modifiers.speed, l10n.effectSpeed),
      for (final MapEntry(key: attribute, :value)
          in modifiers.attributes.entries)
        ..._changeDetail(
          value,
          (bonus) => l10n.effectAttribute(bonus, attribute),
        ),
      ..._changeDetail(modifiers.tests, l10n.effectTests),
      ..._changeDetail(
        modifiers.testsAgainstSpellpower,
        l10n.effectTestsAgainstSpellpower,
      ),
      ..._changeDetail(modifiers.willpowerTests, l10n.effectWillpowerTests),
      ..._changeDetail(modifiers.attack, l10n.effectAttack),
      ..._changeDetail(modifiers.meleeAttack, l10n.effectMeleeAttack),
      ..._changeDetail(modifiers.rangedAttack, l10n.effectRangedAttack),
      ..._changeDetail(modifiers.spellcasting, l10n.effectSpellcasting),
      ..._changeDetail(modifiers.damage, l10n.effectDamage),
      ..._changeDetail(modifiers.meleeDamage, l10n.effectMeleeDamage),
      ..._changeDetail(
        modifiers.penetratingMeleeDamage,
        l10n.effectPenetratingMeleeDamage,
      ),
      if (modifiers.meleeDamageDice != 0)
        (
          text: l10n.effectMeleeDamage('+${modifiers.meleeDamageDice}d6'),
          change: 1,
        ),
      ..._changeDetail(modifiers.primalDamage, l10n.effectPrimalDamage),
      ..._changeDetail(modifiers.spellpower, l10n.effectSpellpower),
      ..._changeDetail(modifiers.stuntPoints, l10n.effectStuntPoints),
      if (modifiers.pierceArmorDiscount != 0)
        (
          text: l10n.effectPierceArmor(modifiers.pierceArmorDiscount),
          change: 1,
        ),
      if (modifiers.lightningAttackCost case final cost?)
        (text: l10n.effectLightningAttack(cost), change: 1),
      if (modifiers.setDefence case final defence?)
        (text: l10n.effectShieldDefence(defence), change: -1),
      if (modifiers.losesDexterityToDefence)
        (text: l10n.effectNoDexterityInDefence, change: -1),
      if (modifiers.setSpeed case final speed?)
        (text: l10n.effectSetSpeed(speed), change: -1),
      if (modifiers.losesDexterityToSpeed)
        (text: l10n.effectNoDexterityInSpeed, change: -1),
      if (modifiers.speedCutPercent != 0)
        (text: l10n.effectSpeedCut(modifiers.speedCutPercent), change: -1),
      if (modifiers.blocksHealing) (text: l10n.effectNoHealing, change: -1),
      if (modifiers.blocksCasting) (text: l10n.effectNoCasting, change: -1),
      if (modifiers.blocksStuntPoints)
        (text: l10n.effectNoStuntPoints, change: -1),
      // They help the others.
      for (final (value, text) in [
        (modifiers.attackAgainst, l10n.effectAttackAgainst),
        (modifiers.damageAgainst, l10n.effectDamageAgainst),
        (modifiers.stuntPointsAgainst, l10n.effectStuntPointsAgainst),
      ])
        if (value != 0)
          (text: text(formatSignedModifier(value)), change: -value),
      if (modifiers.isImmuneToDamage)
        (text: l10n.effectImmuneToDamage, change: 1),
      ...switch (modifiers.restriction) {
        SpellRestriction.none => const [],
        SpellRestriction.noRun => [(text: l10n.effectNoRun, change: -1)],
        SpellRestriction.noMajorAction => [
          (text: l10n.effectNoMajorAction, change: -1),
        ],
        SpellRestriction.noMove => [(text: l10n.effectNoMove, change: -1)],
        SpellRestriction.noMoveOrAttack => [
          (text: l10n.effectNoMoveOrAttack, change: -1),
        ],
        SpellRestriction.noActions => [
          (text: l10n.effectNoActions, change: -1),
        ],
      },
      // Spells that cost more are a penalty.
      if (castingCost != 0)
        (
          text: l10n.effectCastingCost(formatSignedModifier(castingCost)),
          change: -castingCost,
        ),
      if (active == null)
        if (onToken?.casterName case final name?)
          (text: l10n.effectCastBy(name), change: 0),
      (text: duration, change: 0),
    ];
  }

  List<_EffectDetail> _effectDetails(
    ActiveEffect active,
    AppLocalizations l10n,
  ) {
    final modifiers = active.modifiers;

    return [
      if (!active.isWorking) (text: l10n.actionBlockWrongWeapons, change: 0),
      ..._changeDetail(modifiers.defence, l10n.effectDefence),
      ..._changeDetail(modifiers.meleeDefence, l10n.effectMeleeDefence),
      ..._changeDetail(modifiers.attack, l10n.effectAttack),
      ..._changeDetail(modifiers.tests, l10n.effectTests),
      (text: effectDurationText(l10n, active.effect.kind.duration), change: 0),
    ];
  }
}
