// test/widgets/dice/dice_roll_controller_test.dart

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';

DiceRollController _controller(DiceRoller roller) {
  return DiceRollController(roller: roller, waitForPanel: () async {});
}

void main() {
  group('DiceRollController', () {
    test('starts with three empty dice and the classic skin', () {
      final controller = _controller((_) async => []);

      expect(controller.results, [null, null, null]);
      expect(controller.isRolling, isFalse);
      expect(controller.diceCount, 3);
      expect(controller.currentResult, isNull);
      expect(controller.skin.id, DiceSetSkin.classic.id);
    });

    test('returns the result created from the rolled dice', () async {
      final controller = _controller((_) async => [6, 6, 6]);

      final result = await controller.roll(
        const DiceRoll(type: DiceRollType.attributeGeneration, diceCount: 3),
      );

      expect(result?.diceResults, [6, 6, 6]);
      expect(result?.attributeValue, 4);
      expect(controller.currentResult, result);
      expect(controller.isRolling, isFalse);
    });

    test('passes every finished roll to onRolled', () async {
      final rolled = <int>[];
      final controller = DiceRollController(
        roller: (_) async => [2, 3, 4],
        waitForPanel: () async {},
        onRolled: (result) => rolled.add(result.total),
      );

      await controller.roll(
        const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      );

      expect(rolled, [9]);
    });

    test('prepares the panel for the roll before rolling', () async {
      final rollStarted = Completer<List<int>>();
      final controller = _controller((_) => rollStarted.future);

      final pending = controller.roll(
        const DiceRoll(
          type: DiceRollType.attack,
          diceCount: 3,
          modifier: 2,
          modifierLabel: 'STR',
        ),
      );

      expect(controller.isRolling, isTrue);
      expect(controller.isAttackRoll, isTrue);
      expect(controller.modifier, 2);
      expect(controller.modifierLabel, 'STR');
      expect(controller.results, [null, null, null]);
      expect(controller.currentResult, isNull);

      rollStarted.complete([1, 2, 3]);
      await pending;
    });

    test('keeps the extra modifier of the roll for the panel', () async {
      final controller = _controller((_) async => [1, 2, 3]);

      await controller.roll(
        const DiceRoll(
          type: DiceRollType.attribute,
          diceCount: 3,
          modifier: 1,
          modifierLabel: 'Attribute',
          extraModifier: 2,
          extraModifierLabel: 'Focus',
        ),
      );

      expect(controller.extraModifier, 2);
      expect(controller.extraModifierLabel, 'Focus');
      expect(controller.currentResult?.total, 9);
    });

    test('shows at least three dice and marks a single die roll', () async {
      final controller = _controller((_) async => [4]);

      await controller.roll(
        const DiceRoll(
          type: DiceRollType.simple1d6roll,
          diceCount: 1,
          targetDieIndex: 2,
        ),
      );

      expect(controller.diceCount, 1);
      expect(controller.results, hasLength(3));
      expect(controller.selectedSingleDieIndex, 2);
      expect(controller.modifier, isNull);
    });

    test('ignores a roll while another roll is in progress', () async {
      final firstRoll = Completer<List<int>>();
      var rolls = 0;
      final controller = _controller((_) {
        rolls++;
        return firstRoll.future;
      });

      const roll = DiceRoll(type: DiceRollType.simple2d6roll, diceCount: 2);
      final first = controller.roll(roll);

      expect(await controller.roll(roll), isNull);

      firstRoll.complete([3, 4]);
      expect((await first)?.diceResults, [3, 4]);
      expect(rolls, 1);
    });

    test('stops rolling and rethrows when the roll fails', () async {
      final controller = _controller((_) async => throw StateError('boom'));

      await expectLater(
        controller.roll(
          const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
        ),
        throwsStateError,
      );
      expect(controller.isRolling, isFalse);
    });

    test('changing the skin clears the shown roll', () async {
      final controller = _controller((_) async => [1, 2, 3]);
      await controller.roll(
        const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      );
      controller.onResultsChanged([1, 2, 3]);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.changeSkin(DiceSetSkin.dragon);

      expect(controller.skin.id, DiceSetSkin.dragon.id);
      expect(controller.results, [null, null, null]);
      expect(controller.currentResult, isNull);
      expect(notifications, 1);

      controller.changeSkin(DiceSetSkin.dragon);
      expect(notifications, 1);
    });

    test('follows the dice group callbacks', () {
      final controller = _controller((_) async => []);

      controller.onRollingChanged(true);
      controller.onResultsChanged([5, null, null]);

      expect(controller.isRolling, isTrue);
      expect(controller.results, [5, null, null]);
    });

    test('returns null when disposed during a roll', () async {
      final pendingRoll = Completer<List<int>>();
      final controller = _controller((_) => pendingRoll.future);

      final result = controller.roll(
        const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      );
      controller.dispose();
      pendingRoll.complete([1, 2, 3]);

      expect(await result, isNull);
    });
  });
}
