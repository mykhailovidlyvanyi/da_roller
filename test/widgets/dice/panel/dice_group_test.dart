//test/widgets/dice/panel/dice_group_test.dart

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/widgets/dice/panel/dice_group.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/widgets/dice/rendering/dice_3d.dart';

void main() {
  group('DiceGroup', () {
    testWidgets('starts with all dice unlocked', (tester) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DiceGroup(key: key)),
        ),
      );

      expect(key.currentState!.isRolling, false);
    });

    testWidgets('panel roll starts rolling all three dice', (tester) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DiceGroup(key: key)),
        ),
      );

      final roll = key.currentState!.roll(
        const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      );

      await tester.pump();

      expect(key.currentState!.isRolling, true);
      expect(key.currentState!.results, [null, null, null]);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await roll;
    });

    testWidgets('single roll affects only the selected die', (tester) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DiceGroup(key: key)),
        ),
      );

      final roll = key.currentState!.roll(
        const DiceRoll(
          type: DiceRollType.simple1d6roll,
          diceCount: 1,
          targetDieIndex: 1,
        ),
      );

      await tester.pump();

      expect(key.currentState!.isRolling, true);
      expect(key.currentState!.results, [null, null, null]);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await roll;

      expect(key.currentState!.isRolling, false);
      expect(key.currentState!.results[0], isNull);
      expect(key.currentState!.results[1], isNotNull);
      expect(key.currentState!.results[2], isNull);
    });

    testWidgets('blocks new rolls during animation', (tester) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DiceGroup(key: key)),
        ),
      );

      final firstRoll = key.currentState!.roll(
        const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      );

      await tester.pump();

      expect(key.currentState!.isRolling, true);

      final secondRoll = key.currentState!.roll(
        const DiceRoll(
          type: DiceRollType.simple1d6roll,
          diceCount: 1,
          targetDieIndex: 0,
        ),
      );

      await expectLater(secondRoll, throwsA(isA<StateError>()));

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await firstRoll;

      expect(key.currentState!.isRolling, false);
      expect(key.currentState!.results.every((result) => result != null), true);
    });

    testWidgets('can select another die after a single roll', (tester) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiceGroup(
              key: key,
              onSingleRollRequested: (index) {
                key.currentState!.roll(
                  DiceRoll(
                    type: DiceRollType.simple1d6roll,
                    diceCount: 1,
                    targetDieIndex: index,
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Roll the first die.
      final firstRoll = key.currentState!.roll(
        const DiceRoll(
          type: DiceRollType.simple1d6roll,
          diceCount: 1,
          targetDieIndex: 0,
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await firstRoll;

      expect(key.currentState!.results[0], isNotNull);
      expect(key.currentState!.results[1], isNull);
      expect(key.currentState!.results[2], isNull);

      // Select the second die.
      await tester.tap(find.byType(Dice3D).at(1));
      await tester.pump();

      expect(key.currentState!.isRolling, true);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // The second die should now contain the result.
      expect(key.currentState!.isRolling, false);
      expect(key.currentState!.results[0], isNull);
      expect(key.currentState!.results[1], isNotNull);
      expect(key.currentState!.results[2], isNull);
    });

    testWidgets('can select an unused die after one-die damage roll', (
      tester,
    ) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiceGroup(
              key: key,
              diceCount: 1,
              onSingleRollRequested: (index) {
                key.currentState!.roll(
                  DiceRoll(
                    type: DiceRollType.simple1d6roll,
                    diceCount: 1,
                    targetDieIndex: index,
                  ),
                );
              },
            ),
          ),
        ),
      );

      // Perform a one-die damage roll.
      final damageRoll = key.currentState!.roll(
        const DiceRoll(type: DiceRollType.damage, diceCount: 1),
      );

      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await damageRoll;

      expect(key.currentState!.results[0], isNotNull);
      expect(key.currentState!.results[1], isNull);
      expect(key.currentState!.results[2], isNull);

      // Select the second physical die, which was not used for damage.
      await tester.tap(find.byType(Dice3D).at(1));
      await tester.pump();

      expect(key.currentState!.isRolling, true);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(key.currentState!.isRolling, false);
      expect(key.currentState!.results[0], isNull);
      expect(key.currentState!.results[1], isNotNull);
      expect(key.currentState!.results[2], isNull);
    });

    testWidgets('a roll ends with an error when the dice are closed', (
      tester,
    ) async {
      final key = GlobalKey<DiceGroupState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DiceGroup(key: key)),
        ),
      );

      final roll = key.currentState!.roll(
        const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      );
      final isEnded = expectLater(roll, throwsStateError);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(const SizedBox());
      await isEnded;
    });

    testWidgets('a d3 roll gives only values from 1 to 3', (tester) async {
      final key = GlobalKey<DiceGroupState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: DiceGroup(key: key, diceCount: 6)),
        ),
      );

      for (var i = 0; i < 5; i++) {
        final roll = key.currentState!.roll(
          const DiceRoll(type: DiceRollType.damage, diceCount: 6, diceSides: 3),
        );

        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(await roll, everyElement(inInclusiveRange(1, 3)));
      }
    });
  });

  test('a d3 has each value on two opposite faces', () {
    final faces = [1, 2, 3, 4, 5, 6];

    expect(faces.map((face) => dieFaceValue(face, sides: 6)), faces);
    expect(faces.map((face) => dieFaceValue(face, sides: 3)), [
      1,
      2,
      3,
      3,
      2,
      1,
    ]);
  });
}
