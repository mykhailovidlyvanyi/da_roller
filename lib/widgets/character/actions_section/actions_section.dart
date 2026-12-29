//lib/widgets/character/actions_section/actions_section.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/l10n/action/action_translations.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/equipment/equipment_name_translations.dart';
import 'package:da_roller/data/l10n/equipment/weapon_description_translations.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_description_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/turn_attacks.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/roll_effect.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/services/action_roll_service.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/attack_roll_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/damage_roll_service.dart';
import 'package:da_roller/services/expert_strike_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/widgets/character/actions_section/active_effects.dart';
import 'package:da_roller/widgets/character/actions_section/guard_up_button.dart';
import 'package:da_roller/widgets/character/common/captioned_icon_button.dart';
import 'package:da_roller/widgets/character/common/fold_toggle.dart';
import 'package:da_roller/widgets/character/common/roll_numbers.dart';
import 'package:da_roller/widgets/character/spells/spell_cast_buttons.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';
import 'package:da_roller/widgets/character/spells/spell_numbers.dart';
import 'package:da_roller/widgets/character/spells/spell_power_stepper.dart';
import 'package:da_roller/widgets/character/weapons/expert_strike_picker.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

// Takes an action: with the roll it makes and the effect it leaves. Returns
// the result of the roll, or null when nothing was rolled. [manaCost] is spent
// only on a roll that was made.
typedef PerformAction = Future<DiceRollResult?> Function(
  GameAction action, {
  DiceRoll? roll,
  CombatEffect? effect,
  int manaCost,
});

// The token the hero acts against on the battle map, as the rolls against it
// name it, how far it is and whether an action reaches it, null for one made
// on no one. See BattleMapTarget.
// A spell may go on from it to [secondaries], each [fromTarget] metres away
// from it, picked with [picking], see BattleMapTarget.
typedef ActionTarget = ({
  RollTarget token,
  int meters,
  TargetReach? Function(GameAction action) reachOf,
  List<({RollTarget token, int fromTarget})> secondaries,
  SecondaryTargetPicking? picking,
});

// Everything the hero can do on their turn, in three lists by what it costs. A
// tap on an action shows its description, the buttons roll it or take it.
//
// The buttons above the lists follow the turn: they give the actions back and
// end the effects whose time is over. A list whose action is used is marked and
// its buttons are grey, but they still work, as the GM may allow more. So are
// the damage buttons until the attack is rolled and after its damage is. The tooltip of a grey button
// tells why.
//
// A minor action whose effect still lasts is grey too: taken again it gives
// nothing more. One that does not reach the target cannot be taken at all.
class ActionsSection extends StatefulWidget {
  final List<GameAction> actions;

  // How the spells among the actions are cast, the same as in the grimoire.
  final SpellCasting casting;

  // Null without spells. The grimoire also has those cast for longer than an
  // action, which are not among the actions.
  final VoidCallback? onOpenGrimoire;

  // Attributes as rolls use them, the armour penalty included.
  final List<CharacterAttribute> attributes;

  final CharacterCombat combat;
  final ValueChanged<CharacterCombat> onCombatChanged;

  // See CharacterController.endSpell.
  final VoidCallback? Function(TokenEffect effect)? endSpell;

  // The tries to break free of a spell, see spellEscapeButtons.
  final List<SpellEscapeButton> Function(TokenEffect effect)? escapesOf;
  final SpellCaster? caster;

  // What talents and class powers always add to the rolls of a weapon.
  final List<RollEffect> Function(Weapon weapon) attackBonusesOf;
  final List<RollEffect> Function(Weapon weapon) damageBonusesOf;

  final List<ActiveEffect> activeEffects;
  final List<SpellInEffect> spellsInEffect;

  // The trade of Expert Strike. Null without the power.
  final int? expertStrike;
  final ValueChanged<int>? onExpertStrikeChanged;

  // Rolls the damage or healing of an action already taken.
  final ValueChanged<DiceRoll> onRoll;

  final PerformAction onPerform;

  // What the actions and spells in effect add to a roll. They are added once
  // it is made, so the rolls given to [onRoll] and [onPerform] have none.
  final List<RollEffect> Function(DiceRoll roll) effectsOn;

  // Rolls the damage of an attack. [onRoll] when null.
  final void Function(GameAction action, DiceRoll roll)? onRollDamage;

  // The attacks rolled this turn, by [attackKey].
  final TurnAttacks? attacks;

  // See CharacterController.isTargetHere.
  final IsTargetHere? isTargetHere;

  // The buttons above the lists, see TurnControls.
  final Widget turnControls;

  // Shows only the list of this cost, without the buttons and the effects
  // above, the same as on the sheet. The battle map raises it in a panel.
  final ActionCost? only;

  // Called with the action whose reach the battle map shows, or null: the
  // last one whose description was opened while any is open, otherwise the
  // one under the mouse. The mouse changes nothing while one is open.
  final ValueChanged<GameAction?>? onHighlight;

  // The token the hero acts against on the battle map. Null when none is.
  // The rolls of the actions that reach it are made against it.
  final ActionTarget? target;

  // See SpellCastButtons.onPickArea.
  final AreaPickStarter? onPickArea;

  // Changes when a turn or an encounter starts or ends: what was rolled
  // before no longer counts.
  final int turnNumber;

