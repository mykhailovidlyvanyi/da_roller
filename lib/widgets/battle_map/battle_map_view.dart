//lib/widgets/battle_map/battle_map_view.dart

import 'dart:math';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// The field with its tokens. The wheel zooms, dragging the field moves it
// and dragging a token of [actor] moves the token.
class BattleMapView extends StatefulWidget {
  final BattleMapController controller;
  final BattleMapActor actor;

  const BattleMapView({
    super.key,
    required this.controller,
    required this.actor,
  });

  @override
  State<BattleMapView> createState() => _BattleMapViewState();
}

class _BattleMapViewState extends State<BattleMapView> {
  static const _tokenSize = 44.0;
  static const _labelSize = Size(80, 26);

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
    final scale = min(view.width / map.width, view.height / map.height) * 0.96;

    // All three axes, as the zoom is read from the largest of them.
    return TransformationController(
      Matrix4.translationValues(
        (view.width - map.width * scale) / 2,
        (view.height - map.height * scale) / 2,
        0,
      )..scaleByDouble(scale, scale, scale, 1),
    );
  }

  void _startDrag(BattleMapToken token) {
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

    setState(() => _drag = null);
    widget.controller.perform(
      MoveBattleMapToken(
        tokenId: drag.tokenId,
        to: HexLayout.cellAt(drag.center),
      ),
      by: widget.actor,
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

    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: BattleMapGridPainter()),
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
          _buildDistance(context, dragged, drag.center),
        ],
      ],
    );
  }

  Widget _buildMove(BattleMap map, BattleMapToken token, Offset center) {
    final to = HexLayout.cellAt(center);
    final other = map.tokenAt(to);

    return IgnorePointer(
      child: CustomPaint(
        painter: BattleMapMovePainter(
          from: token.cell,
          to: to,
          isAllowed:
              BattleMap.contains(to) && (other == null || other.id == token.id),
        ),
      ),
    );
  }

  Widget _buildToken(
    BattleMapToken token,
    Offset center, {
    bool isDragged = false,
  }) {
    final view = BattleMapTokenView(token: token, size: _tokenSize);

    return AnimatedPositioned(
      key: ValueKey(token.id),
      duration: isDragged ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      left: center.dx - _tokenSize / 2,
      top: center.dy - _tokenSize / 2,
      child: Tooltip(
        message: token.label,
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
                  child: view,
                ),
              )
            : view,
      ),
    );
  }

  Widget _buildDistance(
    BuildContext context,
    BattleMapToken token,
    Offset center,
  ) {
    final distance = BattleMap.metersBetween(
      token.cell,
      HexLayout.cellAt(center),
    );

    // As large on the screen at any zoom.
    final zoom = _transformation?.value.getMaxScaleOnAxis() ?? 1;

    return Positioned(
      left: center.dx - _labelSize.width / 2,
      top: center.dy - _tokenSize / 2 - _labelSize.height - 6,
      width: _labelSize.width,
      height: _labelSize.height,
      child: IgnorePointer(
        child: Transform.scale(
          scale: 1 / zoom,
          alignment: Alignment.bottomCenter,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.overlay,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  context.l10n.battleMapDistance(distance),
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
