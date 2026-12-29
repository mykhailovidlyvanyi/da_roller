//lib/models/battle_map/encounter.dart

import 'dart:math';

import 'package:collection/collection.dart';

import 'package:da_roller/models/battle_map/initiative_roll.dart';

// A token in the initiative order, with the turns it has had.
class Combatant {
  final String tokenId;
  final InitiativeRoll roll;

  // The total the game master set by hand in place of the rolled one.
  final int? setTotal;

  // The game master has seen the tie of this one with the others: the order they
  // stand in is the final one.
  final bool isTieSettled;

  // Stands where the game master or Seize the Initiative put it, and not where its
  // total would.
  final bool isOutOfRank;

  // How many turns it has started, and the round of the last one. A turn that
  // is stepped back to does not start again.
  final int turns;
  final int startedRound;

  const Combatant({
    required this.tokenId,
    required this.roll,
    this.setTotal,
    this.isTieSettled = false,
    this.isOutOfRank = false,
    this.turns = 0,
    this.startedRound = 0,
  });

  int get total => setTotal ?? roll.total;

  // Below 0 when this one acts before [other], 0 for a tie only the game master
  // can settle. After the total and the Dragon Die go the Initiative focus, an
  // improved one first, and the Dexterity.
  int compareRank(Combatant other) {
    final pairs = [
      (total, other.total),
      (roll.dragonDie, other.roll.dragonDie),
      (roll.focusBonus, other.roll.focusBonus),
      (roll.dexterity, other.roll.dexterity),
    ];

    for (final (own, theirs) in pairs) {
      if (own != theirs) return theirs.compareTo(own);
    }
    return 0;
  }

  Combatant copyWith({
    InitiativeRoll? roll,
    int? Function()? setTotal,
    bool? isTieSettled,
    bool? isOutOfRank,
    int? turns,
    int? startedRound,
  }) => Combatant(
    tokenId: tokenId,
    roll: roll ?? this.roll,
    setTotal: setTotal == null ? this.setTotal : setTotal(),
    isTieSettled: isTieSettled ?? this.isTieSettled,
    isOutOfRank: isOutOfRank ?? this.isOutOfRank,
    turns: turns ?? this.turns,
    startedRound: startedRound ?? this.startedRound,
  );

  List<Object?> get _signature => [
    tokenId,
    roll.dice,
    roll.modifier,
    roll.focusBonus,
    roll.dexterity,
    roll.hidesDetails,
    setTotal,
    isTieSettled,
    isOutOfRank,
    turns,
    startedRound,
  ];
}

// Tells of a token what the encounter does not know itself.
typedef TokenTest = bool Function(String tokenId);

// The fight on the battle map: who acts in which order, and whose turn it is.
// It never changes: every action gives a new one, the same on every device.
//
// It starts with the first initiative roll and waits for the others until the
// game master begins the first round. In a round the first one in the order that
// has not acted yet goes next, so one that comes or is moved in the middle of a
// round never acts twice in it.
class Encounter {
  // Tells the fights apart for a device that missed the end of one.
  final String id;

  // In the order they act. The token of one may have left the map: a rewind
  // of the turn may bring it back.
  final List<Combatant> combatants;

  // 0 until the game master begins the first one.
  final int round;

  // Grows whenever the turn passes, back too, so a request to end one that is
  // over already is known.
  final int turn;

  // Whose turn it is; null when there is nobody to act.
  final String? currentId;

  // The tokens that have ended their turn in this round, the last one at the end,
  // and those of the round before, to step back.
  final List<String> endedIds;
  final List<String> previousEndedIds;

  // The turns that were taken back, by [turn], oldest first: a device that was
  // away takes its own part of them back when it hears of them.
  final List<int> rewoundTurns;

  static const int _maxRewoundTurns = 10;

  Encounter({
    required this.id,
    Iterable<Combatant> combatants = const [],
    this.round = 0,
    this.turn = 0,
    this.currentId,
    Iterable<String> endedIds = const [],
    Iterable<String> previousEndedIds = const [],
    Iterable<int> rewoundTurns = const [],
  }) : combatants = List.unmodifiable(combatants),
       endedIds = List.unmodifiable(endedIds),
       previousEndedIds = List.unmodifiable(previousEndedIds),
       rewoundTurns = List.unmodifiable(rewoundTurns);

  bool get hasBegun => round > 0;

  // The turn that goes on, told apart from those of other fights too.
  String get turnId => turnIdOf(turn);

  String turnIdOf(int turn) => '$id:$turn';

  // Whether the turn [turnId] was taken back.
  bool isRewound(String? turnId) =>
      rewoundTurns.any((turn) => turnIdOf(turn) == turnId);

