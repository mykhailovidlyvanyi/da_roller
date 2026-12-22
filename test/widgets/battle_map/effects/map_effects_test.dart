import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/effects_lab_controller.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/screens/effects_lab_screen.dart';
import 'package:da_roller/widgets/battle_map/effects/fireball_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/hex_area.dart';
import 'package:da_roller/widgets/battle_map/effects/inferno_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/lightning_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effects_controller.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effects_layer.dart';
import 'package:da_roller/widgets/battle_map/effects/particle_field.dart';
import 'package:da_roller/widgets/battle_map/effects/projectile_effect.dart';

const _frame = Duration(milliseconds: 16);

void main() {
  late MapEffectsController effects;

  Future<void> pumpLayer(WidgetTester tester) async {
    effects = MapEffectsController(vsync: tester, random: Random(1));
    addTearDown(effects.dispose);
    await tester.pumpWidget(MapEffectsLayer(controller: effects));
  }

  Future<void> pumpFor(WidgetTester tester, double seconds) async {
    for (var i = 0; i < seconds * 1000 / _frame.inMilliseconds; i++) {
      await tester.pump(_frame);
    }
  }

  testWidgets('A fireball hits once, when it gets there', (tester) async {
    await pumpLayer(tester);
    var hits = 0;
    final fireball = FireballEffect(
      from: Offset.zero,
      to: const Offset(400, 0),
      onHit: () => hits++,
    );
    effects.play(fireball);

    await pumpFor(tester, fireball.flightSeconds - 0.1);
    expect(hits, 0);

    await pumpFor(tester, 0.2);
    expect(hits, 1);

    await pumpFor(tester, 4);
    expect(hits, 1);
  });

  testWidgets('An inferno hits once, after the warning', (tester) async {
    await pumpLayer(tester);
    var hits = 0;
    effects.play(
      InfernoEffect(cell: const HexCell(10, 10), onHit: () => hits++),
    );

    await pumpFor(tester, 0.6);
    expect(hits, 0);

    await pumpFor(tester, 8);
    expect(hits, 1);
  });

  testWidgets('The clock stops when the effects are over', (tester) async {
    await pumpLayer(tester);
    effects.play(InfernoEffect(cell: const HexCell(10, 10), seconds: 1));

    await pumpFor(tester, 2);
    expect(tester.binding.hasScheduledFrame, isTrue);

    await pumpFor(tester, 6);
    expect(effects.isPlaying, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('The calm style takes fewer particles and does not shake', (
    tester,
  ) async {
    await pumpLayer(tester);

    Future<int> particlesOf(MapEffectStyle style) async {
      effects.clear();
      effects.scene.style = style;
      effects.play(InfernoEffect(cell: const HexCell(10, 10)));
      await pumpFor(tester, 1.2);
      return effects.scene.particles.length;
    }

    final bright = await particlesOf(MapEffectStyle.bright);
    expect(effects.scene.shake, greaterThan(0));

    final calm = await particlesOf(MapEffectStyle.calm);
    expect(effects.scene.shake, 0);
    expect(calm, lessThan(bright / 2));

    effects.clear();
  });

  test('The trail of a fireball is as thick at any frame rate', () {
    int trailAt(int framesPerSecond) {
      final scene = MapEffectScene(random: Random(1));
      final fireball = FireballEffect(
        from: Offset.zero,
        to: const Offset(2000, 0),
      );
      for (var i = 0; i < framesPerSecond; i++) {
        fireball.step(1 / framesPerSecond, scene);
      }
      return scene.particles.length;
    }

    expect(trailAt(120), closeTo(trailAt(60), 2));
  });

  test('A full field drops new particles', () {
    final field = ParticleField();
    for (var i = 0; i < ParticleField.capacity + 10; i++) {
      field.add(
        Particle(at: Offset.zero, life: 1, size: 1, ramp: ParticleRamp.fire),
      );
    }

    expect(field.length, ParticleField.capacity);
  });

  test('A strip is a line of neighbours in every direction', () {
    const from = HexCell(12, 9);

    for (var column = 6; column <= 18; column++) {
      for (var row = 3; row <= 15; row++) {
        final to = HexCell(column, row);
        if (to == from) continue;

        final strip = HexArea.strip(from, to, 4);
        expect(
          [for (final cell in strip) cell.distanceTo(from)],
          [1, 2, 3, 4],
          reason: '$to',
        );
      }
    }
  });

  testWidgets('Chain lightning gets to its targets in turn', (tester) async {
    await pumpLayer(tester);
    final hits = <int>[];
    effects.play(
      LightningEffect(
        from: Offset.zero,
        targets: const [Offset(100, 0), Offset(200, 0), Offset(300, 0)],
        onHit: hits.add,
      ),
    );

    await pumpFor(tester, 0.1);
    expect(hits, [0]);

    await pumpFor(tester, 3);
    expect(hits, [0, 1, 2]);
  });

  testWidgets('A missed weapon lands off the target', (tester) async {
    const target = Offset(300, 0);

    ProjectileEffect shot({required bool isHit}) => ProjectileEffect(
      kind: ProjectileKind.arrow,
      from: Offset.zero,
      to: target,
      isHit: isHit,
    );

    expect(shot(isHit: true).landing, target);
    expect((shot(isHit: false).landing - target).distance, greaterThan(22));
  });

  testWidgets('The fight stays in the middle when the screen changes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: EffectsLabScreen()));

    for (final size in const [Size(100, 400), Size(390, 844), Size(844, 700)]) {
      tester.view.physicalSize = size;
      await tester.pump();
      await tester.pump();

      final map = tester.getRect(find.byType(InteractiveViewer));
      final enemy = find.byKey(const ValueKey('lab-token-npc-1'));
      expect(
        (tester.getCenter(enemy) - map.center).distance,
        lessThan(1),
        reason: '$size',
      );
    }
  });

  testWidgets('The lab plays every action to the end', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: EffectsLabScreen()));

    for (final action in LabAction.values) {
      await tester.tap(find.text(action.group.label));
      await tester.pump();
      final chip = find.widgetWithText(ChoiceChip, action.label);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await pumpFor(tester, 3);
      expect(tester.takeException(), isNull, reason: action.label);
    }
  });
}
