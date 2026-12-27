//lib/widgets/battle_map/initiative_strip.dart

import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/awaited_button.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/initiative_total_dialog.dart';
import 'package:da_roller/widgets/battle_map/turn_dialogs.dart';
import 'package:da_roller/widgets/character/weapons/weapon_modifiers.dart';

enum _Edit { setTotal, settleTie, seize }

// The button that rolls initiative, with a tooltip of what is rolled.
typedef InitiativeButton = ({String tooltip, VoidCallback onRoll});

// The initiative order of the fight on the battle map, in its top bar: the
// round, the tokens in the order they act, and those that have not rolled yet.
// Everyone sees the same; only the game master begins and ends the fight,
// passes the turns and changes the order.
// Before the fight it is only the button that rolls.
class InitiativeStrip extends StatefulWidget {
  static const double itemWidth = 56;

  // That of the top bar.
  static const double height = 66;
  // Kept free with no note too, so nothing moves when the fight begins.
  static const double _noteHeight = 14;
  // Of the total under a token.
  static const double _totalHeight = 15;
  // Of the room for the scrollbar under the order.
  static const double _scrollbarHeight = 4;
  static const double _iconSize = 20;

  // How many tokens show at once. The others are scrolled to.
  static const int maxShown = 5;

  final BattleMapController controller;

  // The hero who opened the map; null for the game master.
  final String? characterId;

  final String? activeTokenId;
  final String? targetTokenId;

  final ValueChanged<BattleMapToken> onTokenTap;

  // Rolls for the one who acts here while they are not in the order. Null when
  // they are, or when nobody acts.
  final InitiativeButton? button;

  // Ends the turn of the hero, and for the game master that of anyone. Null before
  // the fight has begun.
  final TurnEnd? onEndTurn;

  // Takes back the turn that goes on. Null before the fight has begun.
  final TurnRewind? onRewind;

  // Whether the buttons of the roll and of the end of the turn have their text.
  final bool isWide;

  const InitiativeStrip({
    super.key,
    required this.controller,
    required this.characterId,
    required this.activeTokenId,
    required this.targetTokenId,
    required this.onTokenTap,
    this.button,
    this.onEndTurn,
    this.onRewind,
    this.isWide = false,
  });

  @override
  State<InitiativeStrip> createState() => _InitiativeStripState();
}

class _InitiativeStripState extends State<InitiativeStrip> {
  static const _gameMaster = BattleMapActor.gameMaster();

  final _scroll = ScrollController();
  String? _shownId;

  BattleMap get _map => widget.controller.map;

  bool get _isGameMaster => widget.characterId == null;