  // Whether the turn [turnId] comes after the turn [than] of the same fight.
  static bool isLaterTurn(String turnId, {required String? than}) {
    if (than == null) return false;

    final (fight, turn) = _splitTurnId(turnId);
    final (otherFight, otherTurn) = _splitTurnId(than);
    return fight == otherFight && turn > otherTurn;
  }

  // Whether what was done in the turn [turnId] was done before the turn [other]
  // started: in an earlier one, before the fight or in another one.
  static bool isBefore(String? turnId, String other) {
    if (turnId == null) return true;

    final (fight, turn) = _splitTurnId(turnId);
    final (otherFight, otherTurn) = _splitTurnId(other);
    return fight != otherFight || turn < otherTurn;
  }

  static (String fight, int turn) _splitTurnId(String turnId) {
    final index = turnId.lastIndexOf(':');

    return index < 0
        ? (turnId, 0)
        : (
            turnId.substring(0, index),
            int.tryParse(turnId.substring(index + 1)) ?? 0,
          );
  }

  Combatant? combatantOf(String tokenId) =>
      combatants.firstWhereOrNull((one) => one.tokenId == tokenId);

  // -- The order ------------------------------------------------------------

  // Puts the token to its place by the roll. Null when it has rolled already.
  Encounter? withRoll(String tokenId, InitiativeRoll roll) =>
      combatantOf(tokenId) != null
      ? null
      : _ranked(Combatant(tokenId: tokenId, roll: roll));

  // The reroll takes the place of the first roll, and of what the game master
  // did to it. Null when there is nothing to reroll.
  Encounter? withReroll(String tokenId, InitiativeRoll roll) {
    final combatant = combatantOf(tokenId);

    return combatant == null
        ? null
        : _ranked(combatant.copyWith(roll: roll, setTotal: () => null));
  }

  Encounter? withTotal(String tokenId, int total) {
    final combatant = combatantOf(tokenId);
    if (combatant == null || combatant.total == total) return null;

    return _ranked(
      combatant.copyWith(
        setTotal: () => total == combatant.roll.total ? null : total,
      ),
    );
  }

  // Before the first one that ranks lower, so of two that tie the first to roll
  // stands higher. Those out of rank tell nothing of the place.
  Encounter _ranked(Combatant combatant) {
    final one = combatant.copyWith(isTieSettled: false, isOutOfRank: false);
    final others = _without(one.tokenId);
    final index = others.indexWhere(
      (other) => !other.isOutOfRank && one.compareRank(other) < 0,
    );

    return _copy(
      combatants: others..insert(index < 0 ? others.length : index, one),
    );
  }

  // Puts the token right before [beforeId], or last when it is null. The game
  // master settles its ties with that too.
  Encounter? withPlace(String tokenId, String? beforeId) {
    final combatant = combatantOf(tokenId);
    if (combatant == null || beforeId == tokenId) return null;

    final others = _without(tokenId);
    final index = beforeId == null
        ? others.length
        : others.indexWhere((other) => other.tokenId == beforeId);
    if (index < 0 || index == combatants.indexOf(combatant)) return null;

    final isInRank =
        others
            .take(index)
            .where((other) => !other.isOutOfRank)
            .every((other) => other.compareRank(combatant) <= 0) &&
        others
            .skip(index)
            .where((other) => !other.isOutOfRank)
            .every((other) => combatant.compareRank(other) <= 0);

    return _copy(
      combatants: others
        ..insert(index, combatant.copyWith(isOutOfRank: !isInRank)),
    )._withTieSettled(combatant);
  }

  // Leaves the ones that tie with the token in the order they stand in.
  Encounter? withTieSettled(String tokenId) {
    final combatant = combatantOf(tokenId);

    return combatant == null || combatant.isTieSettled
        ? null
        : _withTieSettled(combatant);
  }

  Encounter _withTieSettled(Combatant combatant) => _copy(
    combatants: [
      for (final other in combatants)
        other.compareRank(combatant) == 0
            ? other.copyWith(isTieSettled: true)
            : other,
    ],
  );

  // To the top of the order, until someone else does the same.
  Encounter? withSeized(String tokenId) {
    final combatant = combatantOf(tokenId);
    if (combatant == null ||
        (combatants.first == combatant && combatant.isOutOfRank)) {
      return null;
    }

    return _copy(
      combatants: [combatant.copyWith(isOutOfRank: true), ..._without(tokenId)],
    );
  }

  // Null when none of [tokenIds] is in the order.
  Encounter? without(Set<String> tokenIds) {
    if (!combatants.any((one) => tokenIds.contains(one.tokenId))) return null;

    bool isLeft(String id) => !tokenIds.contains(id);

    return Encounter(
      id: id,
      combatants: combatants.where((one) => isLeft(one.tokenId)),
      round: round,
      turn: turn,
      currentId: tokenIds.contains(currentId) ? null : currentId,
      endedIds: endedIds.where(isLeft),
      previousEndedIds: previousEndedIds.where(isLeft),
      rewoundTurns: rewoundTurns,
    );
  }

