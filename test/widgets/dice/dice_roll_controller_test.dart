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
      expect(controller.modifier, 2);
      expect(controller.modifierLabel, 'STR');
      expect(controller.results, [null, null, null]);
      expect(controller.currentResult, isNull);

      rollStarted.complete([1, 2, 3]);
      await pending;
    });

    group('stunt points', () {
      Future<void> roll(
        DiceRollController controller,
        DiceRollType type, {
        int diceCount = 3,
      }) => controller.roll(DiceRoll(type: type, diceCount: diceCount));

      test('come from attacks and spellcasting', () async {
        for (final type in [DiceRollType.attack, DiceRollType.spellcasting]) {
          final controller = _controller((_) async => [2, 2, 5]);

          await roll(controller, type);

          expect(controller.stuntPoints, 5, reason: '$type');
          expect(controller.stuntRoll?.type, type);
        }
      });

      test('stay through rolls that cannot generate them', () async {
        var dice = [3, 3, 4];
        final controller = _controller((_) async => dice);

        await roll(controller, DiceRollType.attack);

        dice = [1, 1, 1];
        await roll(controller, DiceRollType.attribute);
        await roll(controller, DiceRollType.damage, diceCount: 3);
        await roll(controller, DiceRollType.simple3d6roll);

        expect(controller.stuntPoints, 4);
        expect(controller.stuntRoll?.type, DiceRollType.attack);
      });

      test('are replaced by a new roll that can generate them', () async {
        var dice = [3, 3, 4];
        final controller = _controller((_) async => dice);

        await roll(controller, DiceRollType.attack);

        dice = [1, 2, 3];
        await roll(controller, DiceRollType.spellcasting);

        expect(controller.stuntPoints, isNull);
        expect(controller.stuntRoll, isNull);

        dice = [6, 6, 2];
        await roll(controller, DiceRollType.attack);

        expect(controller.stuntPoints, 2);
        expect(controller.stuntRoll?.type, DiceRollType.attack);
      });

      test('are dropped by clearStunts until a new roll', () async {
        var dice = [3, 3, 4];
        final controller = _controller((_) async => dice);

        await roll(controller, DiceRollType.attack);
        controller.clearStunts();

        expect(controller.stuntPoints, isNull);
        expect(controller.stuntRoll, isNull);

        dice = [2, 2, 5];
        await roll(controller, DiceRollType.spellcasting);

        expect(controller.stuntPoints, 5);
      });

      test(
        'are hidden while a new roll that can generate them rolls',
        () async {
          final pending = Completer<List<int>>();
          var first = true;
          final controller = _controller((_) async {
            if (first) {
              first = false;
              return [3, 3, 4];
            }
            return pending.future;
          });

          await roll(controller, DiceRollType.attack);
          final rolling = roll(controller, DiceRollType.attack);

          expect(controller.stuntPoints, isNull);

          pending.complete([5, 5, 6]);
          await rolling;

          expect(controller.stuntPoints, 6);
        },
      );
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

    test('changing the skin keeps the shown roll', () async {
      final controller = _controller((_) async => [4, 4, 5]);
      final result = await controller.roll(
        const DiceRoll(
          type: DiceRollType.spellcasting,
          diceCount: 3,
          targetNumber: 12,
        ),
      );
      controller.onResultsChanged([4, 4, 5]);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.changeSkin(DiceSetSkin.dragon);

      expect(controller.skin.id, DiceSetSkin.dragon.id);
      expect(controller.results, [4, 4, 5]);
      expect(controller.currentResult, same(result));
      expect(controller.targetNumber, 12);
      expect(controller.stuntPoints, 5);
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
