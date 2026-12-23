//lib/models/actions/turn_attacks.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/actions/effect_roll_stage.dart';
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

  // Null when the app cannot tell whether it hit.
  final bool? isHit;

  EffectRollStage _stage;

  TurnAttack({
    required this.key,
    required this.target,
    required this.isHit,
    this.expertStrike = 0,
  }) : id = const Uuid().v4(),
       _stage = isHit ?? true ? EffectRollStage.ready : EffectRollStage.failed;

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

  void add(TurnAttack attack) {
    // The player who attacks again without the damage of one the app could not
    // judge was told that it missed.
    _attacks
      ..removeWhere((other) => other.key == attack.key && other.isHit == null)
      ..add(attack);
  }

  // The hits of the weapon whose damage is not rolled yet, oldest first. One
  // whose target has left the map waits only while the target may come back
  // with an undo, so it is left out as long as the target is gone.
  List<TurnAttack> waitingOf(String key, {IsTargetHere? isTargetHere}) => [
    for (final attack in _attacks)
      if (attack.key == key &&
          attack.stage == EffectRollStage.ready &&
          (attack.target == null ||
              (isTargetHere?.call(attack.target!) ?? true)))
        attack,
  ];

  TurnAttack? lastOf(String key) =>
      _attacks.where((attack) => attack.key == key).lastOrNull;

  // The one the damage button is for: the first hit that waits, or else the
  // last attack.
  TurnAttack? currentOf(String key, {IsTargetHere? isTargetHere}) =>
      waitingOf(key, isTargetHere: isTargetHere).firstOrNull ?? lastOf(key);

  // Counts the damage of [attack] as rolled. False when it is not its time: it
  // missed, its damage was rolled before, or its turn is over.
  bool finish(TurnAttack attack) {
    if (attack.stage != EffectRollStage.ready || !_attacks.contains(attack)) {
      return false;
    }

    attack._stage = EffectRollStage.done;
    return true;
  }

  void clear() => _attacks.clear();
}
