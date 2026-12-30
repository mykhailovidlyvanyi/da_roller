//lib/widgets/battle_map/battle_map_view.dart

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/services/spell_effect_service.dart';
import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/battle_map_zones.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// The field with its tokens. The wheel zooms, dragging the field moves it
// and dragging a token of [actor] moves the token. A tap of a hero on any
// token, theirs or not, makes it active, and a tap on it again makes none
// active. For the game master a tap makes the token the target and a double
// tap makes it active. A tap on the field takes both back. The token taken in
// hand becomes the active one.
class BattleMapView extends StatefulWidget {
  final BattleMapController controller;
  final BattleMapActor actor;

  // The token that acts on this screen: the hero's own, or the NPC the game
  // master acts with. The zones of its actions are lit around it, and only its
  // moves cost metres.
  final String? actingTokenId;

  // How far the token that acts can walk now. Null while nobody counts: the way shows
  // only its length then.
  final MoveAllowance? moveAllowance;

  // Called with the metres of every move of the token that acts, once the move
  // stands for the whole table.
  final ValueChanged<int>? onWalked;

  // The zones of an action around the token that acts, see
  // ActionReachService, shown as lit hexagons. Null or empty shows none.
  final ValueListenable<List<ReachZone>>? reach;

  // Where the token that acts stood when the turn started, for the zones
  // that count from there. The zones show only with it.
  final HexCell? turnStart;

  // Seen only on this screen: everyone at the table chooses their own.
  final String? activeTokenId;
  final ValueChanged<String?> onActiveChanged;

  // Called with the id of a tapped token in place of making it active, on each
  // tap of a double one too. Null for a hero, whose taps only do that.
  final ValueChanged<String>? onTokenTap;

  // Of the token the game master acts against, see BattleMapTokenMark. Null
  // for a hero.
  final String? targetTokenId;

  // The place of tokens among the targets of a spell, by token id, shown in
  // a badge, see BattleMapTokenView.targetNumber.
  final Map<String, int> targetNumbers;

  // While it is set, a tap on a token picks it for a spell instead of making
  // it active, see SecondaryTargetPicking and AreaPick.
  final ValueChanged<BattleMapToken>? onPick;

  // The same for a tap on the field, for a spell with an area.
  final ValueChanged<HexCell>? onCellPick;

  // Where the picked tokens can stand or the area can be placed, lit as a zone
  // around [center].
  final ({HexCell center, int meters, bool isHelpful})? pickZone;

  // The hexagons a spell being cast covers.
  final Set<HexCell> areaCells;

  // The tokens it works on, which alone have a ring then. Null while no spell is
  // being placed.
  final Set<String>? areaTokenIds;

  // The one among them the area is around, for a spell with a main target. It and
  // the others are marked apart then.
  final String? areaMainId;

  // The width something over the view covers on the left when it first shows:
  // the whole field starts beside it.
  final double coveredLeft;

  // The same for the height covered at the bottom.
  final double coveredBottom;

  const BattleMapView({
    super.key,
    required this.controller,
    required this.actor,
    required this.activeTokenId,
    required this.onActiveChanged,
    this.onTokenTap,
    this.targetTokenId,
    this.actingTokenId,
    this.moveAllowance,
    this.onWalked,
    this.reach,
    this.turnStart,
    this.targetNumbers = const {},
    this.onPick,
    this.onCellPick,
    this.pickZone,
    this.areaCells = const {},
    this.areaTokenIds,
    this.areaMainId,
    this.coveredLeft = 0,
    this.coveredBottom = 0,
  });

  @override
  State<BattleMapView> createState() => _BattleMapViewState();
}

class _BattleMapViewState extends State<BattleMapView> {
  static const _tokenSize = 44.0;
  static const _labelWidth = 420.0;

  // Empty space around the field it can be moved into.
  static const _margin = 600.0;

  // Set once the size of the view is known, so the whole field shows first.
  TransformationController? _transformation;

  // The token being dragged and where its middle is now.
  ({String tokenId, Offset center})? _drag;

  @override
  void dispose() {
    _transformation?.dispose();
    super.dispose();
  }