  // Whether it is the turn of the hero who opened the map.
  bool get _isOwnTurn {
    final current = _map.currentToken;

    return current != null &&
        current.kind == BattleMapTokenKind.hero &&
        current.sourceId == widget.characterId;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _perform(EncounterAction action) =>
      widget.controller.perform(action, by: _gameMaster);

  // Brings the one whose turn has come to the middle.
  void _followCurrent() {
    final id = _map.encounter?.currentId;
    if (id == _shownId) return;

    _shownId = id;
    final index = _map.turnOrder.indexWhere((one) => one.token.id == id);
    if (index < 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;

      final position = _scroll.position;
      final offset =
          (index + 0.5) * InitiativeStrip.itemWidth -
          position.viewportDimension / 2;
      unawaited(
        _scroll.animateTo(
          offset.clamp(0.0, position.maxScrollExtent),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    });
  }

  Future<void> _end() async {
    final l10n = context.l10n;
    final id = _map.encounter?.id;
    final onFailed = failureTeller(context, l10n.initiativeEndFailed);
    final isConfirmed = await confirmAction(
      context,
      title: l10n.initiativeEnd,
      question: l10n.initiativeEndQuestion,
      confirmKey: 'initiative-end-confirm',
    );
    if (!mounted || !isConfirmed || _map.encounter?.id != id) return;

    final controller = widget.controller;
    controller.perform(
      const EndEncounter(),
      by: _gameMaster,
      onSettled: (stands, _) {
        // Unless another device has ended it.
        if (!stands && controller.map.encounter?.id == id) onFailed();
      },
    );
  }

  Future<void> _edit(_Edit edit, Combatant combatant, String name) async {
    switch (edit) {
      case _Edit.settleTie:
        _perform(SettleInitiativeTie(combatant.tokenId));
      case _Edit.seize:
        _perform(SeizeInitiative(combatant.tokenId));
      case _Edit.setTotal:
        final total = await showDialog<int>(
          context: context,
          builder: (_) =>
              InitiativeTotalDialog(name: name, total: combatant.total),
        );
        if (mounted && total != null) {
          _perform(SetInitiative(tokenId: combatant.tokenId, total: total));
        }
    }
  }

  // [to] is the place among the others.
  void _reorder(int from, int to) {
    final ids = [for (final one in _map.turnOrder) one.token.id];
    if (from >= ids.length) return;

    final id = ids.removeAt(from);
    _perform(
      PlaceInOrder(tokenId: id, beforeId: to < ids.length ? ids[to] : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final encounter = _map.encounter;
    final button = widget.button;
    _followCurrent();

    return SizedBox(
      key: const ValueKey('initiative-strip'),
      height: InitiativeStrip.height,
      child: ConstrainedBox(
        // The note is wider than an order of one token.
        constraints: const BoxConstraints(minWidth: 200),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (encounter != null) ...[
                  SizedBox(width: 84, child: _buildTitle(encounter)),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: InitiativeStrip._noteHeight,
                      ),
                      child: _buildOrder(),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (button != null)
                  _buildAction(
                    key: 'roll-initiative',
                    icon: Icons.casino_outlined,
                    label: context.l10n.rollInitiative,
                    tooltip: button.tooltip,
                    onPressed: button.onRoll,
                  ),
                if (widget.onRewind case final onRewind?)
                  AwaitedButton(
                    isWaiting: onRewind.isWaiting,
                    color: AppColors.secondary,
                    builder: (color) => IconButton(
                      key: const ValueKey('rewind-turn'),
                      tooltip: [
                        context.l10n.rewindTurn,
                        switch (onRewind.block) {
                          final block? => turnBlockText(context.l10n, block),
                          null => context.l10n.rewindTurnTooltip,
                        },
                      ].join('\n'),
                      color: color,
                      icon: const Icon(
                        rewindTurnIcon,
                        size: InitiativeStrip._iconSize,
                      ),
                      onPressed: onRewind.block == null
                          ? () => rewindTurn(context, onRewind)
                          : null,
                    ),
                  ),
                if (widget.onEndTurn case final onEndTurn? when !_isGameMaster)
                  _buildAction(
                    key: 'end-turn',
                    icon: Icons.skip_next,
                    label: context.l10n.endTurn,
                    tooltip: switch (onEndTurn.block) {
                      final block? => turnBlockText(context.l10n, block),
                      null when encounter?.hasBegun ?? false =>
                        context.l10n.endTurnTooltip,
                      null => context.l10n.newTurnTooltip,
                    },
                    isWaiting: onEndTurn.isWaiting,
                    onPressed: onEndTurn.block == null
                        ? () => endTurn(context, onEndTurn)
                        : null,
                  ),
                if (encounter != null && _isGameMaster)
                  ..._buildButtons(encounter),
              ],
            ),
            if (_note case final note?)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: InitiativeStrip._noteHeight,
                child: Text(
                  note,
                  key: const ValueKey('initiative-note'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    color: AppColors.muted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // While the initiative is rolled: that the fight waits for the game master,
  // for everyone who has done their part.
  String? get _note {
    final encounter = _map.encounter;
    if (encounter == null || encounter.hasBegun) return null;
    if (_isGameMaster) return context.l10n.initiativeBeginWhenReady;
    // Alone on the map they wait for nobody.
    if (widget.onEndTurn != null) return null;

    final own = _map.heroToken(widget.characterId!);
    return own == null || encounter.combatantOf(own.id) == null
        ? null
        : context.l10n.turnAwaitsBeginning;
  }

  // The main button of the moment, the same for a player and the game master.
  // [tooltip] says more than the label.
  Widget _buildAction({
    required String key,
    required IconData icon,
    required String label,
    String? tooltip,
    bool isWaiting = false,
    required VoidCallback? onPressed,
  }) => AwaitedButton(
    isWaiting: isWaiting,
    color: AppColors.onAction,
    builder: (color) => _buildMainButton(
      key: key,
      icon: icon,
      label: label,
      tooltip: tooltip,
      color: color,
      onPressed: onPressed,
    ),
  );

  Widget _buildMainButton({
    required String key,
    required IconData icon,
    required String label,
    required String? tooltip,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    if (!widget.isWide) {
      return IconButton.filled(
        key: ValueKey(key),
        tooltip: tooltip == null ? label : '$label\n$tooltip',
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.action,
          foregroundColor: color,
        ),
        // The top bar would make it white.
        color: onPressed == null ? null : color,
        icon: Icon(icon, size: InitiativeStrip._iconSize),
      );
    }

    final button = FilledButton.icon(
      key: ValueKey(key),
      onPressed: onPressed,
      icon: Icon(icon, size: InitiativeStrip._iconSize),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.action,
        foregroundColor: color,
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }

  Widget _buildTitle(Encounter encounter) {
    final l10n = context.l10n;
    final current = _map.currentToken;
    final isOwn = _isOwnTurn;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          encounter.hasBegun
              ? l10n.initiativeRound(encounter.round)
              : l10n.initiativeGathering,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        if (current != null)
          Text(
            isOwn ? l10n.initiativeYourTurn : current.label,
            key: const ValueKey('initiative-current'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isOwn ? AppColors.mapActive : AppColors.secondary,
            ),
          ),
      ],
    );
  }

  Widget _buildOrder() {
    final order = _map.turnOrder;
    final waiting = _map.outOfOrder;
    final count = order.length + waiting.length;
    final list = ReorderableListView.builder(
      scrollController: _scroll,
      scrollDirection: Axis.horizontal,
      buildDefaultDragHandles: false,
      itemCount: order.length,
      onReorderItem: _reorder,
      footer: Row(
        children: [for (final token in waiting) _buildWaiting(token)],
      ),
      itemBuilder: (context, index) {
        final (:combatant, :token) = order[index];

        // After a long press: a plain drag scrolls the row.
        return ReorderableDelayedDragStartListener(
          key: ValueKey('initiative-${token.id}'),
          index: index,
          enabled: _isGameMaster,
          child: _buildCombatant(combatant, token),
        );
      },
    );

    return SizedBox(
      width: InitiativeStrip.itemWidth * min(count, InitiativeStrip.maxShown),
      // The row scrolls with the wheel and with a drag of the mouse too.
      child: Listener(
        onPointerSignal: _onPointerSignal,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context)
              .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
          child: ScrollbarTheme(
            data: const ScrollbarThemeData(
              thumbColor: WidgetStatePropertyAll(AppColors.disabled),
              thickness: WidgetStatePropertyAll(2),
              crossAxisMargin: 0,
            ),
            child: Scrollbar(
              controller: _scroll,
              // Hidden by itself when all of them fit.
              thumbVisibility: true,
              child: list,
            ),
          ),
        ),
      ),
    );
  }

  // The row itself takes only a sideways wheel.
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dx != 0) return;
    if (!_scroll.hasClients || HardwareKeyboard.instance.isShiftPressed) return;

    final position = _scroll.position;
    final offset = (position.pixels + event.scrollDelta.dy).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (offset != position.pixels) _scroll.jumpTo(offset);
  }

  Widget _buildCombatant(Combatant combatant, BattleMapToken token) {
    final l10n = context.l10n;
    final isCurrent = token.id == _map.encounter?.currentId;
    // The players are not asked to settle it.
    final isTied = _isGameMaster && _map.isTied(token.id);
    final total = Text(
      '${combatant.total}',
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: isTied
            ? AppColors.warning
            : isCurrent
            ? AppColors.mapActive
            : AppColors.foreground,
      ),
    );

    return Container(
      width: InitiativeStrip.itemWidth,
      padding: const EdgeInsets.only(bottom: InitiativeStrip._scrollbarHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isCurrent ? AppColors.mapActive.withValues(alpha: 0.14) : null,
          border: Border(
            bottom: BorderSide(
              color: isCurrent ? AppColors.mapActive : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Column(
          // The room above is for the mark in the corner of a token.
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildToken(
              token,
              _tooltipOf(combatant, token),
              onMenu: _isGameMaster
                  ? (at) => _openMenu(at, combatant, token, isTied: isTied)
                  : null,
            ),
            if (_isGameMaster)
              PopupMenuButton<_Edit>(
                key: ValueKey('initiative-edit-${token.id}'),
                tooltip: isTied
                    ? l10n.initiativeTieTooltip
                    : l10n.initiativeEdit(token.label),
                color: AppColors.surfaceRaised,
                onSelected: (edit) => _edit(edit, combatant, token.label),
                itemBuilder: (_) => _editItems(isTied: isTied),
                child: SizedBox(
                  width: InitiativeStrip.itemWidth,
                  height: InitiativeStrip._totalHeight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        total,
                        if (isTied)
                          Text(
                            ' ${l10n.initiativeTie}',
                            key: ValueKey('initiative-tie-${token.id}'),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.warning,
                            ),
                          ),
                        const Icon(
                          Icons.arrow_drop_down,
                          size: 16,
                          color: AppColors.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: InitiativeStrip._totalHeight,
                child: Center(child: total),
              ),
          ],
        ),
      ),
    );
  }

  List<PopupMenuEntry<_Edit>> _editItems({required bool isTied}) {
    final l10n = context.l10n;

    return [
      if (isTied)
        PopupMenuItem(
          value: _Edit.settleTie,
          child: Text(l10n.initiativeSettleTie),
        ),
      PopupMenuItem(
        value: _Edit.setTotal,
        child: Text(l10n.initiativeSetTotal),
      ),
      PopupMenuItem(value: _Edit.seize, child: Text(l10n.initiativeSeize)),
    ];
  }

  Future<void> _openMenu(
    Offset at,
    Combatant combatant,
    BattleMapToken token, {
    required bool isTied,
  }) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final edit = await showMenu(
      context: context,
      position: RelativeRect.fromRect(
        overlay.globalToLocal(at) & Size.zero,
        Offset.zero & overlay.size,
      ),
      color: AppColors.surfaceRaised,
      items: _editItems(isTied: isTied),
    );
    if (mounted && edit != null) await _edit(edit, combatant, token.label);
  }

  Widget _buildWaiting(BattleMapToken token) => Container(
    key: ValueKey('initiative-waiting-${token.id}'),
    width: InitiativeStrip.itemWidth,
    padding: const EdgeInsets.only(bottom: InitiativeStrip._scrollbarHeight),
    child: Opacity(
      opacity: 0.55,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildToken(token, token.label),
          SizedBox(
            height: InitiativeStrip._totalHeight,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.initiativeNoRoll,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // [onMenu] opens the menu of the game master with a right click.
  Widget _buildToken(
    BattleMapToken token,
    String tooltip, {
    ValueChanged<Offset>? onMenu,
  }) => Tooltip(
    message: tooltip,
    // A long press drags the token.
    triggerMode: _isGameMaster ? TooltipTriggerMode.manual : null,
    child: GestureDetector(
      key: ValueKey('initiative-token-${token.id}'),
      onTap: () => widget.onTokenTap(token),
      onSecondaryTapUp: onMenu == null
          ? null
          : (details) => onMenu(details.globalPosition),
      child: BattleMapTokenView(
        token: token,
        size: 28,
        // Yellow is only for the turn here, so the choice of a player has the
        // mark of a target and no ring.
        isActive: _isGameMaster && token.id == widget.activeTokenId,
        activeColor: BattleMapTokenView.gmActiveColorOf(token.kind),
        mark: _isGameMaster
            ? BattleMapTokenMark.of(
                token,
                activeTokenId: widget.activeTokenId,
                targetTokenId: widget.targetTokenId,
              )
            : token.id == widget.activeTokenId &&
                  token.sourceId != widget.characterId
            ? BattleMapTokenMark.target
            : null,
      ),
    ),
  );

  // The Dragon Die is the last one, as in the results of the dice.
  String _tooltipOf(Combatant combatant, BattleMapToken token) {
    final l10n = context.l10n;
    final roll = combatant.roll;
    final name = token.label;

    if (combatant.setTotal != null) {
      return l10n.initiativeCorrected(name, combatant.total);
    }
    if (roll.hidesDetails && !_isGameMaster) {
      return l10n.initiativeTotal(name, combatant.total);
    }
    return l10n.initiativeRoll(
      name,
      [
        ...roll.dice,
        if (roll.modifier != 0) formatSignedModifier(roll.modifier),
      ].join(', '),
      combatant.total,
    );
  }

  List<Widget> _buildButtons(Encounter encounter) {
    final l10n = context.l10n;
    final hasBegun = encounter.hasBegun;
    // The game master ends the turn of an NPC as their own, and passes that of
    // a hero in place of the player.
    final isNpcTurn = _map.currentToken?.kind == BattleMapTokenKind.npc;
    final isTurnAwaited =
        (widget.onEndTurn?.isWaiting ?? false) ||
        (widget.onRewind?.isWaiting ?? false);

    return [
      if (hasBegun)
        IconButton(
          key: const ValueKey('initiative-back'),
          tooltip: l10n.initiativeBack,
          color: AppColors.secondary,
          icon: const Icon(
            Icons.skip_previous,
            size: InitiativeStrip._iconSize,
          ),
          onPressed: () => _perform(StepTurnBack(encounter.turn)),
        ),
      if (hasBegun)
        _buildAction(
          key: 'initiative-next',
          icon: Icons.skip_next,
          label: isNpcTurn ? l10n.endTurn : l10n.initiativeNext,
          tooltip: switch (widget.onEndTurn?.block) {
            final block? => turnBlockText(l10n, block),
            null => null,
          },
          isWaiting: widget.onEndTurn?.isWaiting ?? false,
          onPressed: switch (widget.onEndTurn) {
            TurnEnd(block: _?) => null,
            final onEndTurn? => () => endTurn(context, onEndTurn),
            null => () => _perform(EndTurn(encounter.turn)),
          },
        )
      else
        _buildAction(
          key: 'initiative-begin',
          icon: Icons.play_arrow,
          label: l10n.initiativeBegin,
          onPressed: () => _perform(const BeginEncounter()),
        ),
      AwaitedButton(
        isWaiting: widget.controller.awaited is EndEncounter,
        color: AppColors.error,
        builder: (color) => IconButton(
          key: const ValueKey('initiative-end'),
          tooltip: [
            l10n.initiativeEnd,
            if (isTurnAwaited) l10n.turnChangeAwaited,
          ].join('\n'),
          color: color,
          icon: const Icon(
            Icons.flag_outlined,
            size: InitiativeStrip._iconSize,
          ),
          onPressed: isTurnAwaited ? null : _end,
        ),
      ),
    ];
  }
}
