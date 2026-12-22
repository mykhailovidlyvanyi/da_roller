//lib/widgets/battle_map/effects/map_effects_controller.dart

import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';

// Plays the effects on the battle map. Its clock runs only while there is
// something to show.
//
// TODO: Bring the effects into the game; for now only the lab plays them, see
// main_effects_lab.dart:
// - put a MapEffectsLayer under and one above the tokens of BattleMapView;
// - play the effect of a weapon or a spell when its action is made. Its rolls
//   are made by then: the effect only shows their result, and never rolls when
//   it hits;
// - show over the token the damage dealt or the Health restored;
// - let Drain Life heal by all the damage dealt, even when the target had less
//   Health left, up to the maximum of the caster, and by 0 when no damage was
//   dealt;
// - send the action to the other players, so that everyone sees the effect;
// - keep the walking bomb on its token, with a test at the start of its turn
//   and a burst that the game master confirms;
// - let the player choose the calm style, and follow the setting of the device
//   that turns animations off;
// - remove the lab when it is no longer needed.
class MapEffectsController extends ChangeNotifier {
  // A frame that took longer moves the effects no further than this, so they
  // slow down instead of jumping.
  static const double _longestStep = 0.04;

  final MapEffectScene scene;
  final List<MapEffect> _effects = [];
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  // 1 is the usual speed.
  double speed = 1;

  MapEffectsController({required TickerProvider vsync, Random? random})
    : scene = MapEffectScene(random: random) {
    _ticker = vsync.createTicker(_onTick);
  }

  List<MapEffect> get effects => List.unmodifiable(_effects);

  bool get isPlaying =>
      _effects.isNotEmpty || !scene.particles.isEmpty || scene.shake > 0;

  // Where the map is thrown by the shake now.
  Offset get shakeOffset =>
      scene.shake == 0 ? Offset.zero : scene.inBox(scene.shake, scene.shake);

  void play(MapEffect effect) {
    _effects.add(effect);
    if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
    notifyListeners();
  }

  void clear() {
    for (final effect in _effects) {
      effect.dispose();
    }
    _effects.clear();
    scene.particles.clear();
    scene.shake = 0;
    _ticker.stop();
    notifyListeners();
  }

  void _onTick(Duration elapsed) {
    final seconds = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    final dt = min(seconds, _longestStep) * speed;

    // A copy: an effect that hits may start another one.
    for (final effect in [..._effects]) {
      effect.step(dt, scene);
    }
    _effects.removeWhere((effect) {
      if (effect.isDone) effect.dispose();
      return effect.isDone;
    });
    scene.step(dt);

    if (!isPlaying) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final effect in _effects) {
      effect.dispose();
    }
    scene.particles.dispose();
    super.dispose();
  }
}