  const ActionsSection({
    super.key,
    required this.actions,
    required this.casting,
    required this.onOpenGrimoire,
    required this.attributes,
    required this.combat,
    required this.onCombatChanged,
    this.endSpell,
    this.escapesOf,
    this.caster,
    required this.attackBonusesOf,
    required this.damageBonusesOf,
    required this.activeEffects,
    required this.spellsInEffect,
    this.expertStrike,
    this.onExpertStrikeChanged,
    required this.onRoll,
    required this.onPerform,
    required this.effectsOn,
    required this.turnControls,
    required this.turnNumber,
    this.onRollDamage,
    this.attacks,
    this.isTargetHere,
    this.only,
    this.onHighlight,
    this.target,
    this.onPickArea,
  });

  // The same action can be made with another weapon after the sets in the
  // hands change over.
  static String attackKey(GameAction action) =>
      '${action.id}-${action.attack?.weapon.id}';

  // The rounded corners of the frame of a list.
  static const listRadius = BorderRadius.all(Radius.circular(8));

  // The title of the list of [cost].
  static String titleOf(AppLocalizations l10n, ActionCost cost) =>
      switch (cost) {
        ActionCost.major => l10n.majorActions,
        ActionCost.minor => l10n.minorActions,
        ActionCost.free => l10n.freeActions,
      };

  @override
  State<ActionsSection> createState() => _ActionsSectionState();
}

class _ActionsSectionState extends State<ActionsSection> {
  // Narrower than this, the lists go one under another.
  static const double _columnsMinWidth = 840;
  static const double _gap = 12;

  // Keys of the actions whose description is shown, see [_openedKey], in the
  // order they were opened.
  final Set<String> _opened = {};

  // The key of the action under the mouse.
  String? _hoveredKey;

  bool _showsSpells = false;

  // What the last Heal of the turn gives an ally, or null when it failed.
  ({int dragonDie, int multiplier, int cunning, int total})? _healing;

  @override
  void didUpdateWidget(covariant ActionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turnNumber != widget.turnNumber) _healing = null;

