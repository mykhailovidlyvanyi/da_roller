//lib/widgets/battle_map/battle_map_board.dart

import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/game_action.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_target.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/area_pick.dart';
import 'package:da_roller/widgets/battle_map/area_pick_bar.dart';
import 'package:da_roller/widgets/battle_map/battle_map_action_tabs.dart';
import 'package:da_roller/widgets/battle_map/battle_map_gm_panel.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';
import 'package:da_roller/widgets/battle_map/battle_map_zones.dart';
import 'package:da_roller/widgets/battle_map/initiative_strip.dart';
import 'package:da_roller/widgets/battle_map/turn_dialogs.dart';
import 'package:da_roller/widgets/common/side_drawer.dart';

typedef ActionPanelBuilder = Widget Function(
  ActionCost cost,
  ValueChanged<List<ReachZone>> onReach,
  BattleMapTarget? target,
  AreaPickStarter? onPickArea,
);

// The battle map with its top bar, shown in place of the hero sheet or of the
// NPCs of the game master, above the dice panel of the screen. A hero puts
// their own token on it and moves it; the game master adds NPCs and moves
// everyone.
class BattleMapBoard extends StatefulWidget {
  final BattleMapController controller;

  // Goes back to the sheet.
  final VoidCallback onClose;

  // The hero who opened the map; null for the game master.
  final String? characterId;
  final String characterName;

  // How the one who acts, the hero or the active NPC of the game master, is
  // doing, in the top left corner of the field, no higher than it. This and
  // the rest of the turn below are null while no NPC of the game master acts.
  final Widget? status;

  // The buttons of the turn, under the field on the right.
  final Widget? turnControls;

  // Rolls initiative for the one who acts, in the top bar. Null when they have
  // rolled already.
  final InitiativeButton? initiative;

  // Ends the turn of the hero, and for the game master that of anyone, in the top
  // bar too. Null before the fight has begun.
  final TurnEnd? onEndTurn;

  // Takes back the turn that goes on, in the top bar as well. Null before the fight
  // has begun.
  final TurnRewind? onRewind;

  // What the panels of the major, minor and free actions show, in the row of
  // [turnControls], given what to call with the zones of the action they
  // highlight, see BattleMapView, the token the action is made against, see
  // BattleMapTarget, and what lets the one who acts pick the area of a spell on
  // the map, null while they have no token there.
  final ActionPanelBuilder? actionPanelOf;

  // Changes when a turn of the one who acts starts or ends: the hexagon their
  // token stands on then is the start of the turn.
  final int turnNumber;

  // How far the one who acts can walk, and what to call with the metres they
  // walked. Null while nobody counts, as out of an encounter.
  final MoveAllowance? moveAllowance;
  final ValueChanged<int>? onWalked;

  // What ends a zone for stunt points. Null where nobody casts.
  final SpellCastsController? casts;

  // See BattleMapToken.hasMana, for the token of the hero.
  final bool hasMana;

  // The NPCs the game master can add; null for a hero.
  final NpcRosterController? roster;

  // The id of the active token, when the screen of the game master shares it
  // with the sheet. The board keeps its own when null.
  final ValueNotifier<String?>? activeToken;

  // Whether another NPC may act now: not while the dice of this one roll. It
  // always may when null.
  final bool Function()? canChangeActive;

  const BattleMapBoard.hero({
    super.key,
    required this.controller,
    required this.onClose,
    required String this.characterId,
    required this.characterName,
    this.status,
    this.turnControls,
    this.initiative,
    this.onEndTurn,
    this.onRewind,
    this.actionPanelOf,
    this.turnNumber = 0,
    this.moveAllowance,
    this.onWalked,
    this.casts,
    this.hasMana = false,
  }) : roster = null,
       activeToken = null,
       canChangeActive = null;

