//lib/controllers/device_target_controller.dart

import 'dart:async';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/table/target_test_event.dart';

// Works out what the others at the table do to the heroes and the NPCs of this
// device: tells them whether an attack hit, and changes the Health of the token
// of an NPC by the damage dealt and the Health given. The list of the characters
// does so to that of a hero. The Defence and the armour never leave this device.
// It works whatever screen is open.
//
// On every device it also writes the answers into the roll history, and the casts
// for the dying that changed nothing.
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

  // The damage, the Health, the Mana and the falls for NPCs that came before their
  // tokens, as when the game master is back at the table, by its id, oldest first.
  final Map<String, SheetEvent> _untaken = {};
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
      tests.damageDealt.listen(_onSheetEvent),
      tests.healthGiven.listen(_onSheetEvent),
      tests.knockedDown.listen(_onSheetEvent),
      tests.manaChanged.listen(_onSheetEvent),
      tests.healthRefused.listen(_onRefused),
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

  void _onRefused(HealthRefusal refusal) => rollHistory.add(
    HealthRefusedNote(
      name: refusal.given.target.name,
      reason: refusal.reason,
      casterId: refusal.casterId,
    ),
    turnId: () => refusal.given.turnId,
  );

  void _onCancelled(RollCancelled cancelled) {
    _unanswered.remove(cancelled.attackId);
    rollHistory.cancelRoll(cancelled.rollId);
  }

  // The list of the characters takes that of a hero.
  void _onSheetEvent(SheetEvent event) {
    if (event.target.characterId != null) return;

    // Taken once, though a hit is heard of here as every change of the map.
    _untaken.remove(event.id);
    // The map may have heard of the rewind before the tests did.
    if (battleMap.map.encounter?.isRewound(event.turnId) ?? false) {
      _letGo(event);
    } else if (_take(event)) {
      return;
    } else if (_isLost(event.target)) {
      _letGo(event);
    } else if (gameTable.isGameMaster) {
      _untaken[event.id] = event;
    }
  }

  // False when the target is not an NPC of this device.
  bool _take(SheetEvent event) {
    switch (event) {
      case DamageDealt():
        final dealt = _targets.takeDamage(event);
        if (dealt == null) return false;

        tests
          ..giveDrained(event, dealt)
          ..confirmDamage(event.id);
      case HealthGiven():
        final taken = _targets.takeHealth(event);
        if (taken == null) return false;

        tests.confirmHealth(event.id, refusal: taken.refusal);
      case KnockedDown():
        if (!_targets.takeFall(event)) return false;

        tests.confirmKnock(event.id);
      case ManaChanged():
        if (!_targets.takeMana(event)) return false;

        tests.confirmMana(event.id);
    }
    return true;
  }

  // Nothing has to change, so it is not sent again.
  void _letGo(SheetEvent event) => switch (event) {
    DamageDealt() => tests.confirmDamage(event.id),
    HealthGiven() => tests.confirmHealth(event.id),
    KnockedDown() => tests.confirmKnock(event.id),
    ManaChanged() => tests.confirmMana(event.id),
  };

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
    if (!_isDisposed) _untaken.values.toList().forEach(_onSheetEvent);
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
