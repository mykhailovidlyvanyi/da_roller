//lib/models/actions/move_allowance.dart

// What pays for a part of the way.
enum MoveStep {
  // A Run or a Move already taken this turn.
  runGoesOn,
  moveGoesOn,

  // The Move already taken becomes a Run: a major action in place of its minor
  // one.
  runInstead,
  major,
  minor,

  // Nothing does: the turn has no more actions. The GM may still let it be.
  over;

  bool get isRun => switch (this) {
    runGoesOn || runInstead || major => true,
    moveGoesOn || minor || over => false,
  };
}

// A part of the way up to [end], in metres from its start. The last one may
// allow more than the way takes.
typedef MoveStretch = ({MoveStep step, int end});

// How far a character can move now, in metres.
class MoveAllowance {
  // Left of the Moves and Runs of the turn, and how much of it is of a Run.
  // That one is walked first.
  final int left;
  final int leftOfRun;

  // How far a Move, a minor action, and a Run, a major one, go. 0 when the
  // character cannot take it at all.
  final int move;
  final int run;

  // Whether the turn still has the action for one more of them. The minor one
  // that a Run gives back counts too.
  final bool canMove;
  final bool canRun;

  // How much further than [left] the last Move goes when it becomes a Run. 0
  // when it cannot.
  final int runInstead;

  const MoveAllowance({
    this.left = 0,
    this.leftOfRun = 0,
    required this.move,
    required this.run,
    this.canMove = true,
    this.canRun = true,
    this.runInstead = 0,
  });

  // The actions a way of [meters] takes, in the order they are walked.
  List<MoveStretch> stretchesOf(int meters) {
    if (meters <= 0) return const [];

    final hasMove = canMove && move > 0;
    final hasRun = canRun && run > 0;
    final stretches = <MoveStretch>[];
    var end = 0;

    void add(MoveStep step, int length) {
      if (length <= 0 || end >= meters) return;
      end += length;
      stretches.add((step: step, end: end));
    }

    // A Move that can become a Run does so before another one is taken, so
    // that several short walks cost as much as a long one.
    if (runInstead > 0 && meters > left) {
      add(MoveStep.runInstead, left + runInstead);
      if (hasMove) add(MoveStep.minor, move);
    } else {
      add(MoveStep.runGoesOn, leftOfRun);
      add(MoveStep.moveGoesOn, left - leftOfRun);

      if (hasMove && (!hasRun || meters <= left + move)) {
        add(MoveStep.minor, move);
      } else {
        if (hasRun) add(MoveStep.major, run);
        if (hasMove) add(MoveStep.minor, move);
      }
    }

    add(MoveStep.over, meters - end);
    return stretches;
  }
}
