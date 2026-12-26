//lib/models/actions/turn_attacks.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/actions/spent_action.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// One attack rolled this turn. Another one is an attack of its own, even with
// the same weapon at the same target.
class TurnAttack {
  // Its damage goes out under this id, so it is dealt once.
  final String id;

  // See ActionsSection.attackKey.
  final String key;

  // Null for an attack on no one in particular.
  final RollTarget? target;

  // The trade of Expert Strike it was rolled with: its damage takes the same.
  final int expertStrike;

  // What it took, to give back when it is cancelled. Null for an attack no
  // other device tells of.
  final SpentAction? spent;

  // The ids of the same roll against its earlier targets, see [TurnAttacks.move].
  final List<String> replacedIds;

  // Whether one of them had its answer, so nothing is given back any more.
  final bool wasAnswered;

  // Which Defence of the target counts.
  final bool isMelee;

  // Null when the app cannot tell whether it hit, or not yet.
  bool? get isHit => _isHit;
  bool? _isHit;

  EffectRollStage _stage;

  TurnAttack({
    required this.key,
    required this.target,
    required bool? isHit,
    this.expertStrike = 0,
  }) : id = const Uuid().v4(),
       spent = null,
       replacedIds = const [],
       wasAnswered = false,
       isMelee = true,
       _isHit = isHit,
       _stage = _stageOf(isHit);

  // An attack whose hit another device tells, see DiceRoll.askedAttackId.
  TurnAttack.asked({
    required this.id,
    required this.key,
    required this.target,
    this.expertStrike = 0,
    this.spent,
    this.isMelee = true,
    this.replacedIds = const [],
    this.wasAnswered = false,
  }) : _stage = EffectRollStage.awaited;

  // In an object of its own: the answer changes this one in place.
  TurnAttack._copyOf(TurnAttack other)
    : id = other.id,
      key = other.key,
      target = other.target,
      expertStrike = other.expertStrike,
      spent = other.spent,
      replacedIds = other.replacedIds,
      wasAnswered = other.wasAnswered,
      isMelee = other.isMelee,
      _isHit = other._isHit,
      _stage = other._stage;

  // The same roll against [target]: it is asked anew whether it hits.
  TurnAttack _movedTo(RollTarget target) => TurnAttack.asked(
    id: const Uuid().v4(),
    key: key,
    target: target,
    expertStrike: expertStrike,
    spent: spent,
    isMelee: isMelee,
    replacedIds: [...replacedIds, id],
    wasAnswered: wasAnswered || !isAwaited,
  );

  static EffectRollStage _stageOf(bool? isHit) =>
      isHit ?? true ? EffectRollStage.ready : EffectRollStage.failed;

  bool get isAwaited => _stage == EffectRollStage.awaited;

  EffectRollStage get stage => _stage;
}

// Whether the token of [target] is still on the battle map.
typedef IsTargetHere = bool Function(RollTarget target);

// The attacks of the turn, for the damage buttons: whose damage is next, and
// whom it is rolled against.
class TurnAttacks {
  // Oldest first.
  final List<TurnAttack> _attacks = [];

  bool get isEmpty => _attacks.isEmpty;

  // Takes the attacks of [other] in place of its own.
  void takeFrom(TurnAttacks other) {
    final attacks = [
      for (final attack in other._attacks) TurnAttack._copyOf(attack),
    ];
    _attacks
      ..clear()
      ..addAll(attacks);
  }

  void add(TurnAttack attack) {
    // The player who attacks again without the damage of one the app could not
    // judge was told that it missed.
    _attacks
      ..removeWhere(
        (other) =>
            other.key == attack.key && other.isHit == null && !other.isAwaited,
      )
      ..add(attack);
  }

  // Every attack that has no answer yet, oldest first.
  List<TurnAttack> get awaited => [
    for (final attack in _attacks)
      if (attack.isAwaited) attack,
  ];

  // The first attack of the weapon whose roll may go to another target: its own
  // one is down and its damage is not rolled.
  TurnAttack? movableOf(
    String key, {
    required bool Function(RollTarget target) isTargetDown,
  }) => _attacks
      .where(
        (attack) =>
            attack.key == key &&
            attack.spent != null &&
            (attack.isAwaited || attack.stage == EffectRollStage.ready) &&
            isTargetDown(attack.target!),
      )
      .firstOrNull;

  // Takes back an attack that has no answer yet.
  bool cancel(TurnAttack attack) => attack.isAwaited && _attacks.remove(attack);

  // Puts the roll of [attack] against [target] in its place and returns it.
  TurnAttack? move(TurnAttack attack, RollTarget target) {
    final index = _attacks.indexOf(attack);
    return index < 0 ? null : _attacks[index] = attack._movedTo(target);
  }

  // Counts the answers that have come to the attacks that wait for one.
  void settle(({bool? isHit})? Function(String attackId) answerTo) {
    for (final attack in _attacks) {
      if (!attack.isAwaited) continue;
      if (answerTo(attack.id) case (:final isHit)) {
        attack
          .._isHit = isHit
          .._stage = TurnAttack._stageOf(isHit);
      }
    }
  }

  // The hits of the weapon whose damage is not rolled yet, oldest first. One
  // whose target has left the map waits only while the target may come back
  // with an undo, so it is left out as long as the target is gone.
  List<TurnAttack> waitingOf(String key, {IsTargetHere? isTargetHere}) =>
      _at(EffectRollStage.ready, key, isTargetHere);

  // The attacks of the weapon that have no answer yet, oldest first.
  List<TurnAttack> awaitedOf(String key, {IsTargetHere? isTargetHere}) =>
      _at(EffectRollStage.awaited, key, isTargetHere);

  List<TurnAttack> _at(
    EffectRollStage stage,
    String key,
    IsTargetHere? isTargetHere,
  ) => [
    for (final attack in _attacks)
      if (attack.key == key &&
          attack.stage == stage &&
          (attack.target == null ||
              (isTargetHere?.call(attack.target!) ?? true)))
        attack,
  ];

  TurnAttack? lastOf(String key) =>
      _attacks.where((attack) => attack.key == key).lastOrNull;

  // The one the damage button is for: the first hit that waits, or else the
  // last attack. While that one has no answer, it is the first without one.
  TurnAttack? currentOf(String key, {IsTargetHere? isTargetHere}) {
    final hit = waitingOf(key, isTargetHere: isTargetHere).firstOrNull;
    if (hit != null) return hit;

    final last = lastOf(key);
    return last != null && last.isAwaited
        ? awaitedOf(key, isTargetHere: isTargetHere).firstOrNull ?? last
        : last;
  }

  // Counts the damage of [attack] as rolled. False when it is not its time: it
  // missed, its damage was rolled before, or its turn is over.
  bool finish(TurnAttack attack) {
    if (attack.stage != EffectRollStage.ready || !_attacks.contains(attack)) {
      return false;
    }

    attack._stage = EffectRollStage.done;
    return true;
  }

  // An attack without an answer outlives its turn: the hit still counts.
  void endTurn() => _attacks.removeWhere((attack) => !attack.isAwaited);
}
