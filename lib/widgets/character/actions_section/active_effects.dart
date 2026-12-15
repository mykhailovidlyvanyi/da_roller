//lib/widgets/character/actions_section/active_effects.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/action/action_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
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
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// The effects of actions and the spells that still last, a chip each: what it
// changes and until when. The cross ends it early. A spell whose round is over
// asks for its upkeep.
class ActiveEffects extends StatelessWidget {
  final List<ActiveEffect> effects;
  final List<SpellInEffect> spells;
  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onChanged;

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
            name: getActionName(active.effect.kind.actionId, languageCode),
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
    final bonus = effects.fold(
      roll.totalModifier,
      (sum, active) => sum + active.modifiers.tests,
    );

    return _textButton(
      key: 'stand-firm-${test.focusId}',
      label:
          '${getCharacterFocusName(test.focusId, languageCode)} '
          '${formatSignedModifier(bonus)}',
      tooltip: l10n.actionRollTest,
      onPressed: () => onRoll(roll),
    );
  }

  Widget _spellChip(
    SpellInEffect inEffect,
    AppLocalizations l10n,
    String languageCode,
  ) {
    final (:active, :spell, modifiers: _, :hasChoiceOfTarget) = inEffect;
    final needsUpkeep = active.needsUpkeep;

    return _chip(
      key: 'spell-effect-chip-${spell.id}',
      name: getSpellName(spell, languageCode),
      details: _spellDetails(inEffect, l10n),
      isWorking: !needsUpkeep,
      color: needsUpkeep ? AppColors.warning : AppColors.mana,
      removeKey: 'end-spell-${spell.id}',
      removeTooltip: l10n.removeEffect,
      onRemove: () => _change(() => combat.removeSpell(active)),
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
        if (needsUpkeep)
          _textButton(
            key: 'extend-spell-${spell.id}',
            label: l10n.spellExtend(active.upkeep!),
            tooltip: active.upkeep! > combat.availableMana
                ? l10n.actionBlockNotEnoughMana
                : null,
            onPressed: active.upkeep! > combat.availableMana
                ? null
                : () => _change(() => combat.extendSpell(active)),
          ),
      ],
    );
  }

  Widget _chip({
    required String key,
    required String name,
    required List<String> details,
    required bool isWorking,
    required Color color,
    required String removeKey,
    required String removeTooltip,
    required VoidCallback onRemove,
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
                      for (final text in details) TextSpan(text: ' · $text'),
                    ],
                  ),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                ...actions,
              ],
            ),
          ),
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
    String? tooltip,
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

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }

  List<String> _spellDetails(SpellInEffect inEffect, AppLocalizations l10n) {
    final (:active, :spell, :modifiers, hasChoiceOfTarget: _) = inEffect;
    final rounds = active.roundsLeft;
    final amount = spell.amountAt(active.step);

    return [
      if (modifiers.shieldDefence case final defence?)
        l10n.effectShieldDefence(defence),
      if (modifiers.defence != 0)
        l10n.effectDefence(formatSignedModifier(modifiers.defence)),
      if (modifiers.armor != 0)
        l10n.effectArmor(formatSignedModifier(modifiers.armor)),
      if (modifiers.speed != 0)
        l10n.effectSpeed(formatSignedModifier(modifiers.speed)),
      if (modifiers.attack != 0)
        l10n.effectAttack(formatSignedModifier(modifiers.attack)),
      if (modifiers.meleeDamage != 0)
        l10n.effectMeleeDamage(formatSignedModifier(modifiers.meleeDamage)),
      if (modifiers.meleeDamageDice != 0)
        l10n.effectMeleeDamage('+${modifiers.meleeDamageDice}d6'),
      if (modifiers.primalDamage != 0)
        l10n.effectPrimalDamage(formatSignedModifier(modifiers.primalDamage)),
      if (modifiers.spellpower != 0)
        l10n.effectSpellpower(formatSignedModifier(modifiers.spellpower)),
      if (modifiers.castingCost != 0)
        l10n.effectCastingCost(formatSignedModifier(modifiers.castingCost)),
      if (active.needsUpkeep)
        l10n.spellNeedsUpkeep
      else if (rounds != null)
        l10n.spellRoundsLeft(rounds)
      else if (active.endsWithEncounter)
        l10n.effectEncounter
      else
        switch (spell.scaling?.unit) {
          SpellScalingUnit.minute when amount != null && amount > 0 =>
            l10n.spellMinutes(amount),
          SpellScalingUnit.hour when amount != null && amount > 0 =>
            l10n.spellHours(amount),
          _ => l10n.effectUntilRemoved,
        },
    ];
  }

  List<String> _effectDetails(ActiveEffect active, AppLocalizations l10n) {
    final modifiers = active.modifiers;

    return [
      if (!active.isWorking) l10n.actionBlockWrongWeapons,
      if (modifiers.defence != 0)
        l10n.effectDefence(formatSignedModifier(modifiers.defence)),
      if (modifiers.meleeDefence != 0)
        l10n.effectMeleeDefence(formatSignedModifier(modifiers.meleeDefence)),
      if (modifiers.attack != 0)
        l10n.effectAttack(formatSignedModifier(modifiers.attack)),
      if (modifiers.tests != 0)
        l10n.effectTests(formatSignedModifier(modifiers.tests)),
      switch (active.effect.kind.duration) {
        EffectDuration.nextAction => l10n.effectNextAction,
        EffectDuration.round => l10n.effectRound,
        EffectDuration.nextTurn => l10n.effectNextTurn,
        EffectDuration.encounter => l10n.effectEncounter,
      },
    ];
  }
}
