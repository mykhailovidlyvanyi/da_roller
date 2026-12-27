//lib/models/battle_map/shared_turn.dart

import 'package:flutter/foundation.dart' show VoidCallback;

enum SharedTurnStage {
  // They have no token on the map, so they count their turns by themselves, on
  // the sheet only.
  away,

  // They have not rolled initiative.
  toRoll,

  // The game master has not begun the first round.
  gathering,

  // It is their turn.
  own,

  // Someone else acts.
  waiting,
}

// Ends the turn that goes on. [ask] does nothing while [isWaiting]: for the
// dice, or for the table. Then [confirm] is asked when something would be lost
// with the turn: the major action is not used, or an answer or a roll of another
// one is still awaited. [onFailed] is called when the turn was not ended.
typedef TurnEnd = ({
  void Function({
    required Future<bool> Function() confirm,
    required VoidCallback onFailed,
  })
  ask,
  bool isWaiting,
  TurnBlock? block,
});

// Takes the turn back, as [TurnEnd] ends it.
typedef TurnRewind = ({
  void Function(VoidCallback onFailed) ask,
  bool isWaiting,
  TurnBlock? block,
});

// Why a button of the turn does nothing now.
sealed class TurnBlock {
  const TurnBlock();
}

// It is the turn of another one: [currentName], null when nobody acts.
class OtherTurnBlock extends TurnBlock {
  final String? currentName;

  const OtherTurnBlock(this.currentName);
}

// This device was not there at the start of the turn, so it does not know what to
// go back to.
class StartUnknownBlock extends TurnBlock {
  const StartUnknownBlock();
}

// The end of the turn, its rewind or the end of the fight, whichever was asked
// first, still waits.
class AwaitedBlock extends TurnBlock {
  const AwaitedBlock();
}

// How the fight on the battle map stands for one character: it tells when their
// turns come, so they do not count them by themselves.
class SharedTurn {
  final SharedTurnStage stage;

  // Who acts while this one waits. Null when nobody does.
  final String? currentName;

  // Passes the turn on. Set while a fight goes on, blocked in the turn of another
  // one, and while they are alone on the map: there it starts their next turn, to
  // practise.
  final TurnEnd? onEnd;

  // Takes back all that was done in this turn. Set while a fight goes on.
  final TurnRewind? onRewind;

  const SharedTurn(this.stage, {this.currentName, this.onEnd, this.onRewind});
}