  const BattleMapBoard.gameMaster({
    super.key,
    required this.controller,
    required this.onClose,
    required NpcRosterController this.roster,
    this.activeToken,
    this.canChangeActive,
    this.status,
    this.turnControls,
    this.initiative,
    this.onEndTurn,
    this.onRewind,
    this.actionPanelOf,
    this.turnNumber = 0,
    this.moveAllowance,
    this.onWalked,
    this.casts,
  }) : hasMana = false,
       characterId = null,
       characterName = '';

  @override
  State<BattleMapBoard> createState() => _BattleMapBoardState();
}

class _BattleMapBoardState extends State<BattleMapBoard> {
  // The share of the width three action panels would take side by side, as
  // the lists on a wide sheet.
  static const _panelsShare = 0.6;
  static const _panelMinWidth = 120.0;
  static const _panelMaxWidth = 360.0;
  static const _side = 12.0;

  // Of the row of the tabs: the whole field starts above it.
  static const double _tabsHeight = 48;

  // The least width of the screen at which the initiative order fits in the top
  // bar, at which the title fits beside it, and the text of its roll too.
  static const _narrowWidth = 720.0;
  static const _titledWidth = 920.0;
  static const _wideWidth = 1100.0;

  // Of the button back with the title.
  static const _titleWidth = 200.0;

  // The action panel that is raised.
  ActionCost? _opened;

  // The zones of the action the raised panel highlights. Another panel or a
  // lowered one starts with none.
  final _reach = ValueNotifier<List<ReachZone>>(const []);

  bool _isGmPanelOpen = true;

  late final ValueNotifier<String?> _activeToken =
      widget.activeToken ?? ValueNotifier(null);

  String? get _activeTokenId => _activeToken.value;

  // The token the active NPC of the game master acts against. It stays when
  // another NPC becomes the active one, see [_gmTargetId].
  String? _targetTokenId;

  // The token the game master has just tapped and the target before that, while
  // a second tap can still make it a double one, see [_tapAsGameMaster].
  ({String tokenId, String? targetId})? _firstTap;
  Timer? _firstTapTimer;

  // The tokens picked as targets after the first one, in order, see
  // SecondaryTargetPicking, who they were picked for, and whether the picking
  // goes on. They go with the first target and with the one who acts: [_picks] hears every change of
  // their number, as the power step it pays with follows it.
  final List<String> _secondaryIds = [];
  ({String pickerId, int meters, int max, ValueChanged<int> onCount})? _picks;
  bool _isPicking = false;

  // While picking, a tap on a token picks it.
  ({String pickerId, int meters, int max, ValueChanged<int> onCount})?
  get _picker => _isPicking ? _picks : null;

  // What the one who acts picks for a spell with an area, see AreaPickRequest. It
  // is given up with their turn, with their token and when a panel rises.
  AreaPick? _area;

