//lib/screens/effects_lab_screen.dart

import 'dart:math';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/effects_lab_controller.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effects_controller.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effects_layer.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// Tries the effects of the battle map and shows how long their frames take.
// Not a part of the app, see main_effects_lab.dart, so its texts are not
// translated.
class EffectsLabScreen extends StatefulWidget {
  const EffectsLabScreen({super.key});

  @override
  State<EffectsLabScreen> createState() => _EffectsLabScreenState();
}

class _EffectsLabScreenState extends State<EffectsLabScreen>
    with SingleTickerProviderStateMixin {
  static const double _tokenSize = 44;

  late final _effects = MapEffectsController(vsync: this);
  late final _lab = EffectsLabController(effects: _effects);
  final _times = ValueNotifier<_FrameTimes?>(null);
  final _view = TransformationController();
  final _random = Random();
  final List<FrameTiming> _frames = [];

  LabGroup _group = LabGroup.strikes;

  // The token under the finger and where its middle is now.
  ({String id, Offset center})? _drag;

  // The size the map was last centred for.
  Size? _placedFor;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onFrames);
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onFrames);
    _lab.dispose();
    _effects.dispose();
    _times.dispose();
    _view.dispose();
    super.dispose();
  }

  void _onFrames(List<FrameTiming> timings) {
    // The frames of a still map say nothing about the effects.
    if (!_effects.isPlaying) return;

    _frames.addAll(timings);
    _times.value = _FrameTimes.of(_frames);
  }

  // Counts the frames of [cast] from the start.
  void _measure(VoidCallback cast) {
    _frames.clear();
    _times.value = null;
    cast();
  }

  // The hero and the enemies in the middle of the screen, again when its size
  // changes: the first size a device gives is not always the final one.
  void _place(Size view) {
    if (view == _placedFor || view.isEmpty) return;

    _placedFor = view;
    // The map listens to the view, which cannot change while it is built.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _center(view);
    });
  }

  void _center(Size view) {
    final scale = (view.width / (15 * HexLayout.cellWidth)).clamp(0.35, 1.2);
    final center = HexLayout.centerOf(const HexCell(14, 10));
    _view.value = Matrix4.translationValues(
      view.width / 2 - center.dx * scale,
      view.height / 2 - center.dy * scale,
      0,
    )..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _lab,
          builder: (context, _) => Column(
            children: [
              _buildControls(),
              _buildTexts(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _place(constraints.biggest);

                    return InteractiveViewer(
                      transformationController: _view,
                      constrained: false,
                      minScale: 0.2,
                      maxScale: 3,
                      boundaryMargin: const EdgeInsets.all(400),
                      child: SizedBox.fromSize(
                        size: HexLayout.mapSize,
                        child: _buildMap(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        spacing: 6,
        children: [
          SegmentedButton<LabGroup>(
            showSelectedIcon: false,
            segments: [
              for (final group in LabGroup.values)
                ButtonSegment(value: group, label: Text(group.label)),
            ],
            selected: {_group},
            onSelectionChanged: (groups) =>
                setState(() => _group = groups.single),
          ),
          _buildRow([
            for (final action in LabAction.values)
              if (action.group == _group)
                ChoiceChip(
                  label: Text(action.label),
                  showCheckmark: false,
                  selected: action == _lab.action,
                  onSelected: (_) => _measure(() => _lab.choose(action)),
                ),
          ]),
          _buildRow([
            if (_group == LabGroup.weapons)
              FilterChip(
                label: const Text('Промах'),
                selected: _lab.isMissing,
                onSelected: (isMissing) {
                  setState(() => _lab.isMissing = isMissing);
                  _measure(_lab.repeat);
                },
              ),
            if (_group == LabGroup.states) ...[
              ActionChip(
                label: const Text('Бомба: провал тесту'),
                onPressed: () => _lab.takeInfectedTurn(isPassed: false),
              ),
              ActionChip(
                label: const Text('Бомба: успіх'),
                onPressed: () => _lab.takeInfectedTurn(isPassed: true),
              ),
            ],
            FilterChip(
              label: const Text('Стриманий'),
              selected: _effects.scene.style == MapEffectStyle.calm,
              onSelected: (isCalm) => setState(
                () => _effects.scene.style = isCalm
                    ? MapEffectStyle.calm
                    : MapEffectStyle.bright,
              ),
            ),
            FilterChip(
              label: const Text('Повільно'),
              selected: _effects.speed < 1,
              onSelected: (isSlow) =>
                  setState(() => _effects.speed = isSlow ? 0.3 : 1),
            ),
            ActionChip(label: const Text('Скинути бій'), onPressed: _lab.reset),
          ]),
        ],
      ),
    );
  }

  // One line that scrolls, so that the map keeps its place on a phone.
  Widget _buildRow(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: 8, children: chips),
  );

  Widget _buildTexts() {
    const style = TextStyle(fontSize: 12, color: AppColors.foreground);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          SizedBox(
            height: 34,
            child: Text(
              _lab.message,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: style,
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _times,
            builder: (context, times, _) => Text(
              [
                if (times == null)
                  'Кадр: -'
                else
                  'Кадр: ${times.average.toStringAsFixed(1)} мс, '
                      'найгірші 1% від ${times.worst.toStringAsFixed(1)} мс, '
                      'частинок ${_effects.scene.particles.length}',
                if (kDebugMode) '(debug)',
              ].join(' '),
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    final drag = _drag;

    return ListenableBuilder(
      listenable: _effects,
      builder: (context, child) =>
          Transform.translate(offset: _effects.shakeOffset, child: child),
      child: GestureDetector(
        onTapUp: (details) {
          final cell = HexLayout.cellAt(details.localPosition);
          if (BattleMap.contains(cell)) _measure(() => _lab.castAt(cell));
        },
        child: Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: BattleMapGridPainter()),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: BattleMapReachPainter(
                      hero: _lab.hero.cell,
                      turnStart: _lab.hero.cell,
                      zones: _lab.action.zones,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: MapEffectsLayer(controller: _effects, isGround: true),
            ),
            // The defeated lie under the others.
            for (final isDefeated in const [true, false])
              for (final token in _lab.tokens)
                if (token.isDefeated == isDefeated)
                  _buildToken(
                    token,
                    drag != null && drag.id == token.id
                        ? drag.center
                        : HexLayout.centerOf(token.cell),
                  ),
            Positioned.fill(child: MapEffectsLayer(controller: _effects)),
          ],
        ),
      ),
    );
  }

  Widget _buildToken(BattleMapToken token, Offset center) {
    return Positioned.fromRect(
      key: ValueKey('lab-token-${token.id}'),
      rect: Rect.fromCenter(
        center: center,
        width: _tokenSize,
        height: _tokenSize,
      ),
      child: GestureDetector(
        onPanStart: token.isDefeated
            ? null
            : (_) => setState(() => _drag = (id: token.id, center: center)),
        onPanUpdate: (details) {
          final drag = _drag;
          if (drag == null) return;

          setState(
            () => _drag = (id: drag.id, center: drag.center + details.delta),
          );
        },
        onPanEnd: (_) => _drop(),
        onPanCancel: () => setState(() => _drag = null),
        child: ListenableBuilder(
          listenable: _effects,
          builder: (context, child) {
            final jolt = _lab.joltOf(token.id) * 5;

            return Transform.translate(
              offset: Offset((_random.nextDouble() * 2 - 1) * jolt, 0),
              child: Transform.scale(
                scale: _lab.scaleOf(token.id),
                child: child,
              ),
            );
          },
          child: RepaintBoundary(
            child: BattleMapTokenView(token: token, showsHealth: true),
          ),
        ),
      ),
    );
  }

  void _drop() {
    final drag = _drag;
    if (drag == null) return;

    setState(() => _drag = null);
    _lab.move(drag.id, HexLayout.cellAt(drag.center));
  }
}

// How long the frames of an effect took, in milliseconds.
class _FrameTimes {
  final double average;

  // Only one frame in a hundred took longer.
  final double worst;

  const _FrameTimes({required this.average, required this.worst});

  factory _FrameTimes.of(List<FrameTiming> frames) {
    // The two threads work side by side: the slower one sets the pace.
    final times = [
      for (final frame in frames)
        max(
              frame.buildDuration.inMicroseconds,
              frame.rasterDuration.inMicroseconds,
            ) /
            1000,
    ]..sort();

    return _FrameTimes(
      average: times.reduce((a, b) => a + b) / times.length,
      worst: times[((times.length - 1) * 0.99).ceil()],
    );
  }
}