  TransformationController _fitTo(Size view) {
    final map = HexLayout.mapSize;
    final left = widget.coveredLeft;
    final width = view.width - left;
    final height = view.height - widget.coveredBottom;
    final scale = min(width / map.width, height / map.height) * 0.96;

    // All three axes, as the zoom is read from the largest of them.
    return TransformationController(
      Matrix4.translationValues(
        left + (width - map.width * scale) / 2,
        (height - map.height * scale) / 2,
        0,
      )..scaleByDouble(scale, scale, scale, 1),
    );
  }

  void _tapToken(BattleMapToken token) {
    final onPick = widget.onPick;
    if (onPick != null) return onPick(token);

    final onTokenTap = widget.onTokenTap;
    if (onTokenTap != null) return onTokenTap(token.id);

    widget.onActiveChanged(widget.activeTokenId == token.id ? null : token.id);
  }

  void _tapField(Offset point) {
    final onCellPick = widget.onCellPick;
    if (onCellPick != null) return onCellPick(HexLayout.cellAt(point));

    _clearActive();
  }

  void _clearActive() {
    if (widget.activeTokenId != null || widget.targetTokenId != null) {
      widget.onActiveChanged(null);
    }
  }

  // The game master moves anyone without changing who acts and against whom.
  bool _takesActive(BattleMapToken token) {
    final activeId = widget.activeTokenId;
    if (!widget.actor.isGameMaster) return activeId != token.id;

    return widget.targetTokenId == null &&
        (activeId == null || widget.controller.map.tokenById(activeId) == null);
  }

  void _startDrag(BattleMapToken token) {
    if (_takesActive(token)) widget.onActiveChanged(token.id);
    setState(() {
      _drag = (tokenId: token.id, center: HexLayout.centerOf(token.cell));
    });
  }

  void _updateDrag(DragUpdateDetails details) {
    final drag = _drag;
    if (drag == null) return;

    setState(() {
      _drag = (tokenId: drag.tokenId, center: drag.center + details.delta);
    });
  }

  // A refused move leaves the token where it stood, so it slides back.
  void _endDrag() {
    final drag = _drag;
    if (drag == null) return;

    final map = widget.controller.map;
    final from = map.tokenById(drag.tokenId)?.cell;
    final to = HexLayout.cellAt(drag.center);
    final isClosed =
        from != to &&
        BattleMap.contains(to) &&
        map.tokenAt(to) == null &&
        map.zonesClosing(to, drag.tokenId).isNotEmpty;

    setState(() => _drag = null);
    if (isClosed) {
      // The same words for all, or they would tell of a hidden zone.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.battleMapClosedBeforeFight)),
        );
      return;
    }
    final onWalked = _acts(drag.tokenId) ? widget.onWalked : null;
    widget.controller.perform(
      MoveBattleMapToken(tokenId: drag.tokenId, to: to),
      by: widget.actor,
      // Another device may get to the hexagon first: then nobody walked.
      onSettled: (isMoved, before) {
        // Not always where it stood on the screen: a move before this one may
        // have been refused.
        final start = before?.tokenById(drag.tokenId)?.cell ?? from;
        if (isMoved && start != null) {
          onWalked?.call(BattleMap.metersBetween(start, to));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => InteractiveViewer(
        transformationController: _transformation ??= _fitTo(
          constraints.biggest,
        ),
        constrained: false,
        boundaryMargin: const EdgeInsets.all(_margin),
        minScale: 0.2,
        maxScale: 3,
        child: SizedBox.fromSize(
          size: HexLayout.mapSize,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => _buildField(context),
          ),
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context) {
    final map = widget.controller.map;
    final drag = _drag;
    // Null too when the dragged token has just been taken off the map.
    final dragged = drag == null ? null : map.tokenById(drag.tokenId);
    final hero = map.tokens.firstWhereOrNull((token) => _acts(token.id));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTapUp: (details) => _tapField(details.localPosition),
            child: const RepaintBoundary(
              child: CustomPaint(painter: BattleMapGridPainter()),
            ),
          ),
        ),
        if (visibleZones(map, widget.actor) case final zones
            when zones.isNotEmpty)
          Positioned.fill(
            child: BattleMapZones(map: map, zones: zones),
          ),
        if ((widget.reach, hero, widget.turnStart) case (
          final reach?,
          final hero?,
          final turnStart?,
        ))
          Positioned.fill(child: _buildReach(reach, hero, turnStart)),
        if (widget.pickZone case final zone?)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                key: const ValueKey('map-pick-zone'),
                painter: BattleMapReachPainter(
                  hero: zone.center,
                  turnStart: zone.center,
                  zones: [
                    ReachZone(
                      zone.isHelpful
                          ? ReachKind.farSupport
                          : ReachKind.farAttack,
                      zone.meters,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (widget.areaCells.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                key: const ValueKey('map-area'),
                painter: BattleMapAreaPainter(
                  cells: widget.areaCells,
                  isHelpful: widget.pickZone?.isHelpful ?? false,
                ),
              ),
            ),
          ),
        if (drag != null && dragged != null)
          Positioned.fill(child: _buildMove(map, dragged, drag.center)),
        for (final token in map.tokens)
          if (token.id != dragged?.id)
            _buildToken(token, HexLayout.centerOf(token.cell)),
        // On top of the others.
        if (drag != null && dragged != null) ...[
          _buildToken(dragged, drag.center, isDragged: true),
          _buildDistance(context, map, dragged, drag.center),
        ],
      ],
    );
  }

