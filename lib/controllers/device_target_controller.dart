//lib/controllers/device_target_controller.dart

import 'dart:async';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test_event.dart';

// Works out what the others at the table do to the heroes and the NPCs of this
// device: tells them whether an attack hit, and takes the damage off the Health
// of the token of an NPC. The list of the characters takes that of a hero off
// their sheet. The Defence and the armour never leave this device. It works
// whatever screen is open.
//
// On every device it also writes the answers into the roll history.
class DeviceTargetController {
  final BattleMapController battleMap;
  final NpcRosterController npcs;

  // The heroes of this device, by their ids.
  final Character? Function(String characterId) heroById;

  final TargetTestsController tests;
  final RollHistoryController rollHistory;
  final GameTableController gameTable;

  late final _targets = TargetActionResolver(
    battleMap: battleMap,
    npcs: npcs,
    heroById: heroById,
    tests: null,
    rollHistory: rollHistory,
    actorId: () => null,
    isGameMaster: true,
  );

  // The attacks this device cannot answer, by their ids: another one may, or
  // this one once it knows the token or who sits at the table.
  final Map<String, AttackRolled> _unanswered = {};

  // The attacks this device has answered.
  final Set<String> _answered = {};

  // The damage to NPCs that came before their tokens, as when the game master is
  // back at the table, by its id, oldest first.
  final Map<String, DamageDealt> _untaken = {};
  bool _isTakingLate = false;
  bool _isDisposed = false;

  late final List<StreamSubscription<Object?>> _listeners;

  DeviceTargetController({
    required this.battleMap,
    required this.npcs,
    required this.heroById,
    required this.tests,
    required this.rollHistory,
    required this.gameTable,
  }) {
    _listeners = [
      tests.attacksRolled.listen(_onAttack),
      tests.attacksAnswered.listen(_onAnswer),
      tests.rollsCancelled.listen(_onCancelled),
      tests.damageDealt.listen(_onDamage),
    ];
    for (final source in [battleMap, npcs, gameTable]) {
      source.addListener(_answerLate);
    }
  }

  void _onAttack(AttackRolled attack) {
    // Asked again: the first answer may have been lost. It stays the same,
    // though the Defence may have changed since.
    if (tests.answerTo(attack.attackId) case final answer?) {
      if (_answered.contains(attack.attackId)) {
        tests.answerAttack(attack.attackId, answer.isHit);
      }
      return;
    }

    if (!_answer(attack)) _unanswered[attack.attackId] = attack;
  }

  void _onAnswer(AttackAnswered answer) {
    _unanswered.remove(answer.attackId);
    rollHistory.answerAttack(answer.attackId, answer.isHit);
  }

  void _onCancelled(RollCancelled cancelled) {
    _unanswered.remove(cancelled.attackId);
    rollHistory.cancelRoll(cancelled.rollId);
  }

  // The list of the characters takes the damage of a hero.
  void _onDamage(DamageDealt damage) {
    if (damage.target.characterId != null) return;

    // Taken once, though a hit is heard of here as every change of the map.
    _untaken.remove(damage.id);
    // The map may have heard of the rewind before the tests did.
    if ((battleMap.map.encounter?.isRewound(damage.turnId) ?? false) ||
        _targets.takeDamage(damage) ||
        _isLost(damage.target)) {
      tests.confirmDamage(damage.id);
    } else if (gameTable.isGameMaster) {
      _untaken[damage.id] = damage;
    }
  }

  void _answerLate() {
    if (!gameTable.isSeated) {
      _unanswered.clear();
      _untaken.clear();
      return;
    }

    _unanswered.removeWhere(
      (_, attack) => battleMap.map.encounter?.isRewound(attack.turnId) ?? false,
    );
    for (final attack in _unanswered.values.toList()) {
      _answer(attack);
    }
    if (_untaken.isNotEmpty) _takeLate();
  }

  // A moment later: the map cannot change while it tells of a change.
  Future<void> _takeLate() async {
    if (_isTakingLate) return;

    _isTakingLate = true;
    await null;
    _isTakingLate = false;
    if (!_isDisposed) _untaken.values.toList().forEach(_onDamage);
  }

  // False when it is not for this device to answer.
  bool _answer(AttackRolled attack) {
    // Nobody waits for it any more.
    if (battleMap.map.encounter?.isRewound(attack.turnId) ?? false) return true;

    final stats = _targets.statsOf(attack.target);
    if (stats != null) {
      final defence = stats.defenceAgainst(isMelee: attack.isMelee);
      return _give(attack, isHit: attack.total >= defence);
    }

    // Nobody can tell: the GM decides, as without the app.
    return _isLost(attack.target) && _give(attack, isHit: null);
  }

  // The game master has lost the NPC, as when the app started anew. A hero
  // nobody has may be that of a player who is away, so what is done to them
  // waits.
  bool _isLost(RollTarget target) =>
      target.characterId == null &&
      _targets.isTargetHere(target) &&
      gameTable.isSeated &&
      gameTable.isGameMaster &&
      gameTable.isOnlyGameMaster;

  bool _give(AttackRolled attack, {required bool? isHit}) {
    _answered.add(attack.attackId);
    tests.answerAttack(attack.attackId, isHit);
    return true;
  }

  void dispose() {
    _isDisposed = true;
    for (final source in [battleMap, npcs, gameTable]) {
      source.removeListener(_answerLate);
    }
    for (final listener in _listeners) {
      unawaited(listener.cancel());
    }
  }
}
