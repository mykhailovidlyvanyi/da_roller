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

// How the fight on the battle map stands for one character: it tells when their
// turns come, so they do not count them by themselves.
class SharedTurn {
  final SharedTurnStage stage;

  // Who acts while this one waits. Null when nobody does.
  final String? currentName;

  // Passes the turn on. Set only in a turn of their own, and while they are alone
  // on the map: there it starts their next turn, to practise.
  final VoidCallback? onEnd;

  const SharedTurn(this.stage, {this.currentName, this.onEnd});
}