  // Where the hero stood when their turn started, or when they came on the map
  // later, and which turn that was. That of an NPC is in its TurnRolls.
  ({int turnNumber, HexCell cell})? _heroTurnStart;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_dropGoneTargets);
    _activeToken.addListener(_onActiveChanged);
  }

  @override
  void didUpdateWidget(covariant BattleMapBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_dropGoneTargets);
      widget.controller.addListener(_dropGoneTargets);
    }
    if (oldWidget.turnNumber != widget.turnNumber) _area = null;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_dropGoneTargets);
    _activeToken.removeListener(_onActiveChanged);
    if (widget.activeToken == null) _activeToken.dispose();
    _firstTapTimer?.cancel();
    _reach.dispose();
    super.dispose();
  }

  // A picked token that left the map, or is no longer near enough to the
  // first target, is a target no more, so it is not paid for.
  void _dropGoneTargets() {
    if (_area != null && _actingToken == null) setState(() => _area = null);

    final picks = _picks;
    if (picks == null) return;

    final first = _firstTarget;
    // There is nothing to pick from any more.
    if (first == null || _actingToken == null) return _clearPicks();
    if (_secondaryIds.isEmpty) return;

    final kept = [
      for (final id in _secondaryIds)
        if (controller.map.tokenById(id) case final token?
            when BattleMap.metersBetween(first.cell, token.cell) <=
                picks.meters)
          id,
    ];
    if (kept.length == _secondaryIds.length) return;

    setState(() {
      _secondaryIds
        ..clear()
        ..addAll(kept);
    });
    picks.onCount(kept.length);
  }

  BattleMapController get controller => widget.controller;

  void _toggle(ActionCost cost) {
    setState(() {
      _opened = _opened == cost ? null : cost;
      _area = null;
    });
    _reach.value = const [];
  }

  // The panel goes down, so the whole map can be tapped.
  void _startArea(AreaPickRequest request) {
    // The token may have left the map under an open grimoire.
    if (!mounted || _actingToken == null) return;

    _forgetFirstTap();
    _clearPicks();
    setState(() {
      _opened = null;
      _area = AreaPick(request);
    });
    _reach.value = const [];
  }

  void _closeArea() => setState(() => _area = null);

  // On those the spell covers now: who leaves while the dice roll is a target all
  // the same.
  void _castArea(AreaPick pick, BattleMapToken caster) {
    final targets = [
      for (final token in pick.targetsOn(controller.map, caster))
        AreaPick.rollTargetOf(token),
    ];
    final mainTargetId = pick.mainOn(controller.map, caster)?.id;
    final place = pick.placeOn(controller.map, caster);
    _closeArea();
    pick.request.onCast(targets, mainTargetId: mainTargetId, place: place);
  }

  void _pickAreaToken(BattleMapToken token) {
    final caster = _actingToken;
    if (caster == null) return;

    setState(() => _area = _area?.tapToken(token, controller.map, caster));
  }

  void _pickAreaCell(HexCell cell) {
    final caster = _actingToken;
    if (caster == null) return;

    setState(() => _area = _area?.tapCell(cell, controller.map, caster));
  }

  // From here or from the sheet of the game master.
  void _onActiveChanged() {
    _forgetFirstTap();
    // The zones and the area of the one who acted before. A hero stays the one who
    // acts, whoever is active.
    if (widget.roster != null) {
      _reach.value = const [];
      _area = null;
    }
    _clearPicks();
    setState(_dropWrongTarget);
  }

  // Only an NPC acts against a target, and never against itself.
  void _dropWrongTarget() {
    if (_activeTokenId == _targetTokenId || !_isNpc(_activeTokenId)) {
      _targetTokenId = null;
    }
  }

  bool get _canChangeActive => widget.canChangeActive?.call() ?? true;

  void _setActive(String? id) {
    if (id == _activeTokenId && (id != null || _targetTokenId == null)) return;
    if (!_canChangeActive) return;

    if (id == _activeTokenId) {
      _onActiveChanged();
    } else {
      _activeToken.value = id;
    }
    _openNpcOf(id);
  }

  // A tap makes the token the target at once, so an action right after it goes
  // to the right one. A second tap soon after makes the token active instead
  // and gives the target before both back.
  void _tapAsGameMaster(String id) {
    final first = _firstTap;
    if (first != null && first.tokenId == id) {
      _forgetFirstTap();
      setState(() => _targetTokenId = first.targetId);
      return _setActive(id);
    }

    final targetId = _targetTokenId;
    _setTarget(id);
    _firstTapTimer?.cancel();
    _firstTap = (tokenId: id, targetId: targetId);
    _firstTapTimer = Timer(kDoubleTapTimeout, _forgetFirstTap);
  }

  void _forgetFirstTap() {
    _firstTapTimer?.cancel();
    _firstTap = null;
  }

  // Works before anyone acts too: the target waits for them. The NPC that acts
  // is never its own target, while an active hero, who does not act here, is
  // active no more.
  void _setTarget(String id) {
    if (id == _targetTokenId) return;
    if (id == _activeTokenId) {
      if (_isNpc(id)) return;
      _activeToken.value = null;
    }

    _clearPicks();
    setState(() => _targetTokenId = id);
  }

  void _clearPicks() {
    final picks = _picks;
    final hadTargets = _secondaryIds.isNotEmpty;
    setState(() {
      _secondaryIds.clear();
      _picks = null;
      _isPicking = false;
    });
    if (hadTargets) picks?.onCount(0);
  }

  // The token the one who acts is against: the active one for a hero.
  BattleMapToken? get _firstTarget {
    final id = widget.roster == null ? _activeTokenId : _gmTargetId;

    return id == null ? null : controller.map.tokenById(id);
  }

  // The token of the hero, or of the NPC the game master acts with.
  BattleMapToken? get _actingToken {
    if (widget.characterId case final characterId?) {
      return controller.map.heroToken(characterId);
    }

    final activeId = _activeTokenId;
    return _isNpc(activeId) ? controller.map.tokenById(activeId!) : null;
  }

  bool _isNpc(String? tokenId) =>
      tokenId != null &&
      controller.map.tokenById(tokenId)?.kind == BattleMapTokenKind.npc;

  // Null while the target is off the map.
  String? get _gmTargetId {
    final targetId = _targetTokenId;

    return targetId != null && controller.map.tokenById(targetId) != null
        ? targetId
        : null;
  }

  // The dice of the game master roll for the open NPC, so it follows the
  // active token.
  void _openNpcOf(String? tokenId) {
    final roster = widget.roster;
    final token = tokenId == null ? null : controller.map.tokenById(tokenId);
    if (roster == null || token?.kind != BattleMapTokenKind.npc) return;

    // Refused for an NPC the roster does not have.
    roster.select(roster.npcs.indexWhere((npc) => npc.id == token?.sourceId));
  }

  // The active token stays only while it is a copy of the open NPC. A target
  // nobody acts against yet stays anyway.
  void _openNpc(NpcRosterController roster, int index) {
    if (!_canChangeActive) return;

    final activeId = _activeTokenId;
    final active = activeId == null ? null : controller.map.tokenById(activeId);

    roster.select(index);
    if (activeId != null && active?.sourceId != roster.selected?.id) {
      _setActive(null);
    }
  }

  void _startPicking(
    String pickerId, {
    required int meters,
    required int max,
    required ValueChanged<int> onCount,
  }) {
    final previous = _picks;
    final hadTargets = _secondaryIds.isNotEmpty;
    setState(() {
      _secondaryIds.clear();
      _picks = (pickerId: pickerId, meters: meters, max: max, onCount: onCount);
      _isPicking = true;
    });
    // The spell they were picked for pays for them no more.
    if (hadTargets && previous?.pickerId != pickerId) previous?.onCount(0);
    onCount(0);
  }

  void _stopPicking() => setState(() => _isPicking = false);

  // Adds the token as the next secondary target, or takes it out. Only one
  // near enough to the first target counts, and not the one who acts or the
  // first target itself.
  void _pick(BattleMapToken token, BattleMapToken? acting) {
    final picker = _picker;
    final first = _firstTarget;
    if (picker == null || first == null) return;
    if (token.id == first.id || token.id == acting?.id) return;

    if (_secondaryIds.contains(token.id)) {
      setState(() => _secondaryIds.remove(token.id));
    } else {
      final isNear =
          BattleMap.metersBetween(first.cell, token.cell) <= picker.meters;
      if (!isNear || _secondaryIds.length >= picker.max) return;

      setState(() => _secondaryIds.add(token.id));
    }
    picker.onCount(_secondaryIds.length);
  }

  BattleMapTarget _targetFrom(
    BattleMapToken token,
    BattleMapToken acting,
    HexCell turnStart, {
    List<BattleMapTarget> secondaries = const [],
    SecondaryTargetPicking? picking,
    BattleMapTarget? Function()? latest,
  }) => BattleMapTarget(
    tokenId: token.id,
    name: token.label,
    characterId: token.kind == BattleMapTokenKind.hero ? token.sourceId : null,
    cell: token.cell,
    hero: acting.cell,
    turnStart: turnStart,
    secondaries: secondaries,
    picking: picking,
    latest: latest,
  );

  // Kept as it is while the token moves, and while another NPC acts.
  HexCell? _turnStartOf(BattleMapToken? acting) {
    if (acting == null) {
      _heroTurnStart = null;
      return null;
    }
    if (widget.roster case final roster?) {
      return roster.turnRollsOf(acting.id).turnStart ??= acting.cell;
    }

    final turnNumber = widget.turnNumber;
    final known = _heroTurnStart;
    if (known != null && known.turnNumber == turnNumber) return known.cell;

    _heroTurnStart = (turnNumber: turnNumber, cell: acting.cell);
    return acting.cell;
  }

  // The first target, unless it is the one who acts, while they are on the
  // map.
  BattleMapTarget? _targetOf(BattleMapToken? acting, HexCell? turnStart) {
    final token = _firstTarget;
    if (acting == null || turnStart == null || token == null) return null;
    if (token.id == acting.id) return null;

    return _targetFrom(
      token,
      acting,
      turnStart,
      secondaries: [
        for (final id in _secondaryIds)
          if (controller.map.tokenById(id) case final secondary?)
            _targetFrom(secondary, acting, turnStart),
      ],
      picking: SecondaryTargetPicking(
        pickerId: _picker?.pickerId,
        meters: _picker?.meters ?? 0,
        start: _startPicking,
        stop: _stopPicking,
      ),
      latest: _targetNow,
    );
  }

  BattleMapTarget? _targetNow() {
    if (!mounted) return null;

    final acting = _actingToken;
    return _targetOf(acting, _turnStartOf(acting));
  }

  @override
  Widget build(BuildContext context) {
    final characterId = widget.characterId;
    final actor = characterId == null
        ? const BattleMapActor.gameMaster()
        : BattleMapActor.hero(characterId);

    return LayoutBuilder(
      builder: (context, constraints) => ListenableBuilder(
        listenable: Listenable.merge([controller, _activeToken]),
        builder: (context, field) => Scaffold(
          appBar: _buildAppBar(context, actor, constraints.maxWidth),
          body: field,
        ),
        child: _buildField(context, actor),
      ),
    );
  }

  // The initiative order is in the middle of the bar. On a narrow screen it
  // takes the place of the title too, and on a phone a row of its own.
  AppBar _buildAppBar(
    BuildContext context,
    BattleMapActor actor,
    double width,
  ) {
    final characterId = widget.characterId;
    final hasOrder = controller.map.encounter != null;
    final strip = !hasOrder && widget.initiative == null
        ? null
        : InitiativeStrip(
            controller: controller,
            characterId: characterId,
            activeTokenId: _activeTokenId,
            targetTokenId: _gmTargetId,
            onTokenTap: _tapInOrder,
            button: widget.initiative,
            onEndTurn: widget.onEndTurn,
            onRewind: widget.onRewind,
            isWide: !hasOrder || width >= _wideWidth,
          );
    final isInBar = width >= _narrowWidth;
    final isTitled = !hasOrder || !isInBar || width >= _titledWidth;

    return AppBar(
      backgroundColor: AppColors.background,
      // The title is beside the button, so the order stands in the middle.
      leadingWidth: isTitled ? _titleWidth : null,
      leading: Row(
        children: [
          SizedBox(
            width: kToolbarHeight,
            child: BackButton(onPressed: widget.onClose),
          ),
          if (isTitled) ...[
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                context.l10n.battleMap,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ],
      ),
      centerTitle: true,
      toolbarHeight: InitiativeStrip.height,
      title: isInBar ? strip : null,
      bottom: strip == null || isInBar
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(InitiativeStrip.height),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _side),
                child: Center(child: strip),
              ),
            ),
      actions: [
        ...characterId == null
            ? _gameMasterActions(context, actor)
            : [_heroButton(context, characterId, actor)],
        const SizedBox(width: 8),
      ],
    );
  }

  // The same as a tap on the token on the field.
  void _tapInOrder(BattleMapToken token) {
    if (_area != null) return _pickAreaToken(token);
    if (_picker != null) return _pick(token, _actingToken);
    if (widget.roster != null) return _tapAsGameMaster(token.id);

    _setActive(_activeTokenId == token.id ? null : token.id);
  }

  Widget _buildField(BuildContext context, BattleMapActor actor) {
    final roster = widget.roster;
    final status = widget.status;
    final turnControls = widget.turnControls;
    final actionPanelOf = widget.actionPanelOf;

    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth =
                ((constraints.maxWidth * _panelsShare -
                            _side -
                            BattleMapActionTabs.spacing * 2) /
                        BattleMapActionTabs.costs.length)
                    .clamp(_panelMinWidth, _panelMaxWidth);

            return ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final acting = _actingToken;
                final turnStart = _turnStartOf(acting);
                final target = _targetOf(acting, turnStart);
                final area = acting == null ? null : _area;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    BattleMapView(
                      controller: controller,
                      actor: actor,
                      activeTokenId: _activeTokenId,
                      onActiveChanged: _setActive,
                      onTokenTap: roster == null ? null : _tapAsGameMaster,
                      targetTokenId: _gmTargetId,
                      targetNumbers: {
                        for (final (index, id) in _secondaryIds.indexed)
                          id: index + 2,
                      },
                      onPick: area != null
                          ? _pickAreaToken
                          : _picker == null
                          ? null
                          : (token) => _pick(token, acting),
                      onCellPick: area == null ? null : _pickAreaCell,
                      pickZone: switch ((_picker, target)) {
                        _ when area != null => (
                          center: acting!.cell,
                          meters: area.metersToPick ?? 0,
                          isHelpful: area.isHelpful,
                        ),
                        (final picker?, final target?) => (
                          center: target.cell,
                          meters: picker.meters,
                          isHelpful: false,
                        ),
                        _ => null,
                      },
                      areaCells: area == null
                          ? const {}
                          : area.cellsOn(controller.map, acting!),
                      areaTokenIds: area == null
                          ? null
                          : {
                              for (final token in area.targetsOn(
                                controller.map,
                                acting!,
                              ))
                                token.id,
                            },
                      areaMainId: area?.mainOn(controller.map, acting!)?.id,
                      actingTokenId: acting?.id,
                      moveAllowance: widget.moveAllowance,
                      onWalked: widget.onWalked,
                      // Gone with the panel, even if the mouse never
                      // left the action.
                      reach: _opened == null ? null : _reach,
                      turnStart: turnStart,
                      coveredLeft: roster == null ? 0 : BattleMapGmPanel.width,
                      coveredBottom: _tabsHeight,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // No lower than the tabs, so what is in it
                              // can scroll.
                              if (status != null)
                                Positioned(
                                  // Beside the handle of the hidden list.
                                  left: roster == null
                                      ? _side
                                      : SideDrawer.handleSize.width + 8,
                                  top: 8,
                                  bottom: 8,
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: status,
                                  ),
                                ),
                              // Over the field, as they rise out of the tabs.
                              if (actionPanelOf != null)
                                Positioned(
                                  left: _side,
                                  right: _side,
                                  top: 8,
                                  bottom: 0,
                                  child: BattleMapActionPanels(
                                    width: panelWidth,
                                    opened: _opened,
                                    // A panel on its way down is not heard.
                                    panelOf: (cost) => actionPanelOf(
                                      cost,
                                      (zones) {
                                        if (_opened == cost) {
                                          _reach.value = zones;
                                        }
                                      },
                                      target,
                                      acting == null ? null : _startArea,
                                    ),
                                  ),
                                ),
                              if (area == null)
                                Positioned(
                                  right: _side,
                                  bottom: 0,
                                  child: ZoneControls(
                                    map: controller.map,
                                    actor: actor,
                                    onRemove: (zone) => controller.perform(
                                      RemoveSpellEffects(zone.castId),
                                      by: actor,
                                    ),
                                    onIgnite: (zone) => controller.perform(
                                      IgniteSpellZone(zone.castId),
                                      by: actor,
                                    ),
                                    pointsOf: widget.casts?.pointsOf,
                                    onDismissForPoints: (zone) => widget.casts
                                        ?.dismissForPoints(zone, by: actor),
                                  ),
                                ),
                              if (area != null) _buildAreaBar(area, acting!),
                            ],
                          ),
                        ),
                        // The field goes on under it.
                        if (turnControls != null || actionPanelOf != null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Close under the panels, which rise out of them.
                              if (actionPanelOf != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: _side,
                                    bottom: 8,
                                  ),
                                  child: BattleMapActionTabRow(
                                    opened: _opened,
                                    onToggle: _toggle,
                                  ),
                                ),
                              Expanded(
                                child: Padding(
                                  // The handle of the roll history is at the right
                                  // edge here.
                                  padding: EdgeInsets.fromLTRB(
                                    _side,
                                    8,
                                    _side + SideDrawer.handleSize.width,
                                    8,
                                  ),
                                  child:
                                      turnControls ?? const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
        // Over the field, so the field stays still when the panel hides.
        if (roster != null)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: SideDrawer(
              side: DrawerSide.left,
              isOpen: _isGmPanelOpen,
              onToggle: () => setState(() => _isGmPanelOpen = !_isGmPanelOpen),
              hideTooltip: context.l10n.battleMapHideList,
              showTooltip: context.l10n.battleMapShowList,
              child: BattleMapGmPanel(
                controller: controller,
                roster: roster,
                activeTokenId: _activeTokenId,
                onSelect: (index) => _openNpc(roster, index),
                targetTokenId: _gmTargetId,
                onActivate: _setActive,
              ),
            ),
          ),
      ],
    );
  }

  // Beside the open list of the game master, which lies over the field.
  Widget _buildAreaBar(AreaPick area, BattleMapToken caster) {
    final hasPanel = widget.roster != null && _isGmPanelOpen;

    return Positioned(
      left: hasPanel ? BattleMapGmPanel.width + _side : _side,
      right: _side,
      bottom: 0,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AreaPickBar.maxWidth),
          child: AreaPickBar(
            pick: area,
            map: controller.map,
            caster: caster,
            onCancel: _closeArea,
            onCast: () => _castArea(area, caster),
          ),
        ),
      ),
    );
  }

  Widget _heroButton(
    BuildContext context,
    String characterId,
    BattleMapActor actor,
  ) {
    final l10n = context.l10n;
    final token = controller.map.heroToken(characterId);

    if (token != null) {
      return OutlinedButton(
        onPressed: () =>
            controller.perform(RemoveBattleMapToken(token.id), by: actor),
        child: Text(l10n.battleMapLeave),
      );
    }

    final name = widget.characterName.trim();

    return FilledButton(
      onPressed: () => controller.perform(
        AddBattleMapToken(
          kind: BattleMapTokenKind.hero,
          sourceId: characterId,
          name: name.isEmpty ? l10n.unnamedCharacter : name,
          hasMana: widget.hasMana,
        ),
        by: actor,
      ),
      child: Text(l10n.battleMapEnter),
    );
  }

  Future<void> _clearMap(BattleMapActor actor) async {
    final l10n = context.l10n;
    final isConfirmed = await confirmAction(
      context,
      title: l10n.battleMapClearTitle,
      question: [
        l10n.battleMapClearQuestion,
        if (controller.map.encounter != null) l10n.battleMapClearFight,
      ].join(' '),
      confirmLabel: l10n.battleMapClearConfirm,
      confirmKey: 'battle-map-clear-confirm',
    );
    if (isConfirmed && mounted) {
      controller.perform(const ClearBattleMap(), by: actor);
    }
  }

  List<Widget> _gameMasterActions(
    BuildContext context,
    BattleMapActor actor,
  ) => [
    IconButton(
      tooltip: context.l10n.battleMapClear,
      icon: const Icon(Icons.layers_clear_outlined),
      onPressed: controller.map.tokens.isEmpty ? null : () => _clearMap(actor),
    ),
  ];
}
