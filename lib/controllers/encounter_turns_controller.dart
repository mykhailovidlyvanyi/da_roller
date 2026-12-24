//lib/controllers/encounter_turns_controller.dart

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/turn_runner.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/services/initiative_service.dart';

// How far a character of this device has got in the fight.
typedef _Progress = ({
  String encounterId,
  BattleMapToken token,
  int turns,
  int round,
});

// Keeps the turns of the heroes and the NPCs of this device in step with the
// fight on the battle map, whatever screen is open: a turn that comes gives the
// actions back and ends the effects, and so do the end of a round and of the
// encounter. What this device has missed is made up for at once.
//
// It tells its listeners when it has changed a character, and when the fight has
// changed.
class EncounterTurnsController extends ChangeNotifier {
  final BattleMapController battleMap;
  final NpcRosterController npcs;
  final DeviceHeroes heroes;
  final TargetTestsController? tests;
  final RollHistoryController rollHistory;

  // By the ids of the tokens.
  final Map<String, _Progress> _progress = {};

  // The dice that are rolling: what they do belongs to the turn they were rolled
  // in, so the next one waits for them.
  int _holds = 0;

  // A change of a character may come back as one of the map.
  bool _isFollowing = false;

  // What the buttons of the turn on a sheet follow: the fight and who is on the
  // map.
  ({Encounter? encounter, Set<String> tokenIds}) _seen = (
    encounter: null,
    tokenIds: const {},
  );

  final _cancelledRolls = StreamController<String>.broadcast(sync: true);
  bool _isDisposed = false;

  EncounterTurnsController({
    required this.battleMap,
    required this.npcs,
    required this.heroes,
    required this.rollHistory,
    this.tests,
  }) {
    battleMap.addListener(_onMapChanged);
  }

  // How the fight stands for the one with this token.
  SharedTurn turnOf(String? tokenId, {required BattleMapActor by}) {
    final map = battleMap.map;
    final encounter = map.encounter;
    if (tokenId == null || map.tokenById(tokenId) == null) {
      return const SharedTurn(SharedTurnStage.away);
    }

    if (encounter?.combatantOf(tokenId) == null) {
      return const SharedTurn(SharedTurnStage.toRoll);
    }
    if (!encounter!.hasBegun) {
      final isAlone = !by.isGameMaster && map.tokens.length == 1;
      return SharedTurn(
        SharedTurnStage.gathering,
        onEnd: isAlone ? () => _practise(map.tokens.single) : null,
      );
    }
    if (encounter.currentId != tokenId) {
      return SharedTurn(
        SharedTurnStage.waiting,
        currentName: map.currentToken?.label,
      );
    }
    return SharedTurn(
      SharedTurnStage.own,
      onEnd: () => battleMap.perform(EndTurn(encounter.turn), by: by),
    );
  }

  // A hero alone on the map needs no game master to try things out: their round
  // is over and their next turn starts. The fight itself does not begin.
  void _practise(BattleMapToken token) {
    if (_holds > 0) return;

    _change(token, (character, rolls, targets) {
      character.combat.endRound();
      TurnRunner.startTurn(character, rolls, targets);
      return character;
    });
    notifyListeners();
  }

  // What the stunt Seize the Initiative does for the one with this token. Null when
  // they are not in the order.
  VoidCallback? seizeOf(String? tokenId, {required BattleMapActor by}) =>
      tokenId == null || battleMap.map.encounter?.combatantOf(tokenId) == null
      ? null
      : () => battleMap.perform(SeizeInitiative(tokenId), by: by);

  // Whether they have done it, and nobody has after them.
  bool hasSeized(String? tokenId) {
    final first = battleMap.map.encounter?.combatants.firstOrNull;

    return first != null && first.tokenId == tokenId && first.isOutOfRank;
  }

  void _onMapChanged() {
    final map = battleMap.map;
    final seen = (
      encounter: map.encounter,
      tokenIds: {for (final token in map.tokens) token.id},
    );
    final hasChanged =
        seen.encounter != _seen.encounter ||
        !setEquals(seen.tokenIds, _seen.tokenIds);
    _seen = seen;

    if (!_follow() && hasChanged) notifyListeners();
  }

  // The ids of the attacks and casts that waited for an answer when the encounter
  // ended, for the dice panel of the open screen.
  Stream<String> get cancelledRolls => _cancelledRolls.stream;

  // Keeps the turns as they are until the returned function is called. What
  // waits for the roll comes first then.
  VoidCallback hold() {
    var isHeld = true;
    _holds++;

    return () {
      if (!isHeld) return;

      isHeld = false;
      unawaited(
        Future(() {
          _holds--;
          _follow();
        }),
      );
    };
  }

