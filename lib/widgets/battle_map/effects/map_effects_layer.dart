//lib/widgets/battle_map/effects/map_effects_layer.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/widgets/battle_map/effects/map_effects_controller.dart';

// The effects on the battle map: one layer goes under the tokens, with
// [isGround], and one over them. Neither gets in the way of touches.
class MapEffectsLayer extends StatelessWidget {
  final MapEffectsController controller;
  final bool isGround;

  const MapEffectsLayer({
    super.key,
    required this.controller,
    this.isGround = false,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _EffectsPainter(controller, isGround)),
      ),
    );
  }
}

class _EffectsPainter extends CustomPainter {
  final MapEffectsController controller;
  final bool isGround;

  _EffectsPainter(this.controller, this.isGround) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final scene = controller.scene;

    for (final effect in controller.effects) {
      isGround
          ? effect.paintGround(canvas, scene)
          : effect.paint(canvas, scene);
    }
    if (!isGround) {
      scene.particles.paint(canvas, glows: scene.style.glows);
      for (final effect in controller.effects) {
        effect.paintTop(canvas, scene);
      }
    }
  }

  @override
  bool shouldRepaint(_EffectsPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.isGround != isGround;
}