  List<Combatant> _without(String tokenId) => [
    for (final combatant in combatants)
      if (combatant.tokenId != tokenId) combatant,
  ];

  // -- The turns ------------------------------------------------------------

  // Begins the first round. Null when it goes on already, or nobody can act.
  Encounter? begun({required TokenTest canAct}) {
    if (hasBegun) return null;

    final next = _withTurn(round: 1)._withNext(canAct);
    return next.currentId == null ? null : next;
  }

  // Ends the turn [turn] and passes on to the next one. Null when it is over.
  Encounter? withTurnEnded(int turn, {required TokenTest canAct}) {
    if (!hasBegun || turn != this.turn) return null;

    return _withTurn(endedIds: [...endedIds, ?currentId])._withNext(canAct);
  }

  // Gives the turn back to the one who had it before [turn]. Null when nobody
  // of this round and the one before is left to give it to.
  Encounter? steppedBack(int turn, {required TokenTest isPresent}) {
    if (!hasBegun || turn != this.turn) return null;

    final index = endedIds.lastIndexWhere(isPresent);
    if (index >= 0) {
      return _withTurn(
        currentId: endedIds[index],
        endedIds: endedIds.take(index),
      );
    }

    final previous = previousEndedIds.lastIndexWhere(isPresent);
    if (previous < 0) return null;

    return _withTurn(
      round: round - 1,
      currentId: previousEndedIds[previous],
      endedIds: previousEndedIds.take(previous),
      previousEndedIds: const [],
    );
  }

  // The same turn from its start, as this fight was then, under a number of its
  // own. Null when this one was not at the start of the turn of [now].
  Encounter? rewoundFrom(Encounter now) {
    if (!hasBegun || id != now.id || turn != now.turn) return null;

    final rewound = [...now.rewoundTurns, turn];
    return _withTurn(
      currentId: currentId,
      rewoundTurns: rewound.skip(max(0, rewound.length - _maxRewoundTurns)),
    );
  }

  // Passes the turn on when the one who had it has left the map, and gives it to
  // somebody when nobody could act before.
  Encounter settled({required TokenTest isPresent, required TokenTest canAct}) {
    final current = currentId;
    if (!hasBegun || (current != null && isPresent(current))) return this;
    if (current == null && !combatants.any((one) => canAct(one.tokenId))) {
      return this;
    }

    return _withTurn()._withNext(canAct);
  }

  // The next turn, of nobody yet.
  Encounter _withTurn({
    int? round,
    String? currentId,
    Iterable<String>? endedIds,
    Iterable<String>? previousEndedIds,
    Iterable<int>? rewoundTurns,
  }) => Encounter(
    id: id,
    combatants: combatants,
    round: round ?? this.round,
    turn: turn + 1,
    currentId: currentId,
    endedIds: endedIds ?? this.endedIds,
    previousEndedIds: previousEndedIds ?? this.previousEndedIds,
    rewoundTurns: rewoundTurns ?? this.rewoundTurns,
  );

  // Gives the turn to the first one that has not acted in this round, or to the
  // first one of the next round.
  Encounter _withNext(TokenTest canAct) {
    final able = combatants.where((one) => canAct(one.tokenId));
    final waiting = able.firstWhereOrNull(
      (one) => !endedIds.contains(one.tokenId),
    );
    final next = waiting ?? able.firstOrNull;
    if (next == null) return this;

    final isNewRound = waiting == null;
    final nextRound = isNewRound ? round + 1 : round;

    return Encounter(
      id: id,
      combatants: [
        for (final one in combatants)
          one == next && one.startedRound < nextRound
              ? one.copyWith(turns: one.turns + 1, startedRound: nextRound)
              : one,
      ],
      round: nextRound,
      turn: turn,
      currentId: next.tokenId,
      endedIds: isNewRound ? const [] : endedIds,
      previousEndedIds: isNewRound ? endedIds : previousEndedIds,
      rewoundTurns: rewoundTurns,
    );
  }

  Encounter _copy({required List<Combatant> combatants}) => Encounter(
    id: id,
    combatants: combatants,
    round: round,
    turn: turn,
    currentId: currentId,
    endedIds: endedIds,
    previousEndedIds: previousEndedIds,
    rewoundTurns: rewoundTurns,
  );

  // All there is of it, in a form JSON takes, to compare it with that of another
  // device.
  List<Object?> get signature => [
    id,
    round,
    turn,
    currentId,
    endedIds,
    previousEndedIds,
    rewoundTurns,
    for (final combatant in combatants) combatant._signature,
  ];

  static const _equality = DeepCollectionEquality();

  @override
  bool operator ==(Object other) =>
      other is Encounter && _equality.equals(other.signature, signature);

  @override
  int get hashCode => _equality.hash(signature);
}
