//lib/controllers/device_target_controller.dart

import 'dart:async';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/character/character.dart';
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
      tests.damageDealt.listen(_targets.takeDamage),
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

  void _answerLate() {
    if (!gameTable.isSeated) {
      _unanswered.clear();
      return;
    }

    for (final attack in _unanswered.values.toList()) {
      _answer(attack);
    }
  }

  // False when it is not for this device to answer.
  bool _answer(AttackRolled attack) {
    final stats = _targets.statsOf(attack.target);
    if (stats != null) {
      final defence = stats.defenceAgainst(isMelee: attack.isMelee);
      return _give(attack, isHit: attack.total >= defence);
    }

    // The game master has lost the NPC, as when the app started anew, so
    // nobody can tell: the GM decides, as without the app. A hero nobody has may
    // be that of a player who is away, so the attack waits for them.
    final isLost =
        attack.target.characterId == null &&
        _targets.isTargetHere(attack.target) &&
        gameTable.isSeated &&
        gameTable.isGameMaster &&
        gameTable.isOnlyGameMaster;
    return isLost && _give(attack, isHit: null);
  }

  bool _give(AttackRolled attack, {required bool? isHit}) {
    _answered.add(attack.attackId);
    tests.answerAttack(attack.attackId, isHit);
    return true;
  }

  void dispose() {
    for (final source in [battleMap, npcs, gameTable]) {
      source.removeListener(_answerLate);
    }
    for (final listener in _listeners) {
      unawaited(listener.cancel());
    }
  }
}
