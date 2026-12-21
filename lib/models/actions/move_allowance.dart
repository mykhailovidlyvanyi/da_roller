//lib/models/actions/move_allowance.dart

import 'dart:math';

// What a move of some length takes out of the turn.
enum MoveCost {
  // Nothing: it goes on with a Move or a Run already paid for.
  none,
  minor,

  // The Move already paid for becomes a Run: a major action in place of its
  // minor one.
  runInstead,
  major,

  // More than one action allows. The GM may still let it be.
  tooFar,
}

// How far a character can move now, in metres.
class MoveAllowance {
  // Left of the Moves and Runs of the turn.
  final int left;

  // With one more Move, a minor action, or Run, a major one. 0 when the
  // character cannot take it.
  final int move;
  final int run;

  // How much further than [left] the last Move goes when it becomes a Run. 0
  // when it cannot.
  final int runInstead;

  const MoveAllowance({
    this.left = 0,
    required this.move,
    required this.run,
    this.runInstead = 0,
  });

  // A Move that can become a Run does so before another one is taken, so that
  // several short walks cost as much as a long one.
  int get minorLimit => runInstead > 0 ? left : left + move;

  int get majorLimit => max(minorLimit, left + max(run, runInstead));

  MoveCost costOf(int meters) {
    if (meters <= left) return MoveCost.none;
    if (meters <= minorLimit) return MoveCost.minor;
    if (meters <= left + runInstead) return MoveCost.runInstead;
    if (meters <= majorLimit) return MoveCost.major;
    return MoveCost.tooFar;
  }
}
