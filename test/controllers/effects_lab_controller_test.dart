import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/controllers/effects_lab_controller.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/widgets/battle_map/effects/floating_text_effect.dart';
import 'package:da_roller/widgets/battle_map/effects/map_effects_controller.dart';

const _victim = 'npc-1';
const _neighbours = ['npc-2', 'npc-3'];

void main() {
  late MapEffectsController effects;
  late EffectsLabController lab;

  void setUpLab() {
    effects = MapEffectsController(vsync: const TestVSync(), random: Random(1));
    lab = EffectsLabController(effects: effects, random: Random(1));
    addTearDown(() {
      lab.dispose();
      effects.dispose();
    });
  }

  Future<void> play(WidgetTester tester, double seconds) async {
    for (var i = 0; i < seconds * 1000 / 16; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  int healthOf(String id) => lab.tokenById(id).health!;

  // Fails the test of the infected until the victim is dead.
  Future<void> failTests(WidgetTester tester) async {
    for (var i = 0; i < 20 && !lab.tokenById(_victim).isDefeated; i++) {
      lab.takeInfectedTurn(isPassed: false);
      await play(tester, 1.3);
    }
  }

  testWidgets('A hit takes Health and shows how much', (tester) async {
    setUpLab();
    lab.choose(LabAction.arrow);
    await play(tester, 0.6);

    final lost = 28 - healthOf(_victim);
    expect(lost, greaterThan(0));
    expect(
      effects.effects.whereType<FloatingTextEffect>().single.text,
      '-$lost',
    );
  });

  testWidgets('Numbers of quick hits do not cover each other', (tester) async {
    setUpLab();
    lab.choose(LabAction.lightning);
    await play(tester, 0.2);
    lab.repeat();
    await play(tester, 0.2);

    expect(
      [
        for (final text in effects.effects.whereType<FloatingTextEffect>())
          text.line,
      ],
      [0, 1],
    );
  });

  for (final weapon in [LabAction.arrow, LabAction.slash]) {
    testWidgets('A miss takes nothing: ${weapon.name}', (tester) async {
      setUpLab();
      lab.isMissing = true;
      lab.choose(weapon);
      await play(tester, 0.6);

      expect(lab.tokens.map((token) => token.health), [40, 28, 28, 28, 28, 28]);
      expect(
        effects.effects.whereType<FloatingTextEffect>().single.text,
        'Промах',
      );
    });
  }

  testWidgets('A weapon does not reach past its long range', (tester) async {
    setUpLab();
    lab.choose(LabAction.throwingAxe);
    await play(tester, 4);
    lab.castAt(lab.tokenById('npc-5').cell);

    expect(effects.effects, isEmpty);
    expect(lab.message, contains('дальність лише 8 м'));
  });

  testWidgets('Drained Health goes to the hero', (tester) async {
    setUpLab();
    lab.move(EffectsLabController.heroId, const HexCell(14, 11));
    lab.choose(LabAction.fireball);
    await play(tester, 3);
    final before = healthOf(EffectsLabController.heroId);
    final victimBefore = healthOf(_victim);
    expect(before, lessThan(40));

    lab.choose(LabAction.drainLife);
    await play(tester, 2);

    expect(
      healthOf(EffectsLabController.heroId),
      min(40, before + victimBefore - healthOf(_victim)),
    );
  });

  for (final action in [
    LabAction.arrow,
    LabAction.fireball,
    LabAction.iceMissile,
    LabAction.blizzard,
    LabAction.deathCloud,
  ]) {
    testWidgets('${action.name} keeps its dice when another action is chosen', (
      tester,
    ) async {
      setUpLab();
      lab.choose(action);
      await play(tester, 0.05);
      expect(healthOf(_victim), 28);

      // It has no dice of its own.
      lab.choose(LabAction.forceField);
      await play(tester, 1);

      expect(healthOf(_victim), lessThan(28));
    });
  }

  testWidgets('Drain Life heals only when it dealt damage', (tester) async {
    setUpLab();
    lab.move(EffectsLabController.heroId, const HexCell(14, 11));
    lab.choose(LabAction.fireball);
    await play(tester, 3);
    lab.choose(LabAction.drainLife);
    // The target is out of the fight before the spell gets to it.
    while (!lab.tokenById(_victim).isDefeated) {
      lab.choose(LabAction.lightning);
      await play(tester, 0.02);
    }
    final before = healthOf(EffectsLabController.heroId);
    expect(before, lessThan(40));
    await play(tester, 2);

    expect(healthOf(EffectsLabController.heroId), before);
  });

  testWidgets('A walking bomb bursts when its venom kills', (tester) async {
    setUpLab();
    lab.choose(LabAction.walkingBomb);
    await play(tester, 1);
    expect(lab.isInfected(_victim), isTrue);

    await failTests(tester);

    expect(lab.tokenById(_victim).isDefeated, isTrue);
    for (final id in _neighbours) {
      expect(healthOf(id), lessThan(28));
      expect(lab.isInfected(id), isFalse);
    }
    expect(healthOf('npc-5'), 28);
  });

  testWidgets('A passed test cures the infected', (tester) async {
    setUpLab();
    lab.choose(LabAction.walkingBomb);
    await play(tester, 1);
    final before = healthOf(_victim);

    lab.takeInfectedTurn(isPassed: true);
    await play(tester, 1);

    expect(lab.isInfected(_victim), isFalse);
    expect(healthOf(_victim), before);
  });

  for (final (bomb, bursts) in [
    (LabAction.walkingBomb, false),
    (LabAction.virulentBomb, true),
  ]) {
    testWidgets('${bomb.name} killed by a weapon: bursts is $bursts', (
      tester,
    ) async {
      setUpLab();
      lab.choose(bomb);
      await play(tester, 1);
      for (var i = 0; i < 30 && !lab.tokenById(_victim).isDefeated; i++) {
        lab.choose(LabAction.arrow);
        await play(tester, 2);
      }

      expect(lab.tokenById(_victim).isDefeated, isTrue);
      for (final id in _neighbours) {
        expect(healthOf(id) < 28, bursts);
        expect(lab.isInfected(id), bursts);
      }
    });
  }

  testWidgets('An infection goes with its token', (tester) async {
    setUpLab();
    lab.choose(LabAction.walkingBomb);
    await play(tester, 1);
    lab.move(_victim, const HexCell(18, 14));

    expect(lab.tokenById(_victim).cell, const HexCell(18, 14));
    expect(lab.isInfected(_victim), isTrue);
  });
}