  bool _acts(String tokenId) => tokenId == widget.actingTokenId;

  // What pays for a way of [meters] of the token.
  List<MoveStretch> _paidBy(BattleMapToken token, int meters) => _acts(token.id)
      ? widget.moveAllowance?.stretchesOf(meters) ?? const []
      : const [];

  Widget _buildReach(
    ValueListenable<List<ReachZone>> reach,
    BattleMapToken hero,
    HexCell turnStart,
  ) {
    return IgnorePointer(
      child: ValueListenableBuilder(
        valueListenable: reach,
        builder: (context, zones, _) => zones.isEmpty
            ? const SizedBox.shrink()
            : CustomPaint(
                key: const ValueKey('map-reach'),
                painter: BattleMapReachPainter(
                  hero: hero.cell,
                  turnStart: turnStart,
                  zones: zones,
                ),
              ),
      ),
    );
  }

  // Whether the token can be put down on [to], as far as this player knows: a zone
  // hidden from them is not given away. Its own hexagon is fine: it just stays.
  bool _canStand(BattleMap map, BattleMapToken token, HexCell to) {
    final other = map.tokenAt(to);
    if (other != null) return other.id == token.id;

    final known = visibleZones(map, widget.actor);
    return BattleMap.contains(to) &&
        !map.zonesClosing(to, token.id).any(known.contains);
  }

  static Color _colorOf(MoveStep step) => step == MoveStep.over
      ? AppColors.mapTooFar
      : step.isRun
      ? AppColors.mapRun
      : AppColors.mapMove;

  // The way in the colours of the actions that pay for its parts.
  List<WayStretch> _stretches(BattleMapToken token, int meters) {
    final stretches = _paidBy(token, meters);
    if (stretches.isEmpty) return const [(end: 1, color: AppColors.mapMove)];

    return [
      for (final (:step, :end) in stretches)
        (end: min(1, end / meters), color: _colorOf(step)),
    ];
  }

  // What the way takes out of the turn, each action in its own colour.
  static TextSpan _costOf(AppLocalizations l10n, List<MoveStretch> stretches) {
    final steps = [for (final stretch in stretches) stretch.step];

    TextSpan part(MoveStep step, String text) => TextSpan(
      text: text,
      style: TextStyle(color: _colorOf(step)),
    );

    if (steps.last == MoveStep.over) {
      return part(MoveStep.over, l10n.moveCostOver);
    }
    if (steps case [MoveStep.major, MoveStep.minor]) {
      return part(MoveStep.minor, l10n.moveCostMajorAndMinor);
    }

    return TextSpan(
      children: [
        for (final (index, step) in steps.indexed) ...[
          if (index > 0) const TextSpan(text: ' + '),
          part(step, switch (step) {
            MoveStep.runGoesOn => l10n.moveCostRunGoesOn,
            MoveStep.moveGoesOn => l10n.moveCostMoveGoesOn,
            MoveStep.runInstead => l10n.moveCostRunInstead,
            MoveStep.major => l10n.moveCostMajor,
            MoveStep.minor => l10n.moveCostMinor,
            MoveStep.over => l10n.moveCostOver,
          }),
        ],
      ],
    );
  }