  // Puts the one who rolled [result] into the initiative order. Does nothing for
  // any other roll, and for one whose token is not on the map.
  void reportRoll(
    DiceRollResult result, {
    required String? tokenId,
    required BattleMapActor by,
    bool hidesDetails = false,
  }) {
    final roll = InitiativeService.rollOf(result, hidesDetails: hidesDetails);
    if (roll == null || tokenId == null) return;

    battleMap.perform(
      RollInitiative(
        tokenId: tokenId,
        roll: roll,
        isReroll: result.roll.reroll != null,
      ),
      by: by,
    );
  }

  // Returns whether it has told the listeners.
  bool _follow() {
    if (_isDisposed || _isFollowing || _holds > 0) return false;

    _isFollowing = true;
    try {
      return _catchUp();
    } finally {
      _isFollowing = false;
    }
  }

  bool _catchUp() {
    final map = battleMap.map;
    final encounter = map.encounter;
    var hasChanged = false;

    for (final MapEntry(key: id, value: known) in _progress.entries.toList()) {
      if (known.encounterId == encounter?.id) continue;

      _progress.remove(id);
      _change(map.tokenById(id) ?? known.token, _end);
      hasChanged = true;
    }

    if (encounter != null) {
      for (final (:combatant, :token) in map.turnOrder) {
        final known = _progress[token.id];
        final turns = combatant.turns - (known?.turns ?? 0);
        final isNewRound = known != null && encounter.round > known.round;
        if (known != null && turns <= 0 && !isNewRound) continue;

        final isHere = _change(token, (character, rolls, targets) {
          if (known == null) {
            // Not anew for one whose turns have come before the app was opened
            // again.
            if (combatant.turns == 0 || !character.combat.isInEncounter) {
              TurnRunner.enterEncounter(character, rolls, targets);
            }
            return character;
          }

          if (isNewRound) character.combat.endRound();
          for (var turn = 1; turn <= turns; turn++) {
            TurnRunner.startTurn(
              character,
              rolls,
              targets,
              isFirst: known.turns + turn == 1,
            );
          }
          return character;
        });
        if (!isHere) continue;

        hasChanged = true;
        _progress[token.id] = (
          encounterId: encounter.id,
          token: token,
          turns: known == null || turns > 0 ? combatant.turns : known.turns,
          round: known == null || isNewRound ? encounter.round : known.round,
        );
      }
    }

    if (hasChanged) notifyListeners();
    return hasChanged;
  }

  Character _end(
    Character character,
    TurnRolls rolls,
    TargetActionResolver targets,
  ) => TurnRunner.endEncounter(
    character,
    rolls,
    targets,
    onCancelled: (spent, attackId) {
      final rollId = spent.result.id;
      tests?.cancelRoll(rollId, attackId: attackId);
      if (rolls.stuntsAwaited?.id == rollId) rolls.stuntsAwaited = null;
      if (npcs.stuntsAwaited?.result.id == rollId) npcs.stuntsAwaited = null;
      _cancelledRolls.add(rollId);
    },
  );

  // Changes the one [token] stands for. False when their sheet is not on this
  // device.
  bool _change(
    BattleMapToken token,
    Character Function(
      Character character,
      TurnRolls rolls,
      TargetActionResolver targets,
    )
    change,
  ) {
    switch (token.kind) {
      case BattleMapTokenKind.hero:
        final hero = heroes.byId(token.sourceId);
        final rolls = heroes.turnRollsOf(token.sourceId);
        if (hero == null || rolls == null) return false;

        heroes.update(
          change(hero, rolls, _targetsOf(token.sourceId, isNpc: false)),
        );
      case BattleMapTokenKind.npc:
        final npc = npcs.copyOf(token);
        if (npc == null) return false;

        final changed = change(
          npc.character,
          npcs.turnRollsOf(token.id),
          _targetsOf(token.id, isNpc: true),
        );
        npcs.updateCopy(token.id, npc.copyWith(character: changed));
    }
    return true;
  }

  TargetActionResolver _targetsOf(String actorId, {required bool isNpc}) =>
      TargetActionResolver(
        battleMap: battleMap,
        npcs: npcs,
        heroById: heroes.byId,
        tests: tests,
        rollHistory: rollHistory,
        actorId: () => actorId,
        isGameMaster: isNpc,
      );

  @override
  void dispose() {
    _isDisposed = true;
    battleMap.removeListener(_onMapChanged);
    unawaited(_cancelledRolls.close());
    super.dispose();
  }
}