    // The actions may have changed, such as the metres left of a Move. Not
    // now: the map listens and is being built too.
    if (widget.onHighlight != null &&
        (_opened.isNotEmpty || _hoveredKey != null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reportHighlight();
      });
    }
  }

  SpellCasting get _casting => widget.casting;

  ActionBlock? _blockOf(GameAction action) => switch (action.spell) {
    final spell? => _casting.blockOf(spell),
    null => action.block,
  };

  String get _languageCode => Localizations.localeOf(context).languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (widget.only case final cost?) {
      return _buildList(cost, ActionsSection.titleOf(l10n, cost));
    }

    final lists = [
      for (final cost in ActionCost.values)
        _buildList(cost, ActionsSection.titleOf(l10n, cost)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        widget.turnControls,
        if (widget.activeEffects.isNotEmpty || widget.spellsInEffect.isNotEmpty)
          ActiveEffects(
            effects: widget.activeEffects,
            spells: widget.spellsInEffect,
            combat: widget.combat,
            onChanged: widget.onCombatChanged,
            endSpell: widget.endSpell,
            escapesOf: widget.escapesOf,
            caster: widget.caster,
            attributes: widget.attributes,
            onRoll: widget.onRoll,
          ),
        if (widget.expertStrike case final value?)
          ExpertStrikePicker(
            value: value,
            onChanged: widget.onExpertStrikeChanged ?? (_) {},
          ),
        _buildLists(lists),
      ],
    );
  }

  Widget _buildLists(List<Widget> lists) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _columnsMinWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: lists,
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [for (final list in lists) Expanded(child: list)],
        );
      },
    );
  }

  Widget _buildList(ActionCost cost, String title) {
    final l10n = context.l10n;
    final actions = widget.actions.where((action) => action.cost == cost);
    final spells = actions.where((action) => action.spell != null);
    final isUsed = _isUsed(cost);

    return Container(
      key: ValueKey('actions-${cost.name}'),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: ActionsSection.listRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              spacing: 8,
              children: [
                Text(title.toUpperCase(), style: _headerStyle),
                if (isUsed)
                  Flexible(
                    child: Text(
                      l10n.actionUsed,
                      key: ValueKey('actions-used-${cost.name}'),
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (actions.isEmpty)
            _divided(
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.noFreeActions,
                  style: const TextStyle(color: AppColors.faint, fontSize: 12),
                ),
              ),
            ),
          for (final action in actions)
            if (action.spell == null) _hoverable(action),
          if (spells.isEmpty &&
              cost == ActionCost.major &&
              widget.onOpenGrimoire != null)
            _divided(
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.spells.toUpperCase(),
                        style: _headerStyle,
                      ),
                    ),
                    _buildGrimoireButton(),
                  ],
                ),
              ),
            ),
          // A grimoire can be long, so it starts folded.
          if (spells.isNotEmpty) ...[
            _divided(
              InkWell(
                onTap: _toggleSpells,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l10n.spells.toUpperCase()} (${spells.length})',
                          style: _headerStyle,
                        ),
                      ),
                      _buildGrimoireButton(),
                      const SizedBox(width: 4),
                      FoldToggle(
                        key: const ValueKey('actions-spells'),
                        expanded: _showsSpells,
                        onPressed: _toggleSpells,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_showsSpells)
              for (final action in spells) _hoverable(action),
          ],
        ],
      ),
    );
  }

  static const TextStyle _headerStyle = TextStyle(
    color: AppColors.muted,
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  bool _isUsed(ActionCost cost) =>
      actionUsedNote(context.l10n, widget.combat, cost) != null;

  // Null while [action] can be taken this turn. The rest of a Move needs no
  // other action.
  String? _usedNote(GameAction action) =>
      action.movePart != null && widget.combat.hasHalfMoveLeft
      ? null
      : actionUsedNote(context.l10n, widget.combat, action.cost);

  // Too late by the rules: the major action of the turn is already taken. The
  // buttons still work, as the GM may allow it.
  bool _isTooLate(GameAction action) =>
      action.isBeforeMajorAction && widget.combat.majorActionsUsed > 0;

  // The target of [action]. A spell whose area or targets are picked on the map
  // apart has none.
  ActionTarget? _targetOf(GameAction action) =>
      action.spell?.isPickedOnMap ?? false ? null : widget.target;

  // Why [action] cannot be made on the target, or null when it can or is
  // made on no one.
  String? _targetNote(GameAction action) {
    final target = _targetOf(action);
    if (target == null) return null;

    final l10n = context.l10n;

    return switch (target.reachOf(action)) {
      TargetReach.tooFar => l10n.actionTargetTooFar(
        target.token.name,
        target.meters,
      ),
      TargetReach.tooClose => l10n.actionTargetTooClose(target.token.name),
      TargetReach.inReach || null => null,
    };
  }

  // Who the rolls of [action] are made against: the target, when the action
  // reaches it.
  RollTarget? _rollTargetOf(GameAction action) {
    final target = _targetOf(action);

    return target != null && target.reachOf(action) == TargetReach.inReach
        ? target.token
        : null;
  }

  // The secondary targets of [spell] that are still near enough to its first
  // target, when the action reaches that one.
  List<RollTarget> _secondaryTargetsOf(GameAction action, Spell spell) {
    final secondary = spell.secondaryTargets;
    final target = widget.target;
    if (secondary == null || target == null || _rollTargetOf(action) == null) {
      return const [];
    }

    return [
      for (final (:token, :fromTarget) in target.secondaries)
        if (fromTarget <= secondary.meters) token,
    ];
  }

  bool _canTake(GameAction action) =>
      !action.isBlocked && _targetNote(action) == null;

  // The same effect of a minor action still lasts. Guard Up counts with either
  // bonus, while Dual Weapon Style may switch to its other one.
  bool _isInEffect(GameAction action, CombatEffect effect) =>
      action.cost != ActionCost.major &&
      widget.combat.effects.any((active) => active.kind == effect.kind);

  void _toggleSpells() => setState(() => _showsSpells = !_showsSpells);

  Widget _buildGrimoireButton() {
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.openGrimoireTooltip,
      child: TextButton.icon(
        key: const ValueKey('actions-open-grimoire'),
        onPressed: widget.onOpenGrimoire,
        icon: const Icon(Icons.auto_stories_outlined, size: 18),
        label: Text(l10n.grimoire),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.action,
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
    );
  }

  Widget _divided(Widget child) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: child,
    );
  }

  // See [ActionsSection.onHighlight]. Looked up by key, so a changed action,
  // such as a Move after a walk, is shown as it is now.
  GameAction? get _highlighted {
    final key = _opened.isNotEmpty ? _opened.last : _hoveredKey;
    if (key == null) return null;

    return widget.actions.firstWhereOrNull(
      (action) =>
          _openedKey(action) == key &&
          (widget.only == null || action.cost == widget.only),
    );
  }

  void _reportHighlight() => widget.onHighlight?.call(_highlighted);

  Widget _hoverable(GameAction action) {
    if (widget.onHighlight == null) return _buildAction(action);

    final key = _openedKey(action);

    return MouseRegion(
      onEnter: (_) {
        _hoveredKey = key;
        _reportHighlight();
      },
      onExit: (_) {
        if (_hoveredKey == key) _hoveredKey = null;
        _reportHighlight();
      },
      child: _buildAction(action),
    );
  }

  Widget _buildAction(GameAction action) {
    final openedKey = _openedKey(action);
    final isOpened = _opened.contains(openedKey);
    final block = _blockOf(action);
    final spell = action.spell;
    final summary = _summary(action);
    final isTooLate = _isTooLate(action);
    final targetNote = _targetNote(action);
    final healing = action.test?.healingMultiplier == null ? null : _healing;

    // What takes half of a Move stands under it in the same block.
    final isInMove = action.movePart == MovePart.half;

    final content = Column(
      key: ValueKey('action-${action.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(
                    () => isOpened
                        ? _opened.remove(openedKey)
                        : _opened.add(openedKey),
                  );
                  _reportHighlight();
                },
                child: Padding(
                  padding: isInMove
                      ? const EdgeInsets.fromLTRB(28, 8, 4, 8)
                      : const EdgeInsets.fromLTRB(12, 10, 4, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _nameText(
                        action,
                        isAvailable:
                            block == null &&
                            !isTooLate &&
                            targetNote == null &&
                            (action.effects.isEmpty ||
                                !action.effects.every(
                                  (effect) => _isInEffect(action, effect),
                                )) &&
                            _restrictionNote(action) == null &&
                            _usedNote(action) == null,
                      ),
                      if (block == null)
                        ?_roomySummary(action, summary)
                      // A spell still shows the Mana it takes.
                      else if (spell != null) ...[
                        ?_summaryText(summary),
                        Text(_blockText(block), style: _warningStyle),
                      ]
                      // Without a summary the tooltip of the button tells it:
                      // a line of text here would move the rows below.
                      else if (summary.isNotEmpty ||
                          (block != ActionBlock.prone &&
                              block != ActionBlock.mounted))
                        // In place of the summary, whose room it keeps: the
                        // action is as high as when it is not blocked.
                        _inRoomOf(
                          _roomySummary(action, summary),
                          _weaponBlockText(action, block),
                        ),
                      if (block == null && targetNote != null)
                        Text(
                          targetNote,
                          key: ValueKey('action-target-${action.id}'),
                          style: _warningStyle,
                        ),
                      if (block == null && isTooLate)
                        Text(
                          context.l10n.actionBeforeMajor,
                          key: ValueKey('action-late-${action.id}'),
                          style: _warningStyle,
                        ),
                      if (healing != null) _healingText(healing),
                    ],
                  ),
                ),
              ),
            ),
            if (action.movePart != null)
              if (action.distance case final distance?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    context.l10n.actionDistance(distance),
                    key: ValueKey('action-distance-${action.id}'),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ),
            ..._buttons(action),
            const SizedBox(width: 4),
          ],
        ),
        // The targets picked on the map pay for the steps themselves.
        if (spell != null &&
            spell.scaling != null &&
            !(spell.isPaidPerTarget && widget.onPickArea != null))
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 12, 6),
            child: SpellPowerStepper(
              spell: spell,
              casting: _casting,
              keyPrefix: 'action',
              alignment: MainAxisAlignment.start,
            ),
          ),
        if (isOpened)
          Padding(
            padding: EdgeInsets.fromLTRB(isInMove ? 28 : 12, 0, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(_description(action), style: _descriptionStyle),
                if (action.attack case final attack?)
                  ..._attackDetails(action, attack),
                if (spell != null)
                  SpellNumberDetails(
                    key: ValueKey('action-spell-numbers-${spell.id}'),
                    spell: spell,
                    casting: _casting,
                    style: _descriptionStyle,
                  ),
              ],
            ),
          ),
      ],
    );

    return isInMove ? content : _divided(content);
  }

  // Its buttons tell both the bonus and the penalty.
  Widget _guardUpButton(GameAction action, CombatEffect effect) {
    final l10n = context.l10n;
    final reasons = _reasons(action, effect: effect);

    return GuardUpButton(
      key: ValueKey(_performKey(action, effect)),
      amount: effect.amount,
      tooltip: actionTooltip(
        l10n,
        '${l10n.effectDefence(formatSignedModifier(effect.amount))}, '
        '${l10n.effectTests(formatSignedModifier(-effect.amount))}',
        reasons: reasons,
        stillWorks: _canTake(action),
      ),
      looksDisabled: reasons.isNotEmpty,
      onPressed: !_canTake(action)
          ? null
          : () => widget.onPerform(action, effect: effect),
    );
  }

  String _performKey(GameAction action, CombatEffect? effect) =>
      effect == null || action.effects.length == 1
      ? 'action-perform-${action.id}'
      : 'action-perform-${action.id}-${effect.kind.name}-${effect.amount}';

  static const TextStyle _descriptionStyle = TextStyle(
    color: AppColors.secondary,
    fontSize: 12,
  );

  // What the rolls of an attack are made of, how far it reaches and what its
  // weapon is.
  List<Widget> _attackDetails(GameAction action, ActionAttack attack) {
    final l10n = context.l10n;
    final weapon = attack.weapon;
    final attackRoll = _attackRoll(action, attack);
    final damageRoll = _damageRoll(action, attack);
    final manualDamage = _manualDamage(action, attack);
    final weaponDetails = getWeaponDetails(
      catalogId: weapon.catalogId,
      details: weapon.details,
      languageCode: _languageCode,
    );

    return [
      Text.rich(
        TextSpan(
          children: [
            if (action.openingTest case final test?) ...[
              TextSpan(text: '${l10n.actionTestShort}: ${_testName(test)} '),
              modifierSpan(_testRoll(test), widget.effectsOn(_testRoll(test))),
              const TextSpan(text: '\n'),
            ],
            TextSpan(text: '${l10n.attack}: '),
            modifierSpan(attackRoll, widget.effectsOn(attackRoll)),
            ..._sources(attackRoll, AttackRollService.attributeName(weapon)),
            if (damageRoll != null) ...[
              TextSpan(text: '\n${l10n.damage}: '),
              damageSpan(damageRoll, widget.effectsOn(damageRoll)),
              ..._sources(damageRoll, DamageRollService.attributeName(weapon)),
            ],
            if (manualDamage != null)
              TextSpan(text: '\n${l10n.damage}: $manualDamage'),
            if (weapon is RangedWeapon)
              TextSpan(
                text:
                    '\n${l10n.rangeLabel}: '
                    '${l10n.actionRange(weapon.shortRange, weapon.longRange)}',
              ),
          ],
        ),
        key: ValueKey('action-modifiers-${action.id}'),
        style: _descriptionStyle,
      ),
      if (weaponDetails.isNotEmpty)
        Text(
          '${_weaponName(weapon)}: $weaponDetails',
          key: ValueKey('action-weapon-${action.id}'),
          style: _descriptionStyle,
        ),
    ];
  }

  List<InlineSpan> _sources(DiceRoll roll, String? attributeName) =>
      sourceSpans(
        rollSources(
          roll,
          widget.effectsOn(roll),
          attributeName: attributeName,
          languageCode: _languageCode,
        ),
      );

  static const TextStyle _warningStyle = TextStyle(
    color: AppColors.warning,
    fontSize: 11,
  );

  // Why the action is blocked, after the name of its weapon: there can be two
  // of the same kind. On one line, as the summary it replaces has room for.
  Widget _weaponBlockText(GameAction action, ActionBlock block) {
    final weapon = action.reloads ?? action.attack?.weapon;

    return Text.rich(
      TextSpan(
        children: [
          if (weapon != null)
            TextSpan(
              text: '${_weaponName(weapon)} · ',
              style: const TextStyle(color: AppColors.muted),
            ),
          TextSpan(text: _blockText(block)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: _warningStyle,
    );
  }

  // Drawing the bow and putting it away take turns in one place, and so do
  // mounting and dismounting, dropping prone and standing up. It is as high as
  // the longer of the two names needs.
  Widget _nameText(GameAction action, {required bool isAvailable}) {
    final style = TextStyle(
      color: isAvailable ? AppColors.foreground : AppColors.faint,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );
    final name = Text(_name(action), style: style);
    final otherId = switch (action) {
      GameAction(drawsBow: true) => 'put_bow_away',
      GameAction(drawsBow: false) => 'draw_bow',
      GameAction(mounts: true) => 'dismount',
      GameAction(mounts: false) => 'mount',
      GameAction(dropsProne: true) => 'stand_up',
      GameAction(dropsProne: false) => 'drop_prone',
      _ => null,
    };

    if (otherId == null) return name;

    return _inRoomOf(
      Text(getActionName(otherId, _languageCode), style: style),
      name,
    );
  }

  // [child] as high as [other] at least, which is not shown.
  Widget _inRoomOf(Widget? other, Widget child) => Stack(
    children: [
      if (other != null)
        ExcludeSemantics(
          child: Visibility.maintain(visible: false, child: other),
        ),
      child,
    ],
  );

  // Empty hands hit with the Fist, and with the bow in them as an improvised
  // weapon, whose longer name may need one more line. The Fist keeps the room
  // for it, so that the sheet does not jump when the sets change over.
  Widget? _roomySummary(GameAction action, List<InlineSpan> summary) {
    final text = _summaryText(summary);
    final attack = action.attack;
    final isUnarmed =
        attack?.weapon.id == EquipmentCatalog.fistId ||
        attack?.weapon.id == EquipmentCatalog.plateGauntletId;
    if (text == null ||
        attack == null ||
        !isUnarmed ||
        !widget.actions.any((action) => action.drawsBow != null)) {
      return text;
    }

    return _inRoomOf(
      _summaryText(
        _summary(
          action,
          attack: ActionAttack(
            weapon: EquipmentCatalog.improvisedWeapon,
            attackBonus: attack.attackBonus,
            damageBonus: attack.damageBonus,
            extraDamageDice: attack.extraDamageDice,
            // Backstab rolls its extra die only with a d6 weapon, as this one.
            rollsDamage: attack.rollsDamage || attack.extraDamageDice > 0,
            allowsExpertStrike: attack.allowsExpertStrike,
          ),
        ),
      ),
      text,
    );
  }

  Widget? _summaryText(List<InlineSpan> summary) => summary.isEmpty
      ? null
      : Text.rich(
          TextSpan(
            children: [
              for (final (index, part) in summary.indexed) ...[
                if (index > 0) const TextSpan(text: ' · '),
                part,
              ],
            ],
          ),
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        );

  // The same action has another id when its weapon is put away, or when it
  // takes the bow back instead of drawing it, and so on (see [_nameText]). Its
  // description stays open.
  String _openedKey(GameAction action) {
    if (action.drawsBow != null) return 'bow';
    if (action.mounts != null) return 'mount';
    if (action.dropsProne != null) return 'prone';

    final weapon = action.reloads ?? action.attack?.weapon;
    return weapon is RangedWeapon
        ? '${action.id.replaceFirst('put_away_', '')}-${weapon.id}'
        : action.id;
  }

  Widget _healingText(
    ({int dragonDie, int multiplier, int cunning, int total}) healing,
  ) {
    final l10n = context.l10n;
    final die = healing.multiplier == 1
        ? '${healing.dragonDie}'
        : '${healing.dragonDie} × ${healing.multiplier}';

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text.rich(
        key: const ValueKey('action-healing'),
        TextSpan(
          text: l10n.healingAlly(healing.total),
          style: const TextStyle(
            color: AppColors.health,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          children: [
            TextSpan(
              text: ' ${l10n.healingDetails(die, healing.cunning)}',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _test(GameAction action, ActionTest test) async {
    final heals = test.healingMultiplier != null;
    if (heals) setState(() => _healing = null);

    final result = await widget.onPerform(
      action,
      roll: _testRoll(test).withTarget(_rollTargetOf(action)),
    );
    if (!heals || result == null || !mounted) return;

    setState(
      () => _healing = ActionRollService.healing(test: test, result: result),
    );
  }

  List<Widget> _buttons(GameAction action) {
    final l10n = context.l10n;

    if (action.attack case final attack?) {
      final damage = _damageOfCurrent(action, attack);
      final manualDamage = _manualDamage(action, attack);

      return [
        if (action.openingTest case final test?)
          _button(
            key: 'action-opening-test-${action.id}',
            caption: l10n.actionTestShort,
            tooltip: l10n.backstabTestTooltip,
            icon: Icons.casino_outlined,
            color: AppColors.action,
            reasons: [
              if (action.block == ActionBlock.dying)
                _blockText(ActionBlock.dying)
              else
                ?_usedNote(action),
            ],
            onPressed: action.block == ActionBlock.dying
                ? null
                : () => widget.onRoll(_testRoll(test)),
          ),
        _button(
          key: 'action-attack-${action.id}',
          caption: l10n.attack,
          tooltip: l10n.rollAttack,
          icon: Icons.sports_martial_arts,
          color: AppColors.attackRoll,
          reasons: _reasons(action),
          onPressed: _canTake(action) ? () => _attack(action, attack) : null,
        ),
        if (damage != null)
          _button(
            key: 'action-damage-${action.id}',
            caption: l10n.damage,
            tooltip: _damageTooltip(action),
            icon: Icons.heart_broken,
            color: AppColors.damageRoll,
            reasons: [
              if (!action.canRollEffect)
                _blockText(action.block!)
              else
                ..._damageNotes(action),
            ],
            onPressed: action.canRollEffect
                // The map may have changed since the button was built.
                ? () => _rollDamage(action, _damageOfCurrent(action, attack)!)
                : null,
          )
        // As wide as the damage button, so the text beside it does not wrap
        // anew when the sets change over.
        else if (manualDamage != null)
          _button(
            key: 'action-manual-damage-${action.id}',
            caption: l10n.damage,
            tooltip: l10n.rollDamageYourself(manualDamage),
            icon: Icons.heart_broken,
            color: AppColors.damageRoll,
            reasons: const [],
            onPressed: null,
          ),
      ];
    }

    if (action.test case final test?) {
      return [
        _button(
          key: 'action-test-${action.id}',
          caption: l10n.actionTestShort,
          tooltip: l10n.actionRollTest,
          icon: Icons.casino_outlined,
          color: AppColors.action,
          reasons: _reasons(action),
          onPressed: _canTake(action) ? () => _test(action, test) : null,
        ),
      ];
    }

    if (action.spell case final spell?) {
      return [
        SpellCastButtons(
          spell: spell,
          casting: _casting,
          keyPrefix: 'action',
          style: SpellCastButtonStyle.captioned,
          targetNote: _targetNote(action),
          target: _rollTargetOf(action),
          secondaryTargets: _secondaryTargetsOf(action, spell),
          picking: widget.target?.picking,
          onPickArea: widget.onPickArea,
        ),
      ];
    }

    return _performButtons(action);
  }

  // Why there is no damage to roll. An older attack may still wait for its
  // answer when the last one is over, so it has a note of its own.
  List<String> _damageNotes(GameAction action) {
    final l10n = context.l10n;
    final current = _currentAttack(action);
    final stage = current?.stage;
    if (stage == EffectRollStage.ready) return const [];

    final awaited = current != null && current.isAwaited
        ? current
        : widget.attacks
              ?.awaitedOf(
                ActionsSection.attackKey(action),
                isTargetHere: widget.isTargetHere,
              )
              .firstOrNull;

    return [
      ?switch (stage) {
        EffectRollStage.done => l10n.damageAlreadyRolled,
        EffectRollStage.failed => l10n.damageAttackMissed,
        null => l10n.damageNeedsAttack,
        EffectRollStage.awaited || EffectRollStage.ready => null,
      },
      if (awaited != null) _awaitedNote(awaited),
    ];
  }

  // Whose device has to tell whether the attack hit.
  String _awaitedNote(TurnAttack attack) {
    final l10n = context.l10n;
    final target = attack.target;

    return target?.characterId == null
        ? l10n.damageAwaitsAnswer
        : l10n.damageAwaitsHero(target!.name);
  }

  // The attack the damage button is for, see TurnAttacks.currentOf.
  TurnAttack? _currentAttack(GameAction action) => widget.attacks?.currentOf(
    ActionsSection.attackKey(action),
    isTargetHere: widget.isTargetHere,
  );

  DiceRoll? _damageOfCurrent(GameAction action, ActionAttack attack) =>
      _damageRoll(
        action,
        attack,
        expertStrike: _currentAttack(action)?.expertStrike,
      );

  // The button rolls the damage of the first hit that waits for it. When that
  // is not the last attack of the weapon, it tells whose damage it is.
  String _damageTooltip(GameAction action) {
    final key = ActionsSection.attackKey(action);
    final waiting =
        widget.attacks?.waitingOf(key, isTargetHere: widget.isTargetHere) ??
        const [];
    final first = waiting.firstOrNull;
    final target = first?.target;

    return target == null || first == widget.attacks?.lastOf(key)
        ? context.l10n.rollDamage
        : context.l10n.rollDamageOfFirst(target.name, waiting.length);
  }

  // Takes an action without a roll. One with a choice has a button for each.
  List<Widget> _performButtons(GameAction action) {
    final l10n = context.l10n;

    Widget button(CombatEffect? effect) {
      final (icon, caption, tooltip) = switch (effect?.kind) {
        CombatEffectKind.dualWeaponAttack => (
          Icons.sports_martial_arts,
          l10n.attack,
          l10n.chooseAttackBonus,
        ),
        CombatEffectKind.dualWeaponDefence => (
          Icons.shield_outlined,
          l10n.defence,
          l10n.chooseMeleeDefenceBonus,
        ),
        _ => (Icons.check, l10n.performActionShort, l10n.performAction),
      };

      return _button(
        key: _performKey(action, effect),
        caption: caption,
        tooltip: tooltip,
        icon: icon,
        color: AppColors.action,
        reasons: _reasons(action, effect: effect),
        onPressed: _canTake(action)
            ? () => widget.onPerform(action, effect: effect)
            : null,
      );
    }

    if (action.effects.firstOrNull?.kind == CombatEffectKind.guardUp) {
      return [
        for (final effect in action.effects) ...[
          // Keeps the penalty of one button apart from the bonus of the next.
          if (effect != action.effects.first) const SizedBox(width: 6),
          _guardUpButton(action, effect),
        ],
      ];
    }

    if (action.effects.isNotEmpty) {
      return [for (final effect in action.effects) button(effect)];
    }

    // A free action without an effect changes nothing on the sheet, unless it
    // reloads a weapon or changes how the character stands.
    return action.cost == ActionCost.free &&
            action.reloads == null &&
            action.mounts == null &&
            action.dropsProne == null
        ? const []
        : [button(null)];
  }

  // Why the action cannot be taken now. Empty when it can.
  // [effect] is the one the button starts.
  List<String> _reasons(GameAction action, {CombatEffect? effect}) {
    final l10n = context.l10n;
    if (action.block case final block?) return [_blockText(block)];
    if (_targetNote(action) case final note?) return [note];
    if (effect != null && _isInEffect(action, effect)) {
      return [
        l10n.effectAlreadyActive(
          effectDurationText(l10n, effect.kind.duration),
        ),
      ];
    }
    if (_restrictionNote(action) case final note?) return [note];
    if (_isTooLate(action)) return [l10n.actionTooLateNote];

    return [?_usedNote(action)];
  }

  // The spell on the character that does not let them take [action].
  String? _restrictionNote(GameAction action) => spellRestrictionNote(
    context.l10n,
    _casting.spellsInEffect,
    widget.combat,
    cost: action.cost,
    isMove: action.movePart != null || action.distance != null,
    isRun: action.id == 'run' || action.id == 'charge',
    isAttack: action.attack != null || action.spell?.type == SpellType.attack,
  );

  // With [reasons] the button is grey and tells them. It still works unless
  // [onPressed] is null, as the GM may allow more.
  Widget _button({
    required String key,
    required String caption,
    required String tooltip,
    required IconData icon,
    required Color color,
    required List<String> reasons,
    required VoidCallback? onPressed,
  }) {
    return CaptionedIconButton(
      key: ValueKey(key),
      icon: icon,
      caption: caption,
      tooltip: actionTooltip(
        context.l10n,
        tooltip,
        reasons: reasons,
        stillWorks: onPressed != null,
      ),
      color: color,
      looksDisabled: reasons.isNotEmpty,
      onPressed: onPressed,
    );
  }

  // Rolls

  void _rollDamage(GameAction action, DiceRoll roll) {
    final onRollDamage = widget.onRollDamage;
    onRollDamage == null ? widget.onRoll(roll) : onRollDamage(action, roll);
  }

  void _attack(GameAction action, ActionAttack attack) {
    widget.onPerform(
      action,
      roll: _attackRoll(action, attack).withTarget(_rollTargetOf(action)),
      effect: action.effects.firstOrNull,
      manaCost: attack.manaCost,
    );
  }

  DiceRoll _attackRoll(GameAction action, ActionAttack attack) {
    final l10n = context.l10n;

    final roll = ActionRollService.attackRoll(
      attack: attack,
      attributes: widget.attributes,
      actionName: _name(action),
      attributeLabel: l10n.attribute,
      focusLabel: l10n.focus,
      weaponBonusLabel: l10n.attackBonus,
    ).withEffects(widget.attackBonusesOf(attack.weapon));

    return ExpertStrikeService.attackRoll(
      roll,
      _expertStrikeOf(attack),
      _expertStrikeName,
    );
  }

  // [expertStrike] is the trade of an attack already rolled, the chosen one
  // when null.
  DiceRoll? _damageRoll(
    GameAction action,
    ActionAttack attack, {
    int? expertStrike,
  }) {
    final l10n = context.l10n;

    final roll = ActionRollService.damageRoll(
      attack: attack,
      attributes: widget.attributes,
      actionName: _name(action),
      attributeLabel: l10n.attribute,
      weaponBonusLabel: l10n.damageModifier,
    )?.withEffects(widget.damageBonusesOf(attack.weapon));

    return roll == null
        ? null
        : ExpertStrikeService.damageRoll(
            roll,
            expertStrike ?? _expertStrikeOf(attack),
            _expertStrikeName,
          );
  }

  // The damage of Backstab with a d3 weapon, such as 1d3 + 1d6 + 2: the dice
  // panel rolls dice of one kind only. Null when the app rolls the damage, or
  // there is none.
  String? _manualDamage(GameAction action, ActionAttack attack) {
    if (attack.rollsDamage || attack.extraDamageDice == 0) return null;

    final weapon = attack.weapon;
    final roll = _damageRoll(
      action,
      ActionAttack(
        weapon: weapon,
        damageBonus: attack.damageBonus,
        allowsExpertStrike: attack.allowsExpertStrike,
      ),
    )!;
    final total = roll.withEffects(widget.effectsOn(roll)).totalModifier;

    return '${weapon.damageDice}d${weapon.damageDieSides} + '
        '${formatDamage(attack.extraDamageDice, total)}';
  }

  int _expertStrikeOf(ActionAttack attack) =>
      attack.takesExpertStrike ? widget.expertStrike ?? 0 : 0;

  String get _expertStrikeName =>
      getClassPowerName(ExpertStrikeService.powerId, _languageCode);

  DiceRoll _testRoll(ActionTest test) {
    return ActionRollService.testRoll(
      test: test,
      attributes: widget.attributes,
      attributeLabel: context.l10n.attribute,
      focusLabel: context.l10n.focus,
    );
  }

  // Texts

  // The attribute and the focus, such as Dexterity (Stealth).
  String _testName(ActionTest test) {
    final attribute = getAttributeName(
      ActionRollService.testAttributeName(test),
      _languageCode,
    );

    return '$attribute (${getCharacterFocusName(test.focusId, _languageCode)})';
  }

  String _name(GameAction action) {
    if (action.spell case final spell?) {
      return getSpellName(spell, _languageCode);
    }

    return action.isClassPower
        ? getClassPowerName(action.id, _languageCode)
        : getActionName(action.id, _languageCode);
  }

  String _description(GameAction action) {
    if (action.spell case final spell?) {
      return getSpellDescription(spell, _languageCode);
    }

    return [
      if (action.isClassPower)
        getClassPowerDescription(action.id, _languageCode)
      else
        ?getActionDescription(action.id, _languageCode),
      for (final id in action.talentDescriptionIds)
        getTalentDescription(id, _languageCode),
    ].join('\n\n');
  }

  // The short line under the name: the weapon, the modifiers of the rolls,
  // the distance and the Mana the action costs.
  // [attack] is there to tell it for another weapon.
  List<InlineSpan> _summary(GameAction action, {ActionAttack? attack}) {
    final l10n = context.l10n;
    final parts = <InlineSpan>[];
    void add(String text) => parts.add(TextSpan(text: text));

    if (attack ?? action.attack case final attack?) {
      final weapon = attack.weapon;
      final damage = _damageRoll(action, attack);

      add(_weaponName(weapon));
      final attackRoll = _attackRoll(action, attack);
      parts.add(modifierSpan(attackRoll, widget.effectsOn(attackRoll)));
      if (damage != null) {
        parts.add(damageSpan(damage, widget.effectsOn(damage)));
      }
      // Quick Shot changes its weapon with the sets in the hands. A longer
      // summary would move the actions under it, and the main attack of the
      // weapon tells the range already.
      if (weapon is RangedWeapon && action.cost == ActionCost.major) {
        add(l10n.actionRange(weapon.shortRange, weapon.longRange));
      }
      if (attack.manaCost > 0) add(l10n.actionManaCost(attack.manaCost));
      if (attack.pushDistance case final distance?) {
        add(l10n.actionPush(distance));
      }
    }

    if (action.test case final test?) {
      add(_testName(test));
      final roll = _testRoll(test);
      parts.add(modifierSpan(roll, widget.effectsOn(roll)));
      if (test.targetNumber case final target?) {
        add(l10n.diceTargetNumber(target));
      }
    }

    if (action.spell case final spell?) {
      parts.addAll([
        spellCostSpan(l10n, _casting, spell),
        spellCastingSpan(_casting, spell),
        TextSpan(text: l10n.diceTargetNumber(spell.targetNumber)),
        ?spellEffectSpan(l10n, _casting, spell),
        spellResistSpan(
          l10n,
          _languageCode,
          _casting,
          spell,
          noTest: l10n.spellpowerValue,
        ),
      ]);
    }

    if (action.reloads case final weapon?) add(_weaponName(weapon));

    // What weapons a style needs.
    switch (action.effects.firstOrNull?.kind) {
      case CombatEffectKind.singleWeapon:
        add(l10n.singleWeaponStyleWeapons);
      case CombatEffectKind.dualWeaponAttack:
        add(l10n.dualWeaponStyleWeapons);
      case CombatEffectKind.polearm:
        add(l10n.polearmStyleWeapons);
      default:
        break;
    }

    // The distances of a Move stand beside its buttons.
    if (action.movePart == null) {
      if (action.distance case final distance?) {
        add(l10n.actionDistance(distance));
      }
    }

    return parts;
  }

  String _weaponName(Weapon weapon) => getEquipmentName(
    catalogId: weapon.catalogId,
    name: weapon.name,
    languageCode: _languageCode,
  );

  String _blockText(ActionBlock block) {
    final l10n = context.l10n;

    return switch (block) {
      ActionBlock.dying => l10n.actionBlockDying,
      ActionBlock.noAmmunition => l10n.actionBlockNoAmmunition,
      ActionBlock.notLoaded => l10n.actionBlockNotLoaded,
      ActionBlock.alreadyLoaded => l10n.actionBlockAlreadyLoaded,
      ActionBlock.notEnoughMana => l10n.actionBlockNotEnoughMana,
      ActionBlock.weaponNotUsable =>
        widget.combat.isMounted
            ? l10n.actionBlockWeaponMounted
            : l10n.actionBlockWeaponOnFoot,
      ActionBlock.weaponNotDrawn => l10n.actionBlockWeaponNotDrawn,
      ActionBlock.wrongWeapons => l10n.actionBlockWrongWeapons,
      ActionBlock.prone => l10n.actionBlockProne,
      ActionBlock.mounted => l10n.actionBlockMounted,
    };
  }
}
