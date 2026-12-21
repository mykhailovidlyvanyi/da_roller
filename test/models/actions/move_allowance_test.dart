//test/models/actions/move_allowance_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/actions/move_allowance.dart';

void main() {
  group('the way of a new turn', () {
    const fresh = MoveAllowance(move: 10, run: 20);

    test('is all of the one action that reaches', () {
      expect(fresh.stretchesOf(0), isEmpty);
      expect(fresh.stretchesOf(10), [(step: MoveStep.minor, end: 10)]);
      expect(fresh.stretchesOf(11), [(step: MoveStep.major, end: 20)]);
    });

    test('goes on with the other action, then beyond the turn', () {
      expect(fresh.stretchesOf(30), [
        (step: MoveStep.major, end: 20),
        (step: MoveStep.minor, end: 30),
      ]);
      expect(fresh.stretchesOf(36), [
        (step: MoveStep.major, end: 20),
        (step: MoveStep.minor, end: 30),
        (step: MoveStep.over, end: 36),
      ]);
    });
  });

  test('a Move that goes on is all a Run once it is too short', () {
    const walked = MoveAllowance(left: 6, move: 10, run: 20, runInstead: 10);

    expect(walked.stretchesOf(6), [(step: MoveStep.moveGoesOn, end: 6)]);
    expect(walked.stretchesOf(7), [(step: MoveStep.runInstead, end: 16)]);
    expect(walked.stretchesOf(20), [
      (step: MoveStep.runInstead, end: 16),
      (step: MoveStep.minor, end: 26),
    ]);
  });

  test('what is left of a Run goes before what is left of a Move', () {
    const both = MoveAllowance(
      left: 14,
      leftOfRun: 4,
      move: 10,
      run: 20,
      canMove: false,
      canRun: false,
    );

    expect(both.stretchesOf(16), [
      (step: MoveStep.runGoesOn, end: 4),
      (step: MoveStep.moveGoesOn, end: 14),
      (step: MoveStep.over, end: 16),
    ]);
  });

  test(
    'a Move left goes on with a Run when only the major action is there',
    () {
      const half = MoveAllowance(left: 5, move: 10, run: 20, canMove: false);

      expect(half.stretchesOf(8), [
        (step: MoveStep.moveGoesOn, end: 5),
        (step: MoveStep.major, end: 25),
      ]);
    },
  );
}