  Widget _buildMove(BattleMap map, BattleMapToken token, Offset center) {
    final to = HexLayout.cellAt(center);

    return IgnorePointer(
      child: CustomPaint(
        painter: BattleMapMovePainter(
          from: token.cell,
          to: to,
          stretches: _canStand(map, token, to)
              ? _stretches(token, BattleMap.metersBetween(token.cell, to))
              : const [(end: 1, color: AppColors.mapTooFar)],
        ),
      ),
    );
  }

  // Everybody sees which spells work on the token. What they change only the sheet
  // tells.
  Set<String> _spellNamesOn(BattleMapToken token) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return {
      for (final one in SpellEffectService.effectsOn(
        widget.controller.map,
        token.id,
      ))
        if (findSpellById(one.effect.spellId) case final spell?)
          getSpellName(spell, languageCode),
    };
  }

  Widget _buildToken(
    BattleMapToken token,
    Offset center, {
    bool isDragged = false,
  }) {
    final areaTokenIds = widget.areaTokenIds;
    final areaMark = switch (widget.areaMainId) {
      final mainId? when areaTokenIds?.contains(token.id) ?? false =>
        token.id == mainId
            ? BattleMapTokenMark.target
            : BattleMapTokenMark.secondaryTarget,
      _ => null,
    };
    final spellNames = _spellNamesOn(token);
    final view = BattleMapTokenView(
      token: token,
      size: _tokenSize,
      isActive:
          areaTokenIds?.contains(token.id) ?? token.id == widget.activeTokenId,
      showsHealth: widget.actor.isGameMaster,
      activeColor: areaTokenIds != null
          ? areaMark?.color ?? AppColors.mapTarget
          : widget.actor.isGameMaster
          ? BattleMapTokenView.gmActiveColorOf(token.kind)
          : AppColors.mapActive,
      targetNumber: widget.targetNumbers[token.id],
      hasSpells: spellNames.isNotEmpty,
      mark: widget.areaMainId != null
          ? areaMark
          : widget.actor.isGameMaster
          ? BattleMapTokenMark.of(
              token,
              activeTokenId: widget.activeTokenId,
              targetTokenId: widget.targetTokenId,
            )
          : null,
    );

    return AnimatedPositioned(
      key: ValueKey(token.id),
      duration: isDragged ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      left: center.dx - _tokenSize / 2,
      top: center.dy - _tokenSize / 2,
      child: Tooltip(
        message: [
          switch ((token.health, token.maxHealth)) {
            (final health?, final maxHealth?) when widget.actor.isGameMaster =>
              context.l10n.battleMapTokenHealth(token.label, health, maxHealth),
            _ => token.label,
          },
          ...spellNames,
        ].join('\n'),
        child: widget.actor.controls(token)
            ? MouseRegion(
                cursor: isDragged
                    ? SystemMouseCursors.grabbing
                    : SystemMouseCursors.grab,
                child: GestureDetector(
                  // Or the token would lag behind the pointer by the way it
                  // takes to tell a drag from a tap.
                  dragStartBehavior: DragStartBehavior.down,
                  onPanStart: (_) => _startDrag(token),
                  onPanUpdate: _updateDrag,
                  onPanEnd: (_) => _endDrag(),
                  onTap: () => _tapToken(token),
                  child: view,
                ),
              )
            : MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _tapToken(token),
                  child: view,
                ),
              ),
      ),
    );
  }

  // The length of the way, and under it the action it takes.
  Widget _buildDistance(
    BuildContext context,
    BattleMap map,
    BattleMapToken token,
    Offset center,
  ) {
    final l10n = context.l10n;
    final to = HexLayout.cellAt(center);
    final meters = BattleMap.metersBetween(token.cell, to);
    final stretches = _canStand(map, token, to)
        ? _paidBy(token, meters)
        : const <MoveStretch>[];

    // As large on the screen at any zoom.
    final zoom = _transformation?.value.getMaxScaleOnAxis() ?? 1;

    return Positioned(
      left: center.dx - _labelWidth / 2,
      bottom: HexLayout.mapSize.height - center.dy + _tokenSize / 2 + 6,
      width: _labelWidth,
      child: IgnorePointer(
        child: Transform.scale(
          scale: 1 / zoom,
          alignment: Alignment.bottomCenter,
          child: Center(
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.overlay,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.battleMapDistance(meters),
                      maxLines: 1,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (stretches.isNotEmpty)
                      Text.rich(
                        _costOf(l10n, stretches),
                        maxLines: 1,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
