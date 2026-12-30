//lib/controllers/encounter_turns_controller.dart

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/controllers/turn_runner.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/encounter.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_turn_state.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/services/healing_service.dart';
import 'package:da_roller/services/hero_damage_service.dart';
import 'package:da_roller/services/initiative_service.dart';
import 'package:da_roller/services/mana_service.dart';

// How far a character of this device has got in the fight.
typedef _Progress = ({
  String encounterId,
  BattleMapToken token,
  int turns,
  int round,
});

// The end or the rewind of the turn that waits for the dice to stop. [confirm] is
// null when there is nothing to ask, or it was answered.
typedef _AskedChange = ({
  bool isRewind,
  String turnId,
  BattleMapActor by,
  Future<bool> Function()? confirm,
  VoidCallback onFailed,
});

// How everyone whose sheet is on this device was when a turn started: the heroes
// and the NPCs, on the map or not, and the copies of the NPCs on it.
typedef _TurnState = ({
  String encounterId,
  int turn,
  Map<String, _Progress> progress,
  List<({String id, CharacterTurnState state, TurnRolls rolls})> heroes,
  List<({Npc npc, CharacterTurnState state})> npcs,
  List<({BattleMapToken token, CharacterTurnState state, TurnRolls rolls})>
  copies,
  ({String npcId, DiceRollResult result})? npcStunts,
  // What late damage took from the heroes as they were then, and what late Health
  // gave them, by its id, and the same for the Mana of the copies too.
  Map<String, HeroHit> lateHits,
  Map<String, Healing> lateHealings,
  Map<String, ManaTook> lateMana,
});

// Keeps the turns of the heroes and the NPCs of this device in step with the
// fight on the battle map, whatever screen is open: a turn that comes gives the
// actions back and ends the effects, and so do the end of a round and of the
// encounter. What this device has missed is made up for at once. When a turn is
// taken back, all of them are again as they were at its start.
//
// It tells its listeners when it has changed a character, and when the fight has
// changed.
class EncounterTurnsController extends ChangeNotifier {
  final BattleMapController battleMap;
  final NpcRosterController npcs;
  final DeviceHeroes heroes;
  final TargetTestsController? tests;

  // What the casts of this turn still wait for. Null where nobody can stop them.
  final SpellCastsController? casts;

  // The hits on spirits the game master may still count, which end with the turn.
  final SpellDeathsController? deaths;
  final RollHistoryController rollHistory;

  // By the ids of the tokens.
  final Map<String, _Progress> _progress = {};

  // The turn that goes on and the ones before it, oldest first: a device that was
  // away may hear late that one was taken back.
  static const int _maxStates = 3;
  final List<_TurnState> _states = [];

  // The turns taken back that this device has dealt with, by Encounter.turnId.
  final Set<String> _rewoundIds = {};

  _AskedChange? _asked;

  // The last turn the whole table was in, see [_closeTurn]. Null before the first
  // one of a fight.
  String? _openTurnId;

  // See BattleMapController.joins.
  int _joins = 0;

  // What came to nothing at the end of its turn, see [_dropAwaited]. The next turn
  // may have been remembered before that, so a rewind to it leaves it out.
  final Set<String> _droppedAttackIds = {};
  final Map<String, TestRequest> _droppedTests = {};
  final Set<String> _droppedRollIds = {};

  // The dice that are rolling: what they do belongs to the turn they were rolled
  // in, so the next one waits for them.
  int _holds = 0;

  // A change of a character may come back as one of the map.
  bool _isFollowing = false;

  // What the buttons of the turn on a sheet follow: the fight, who is on the map,
  // what waits for the table and whether the turn can be taken back.
  ({
    Encounter? encounter,
    Set<String> tokenIds,
    EncounterAction? awaited,
    bool canRewind,
  })
  _seen = (
    encounter: null,
    tokenIds: const {},
    awaited: null,
    canRewind: false,
  );

  final _cancelledRolls = StreamController<String>.broadcast(sync: true);
  final _turnsRewound = StreamController<void>.broadcast(sync: true);
  bool _isDisposed = false;

  EncounterTurnsController({
    required this.battleMap,
    required this.npcs,
    required this.heroes,
    required this.rollHistory,
    this.tests,
    this.casts,
    this.deaths,
  }) {
    battleMap.addListener(_onMapChanged);
    casts?.isTurnHeld = () => _holds > 0;
    npcs
      ..onBonusLost = _takeBonusFromStarts
      ..onManaChanged = addManaToStarts
      ..onFall = addFallToStarts;
  }

  // How the fight stands for the one with this token.
  SharedTurn turnOf(String? tokenId, {required BattleMapActor by}) {
    final map = battleMap.map;
    final encounter = map.encounter;
    if (tokenId == null || map.tokenById(tokenId) == null) {
      return const SharedTurn(SharedTurnStage.away);
    }

    if (encounter?.combatantOf(tokenId) == null) {
      return SharedTurn(
        SharedTurnStage.toRoll,
        onEnd: endOf(by: by, tokenId: tokenId),
        onRewind: rewindOf(by: by, tokenId: tokenId),
      );
    }
    if (!encounter!.hasBegun) {
      final isAlone = !by.isGameMaster && map.tokens.length == 1;
      return SharedTurn(
        SharedTurnStage.gathering,
        onEnd: isAlone
            ? (
                ask: ({required confirm, required onFailed}) =>
                    _practise(map.tokens.single),
                isWaiting: false,
                block: null,
              )
            : null,
      );
    }

    final isOwn = encounter.currentId == tokenId;
    return SharedTurn(
      isOwn ? SharedTurnStage.own : SharedTurnStage.waiting,
      currentName: isOwn ? null : map.currentToken?.label,
      onEnd: endOf(by: by, tokenId: tokenId),
      onRewind: rewindOf(by: by, tokenId: tokenId),
    );
  }

  // Ends the turn that goes on. Null while no fight does. On the sheet of the one
  // with the token [tokenId] only their own turn.
  TurnEnd? endOf({required BattleMapActor by, String? tokenId}) {
    final encounter = battleMap.map.encounter;
    if (encounter == null || !encounter.hasBegun) return null;

    return (
      isWaiting: _isEndAwaited,
      block:
          _otherTurn(by, tokenId) ??
          (_isAwaited && !_isEndAwaited ? const AwaitedBlock() : null),
      ask: ({required confirm, required onFailed}) => _ask((
        isRewind: false,
        turnId: encounter.turnId,
        by: by,
        confirm: confirm,
        onFailed: onFailed,
      )),
    );
  }

  // Whether it waits for the dice or for the table.
  bool get _isEndAwaited =>
      _asked?.isRewind == false || battleMap.awaited is EndTurn;

  bool get _isRewindAwaited =>
      _asked?.isRewind == true || battleMap.awaited is RewindTurn;

  // Of the end of the turn, its rewind and the end of the fight only one may wait.
  bool get _isAwaited => _asked != null || battleMap.awaited != null;

  // Whether the turns of a fight go on, for those out of the order too: a rewind
  // takes back every hero.
  bool get isFightOn => battleMap.map.encounter?.hasBegun ?? false;

  TurnBlock? _otherTurn(BattleMapActor by, String? tokenId) {
    final current = battleMap.map.currentToken;
    final isOwn = tokenId == null
        ? by.isGameMaster || current != null && by.controls(current)
        : current?.id == tokenId;

    return isOwn ? null : OtherTurnBlock(current?.label);
  }

  // Whether the one with this token has the major action left, or somebody still has
  // to roll or to answer, for the spells on them too, or the game master to tell of a
  // death or of a hit on a spirit. Of a hero of another device only the tests
  // and those spells are known here.
  bool _losesOnEnd(BattleMapToken token) {
    if (SpellTurnService.stepsOf(battleMap.map).isNotEmpty) return true;
    if (battleMap.map.deaths.any((death) => death.isAwaited)) return true;
    if (deaths?.sparedHits.isNotEmpty ?? false) return true;
    if (casts?.isAwaitedBy(token.id) ?? false) return true;

    final tests = this.tests;
    if (_sheetOf(token) case (:final character, :final rolls)) {
      final combat = character.combat;
      // Two minor actions take the place of the major one.
      if (combat.majorActionsUsed == 0 && combat.minorActionsUsed < 2) {
        return true;
      }
      if (tests != null) rolls.attacks.settle(tests.answerTo);
      if (rolls.attacks.awaited.isNotEmpty) return true;
    }

    final actorId = switch (token.kind) {
      BattleMapTokenKind.hero => token.sourceId,
      BattleMapTokenKind.npc => token.id,
    };
    return tests?.awaitedFrom(actorId).isNotEmpty ?? false;
  }

  // Takes back the turn that goes on, as [endOf] ends it.
  TurnRewind? rewindOf({required BattleMapActor by, String? tokenId}) {
    final encounter = battleMap.map.encounter;
    if (encounter == null || !encounter.hasBegun) return null;

    return (
      isWaiting: _isRewindAwaited,
      block:
          _otherTurn(by, tokenId) ??
          (_isAwaited && !_isRewindAwaited
              ? const AwaitedBlock()
              : battleMap.canRewindTurn
              ? null
              : const StartUnknownBlock()),
      ask: (onFailed) => _ask((
        isRewind: true,
        turnId: encounter.turnId,
        by: by,
        confirm: null,
        onFailed: onFailed,
      )),
    );
  }

  void _ask(_AskedChange asked) {
    if (_isDisposed || _asked != null || battleMap.awaited != null) return;

    _asked = asked;
    _sendAsked();
    // The button waits with the dice.
    if (_asked != null) notifyListeners();
  }

  // Not while the dice roll: what they do belongs to the turn.
  void _sendAsked() {
    final asked = _asked;
    if (asked == null || _holds > 0) return;

    _asked = null;
    final map = battleMap.map;
    final fight = map.encounter;
    // The turn may be over by now.
    final isStill = fight?.turnId == asked.turnId;
    final current = map.currentToken;
    if (asked.confirm case final confirm?
        when isStill && current != null && _losesOnEnd(current)) {
      unawaited(_confirm(asked, confirm));
      notifyListeners();
      return;
    }

    void onSettled(bool stands, BattleMap? _) {
      if (!stands) _tellNotDone(asked);
    }

    final isSent =
        isStill &&
        (asked.isRewind
            ? battleMap.rewindTurn(by: asked.by, onSettled: onSettled)
            : battleMap.perform(
                EndTurn(fight!.turn),
                by: asked.by,
                onSettled: onSettled,
              ));
    if (!isSent) {
      _tellNotDone(asked);
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> _confirm(
    _AskedChange asked,
    Future<bool> Function() confirm,
  ) async {
    if (!await confirm()) return;

    _ask((
      isRewind: asked.isRewind,
      turnId: asked.turnId,
      by: asked.by,
      confirm: null,
      onFailed: asked.onFailed,
    ));
  }

  // Unless somebody else has just done the same.
  void _tellNotDone(_AskedChange asked) {
    if (_isDisposed) return;

    final fight = battleMap.map.encounter;
    final isDone = asked.isRewind
        ? fight?.rewoundTurns.any(
                (turn) => fight.turnIdOf(turn) == asked.turnId,
              ) ??
              false
        : fight?.turnId != asked.turnId;
    if (!isDone) asked.onFailed();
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
      awaited: battleMap.awaited,
      canRewind: battleMap.canRewindTurn,
    );
    final hasChanged =
        seen.encounter != _seen.encounter ||
        seen.awaited != _seen.awaited ||
        seen.canRewind != _seen.canRewind ||
        !setEquals(seen.tokenIds, _seen.tokenIds);
    _seen = seen;

    if (!_follow() && hasChanged) notifyListeners();
  }

  // The ids of the attacks and casts that waited for an answer when their turn or
  // the encounter ended, for the dice panel of the open screen.
  Stream<String> get cancelledRolls => _cancelledRolls.stream;

  // Tells the open screen that a turn was taken back, see
  // RollHistoryController.isRewound.
  Stream<void> get turnsRewound => _turnsRewound.stream;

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
          if (_isDisposed) return;

          casts?.shieldLater();
          _sendAsked();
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
    // The starts of the turns this device went through alone, see
    // BattleMapController.connect.
    if (_joins != battleMap.joins) {
      _joins = battleMap.joins;
      _states.clear();
    }
    var hasChanged = encounter != null && _takeBack(encounter);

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

    if (_dropAwaited()) hasChanged = true;
    if (_closeTurn(encounter)) hasChanged = true;
    _keepTurn(encounter);

    if (hasChanged) notifyListeners();
    return hasChanged;
  }

  // The turn is over for the whole table: a test that was not rolled in it and an
  // attack without an answer come to nothing. At the end of the fight all of them
  // do, those of who has no initiative too. The device that asked for them tells
  // the others. Returns whether there were any.
  bool _dropAwaited() {
    final tests = this.tests;
    final shown = battleMap.map.encounter;
    final confirmedId = battleMap.confirmedTurnId;
    final isFightOver = _openTurnId != null && !(shown?.hasBegun ?? false);
    if (tests == null) return false;
    if (!isFightOver && (shown == null || confirmedId == null)) return false;

    final (:testIds, :settledIds, :attackIds) = tests.askedOutside({
      if (!isFightOver) ...[shown!.turnId, confirmedId!],
    });
    settledIds.forEach(tests.cancel);
    if (testIds.isEmpty && attackIds.isEmpty) return false;

    _droppedAttackIds.addAll(attackIds);
    for (final id in testIds) {
      _droppedTests[id] = tests.requestById(id)!;
    }

    void drop(TurnRolls rolls, void Function(void Function(Character)) change) {
      rolls.attacks.settle(tests.answerTo);
      for (final attack in rolls.attacks.awaited) {
        if (!attackIds.remove(attack.id)) continue;

        rolls.attacks.cancel(attack);
        _onDropped(rolls, attack.result?.id ?? attack.id, attackId: attack.id);
      }
      if (rolls.casts.values.any(_isDropped)) {
        final castIds = [
          for (final cast in rolls.casts.values)
            if (_isWhollyDropped(cast)) cast.rollId,
        ];
        change((character) => _dropCasts(character.combat, rolls));
        for (final id in castIds) {
          _onDropped(rolls, id);
        }
      }
    }

    // Those whose token was taken off the map too.
    for (final hero in heroes.all) {
      if (heroes.turnRollsOf(hero.id) case final rolls?) {
        drop(rolls, (change) {
          change(hero);
          heroes.update(hero);
        });
      }
    }
    final npcTokens = {
      for (final (:token, encounterId: _, turns: _, round: _)
          in _progress.values)
        token.id: token,
      for (final token in battleMap.map.tokens) token.id: token,
    }.values.where((token) => token.kind == BattleMapTokenKind.npc);
    for (final token in npcTokens) {
      if (_sheetOf(token) case (character: _, :final rolls)?) {
        drop(rolls, (change) {
          _change(token, (character, _, _) {
            change(character);
            return character;
          });
        });
      }
    }
    // Of those whose sheet is gone.
    for (final id in attackIds) {
      tests.cancelRoll(id, attackId: id);
    }
    testIds.forEach(tests.cancel);
    return true;
  }

  bool _isDropped(AwaitedCast cast) =>
      cast.testIds.any(_droppedTests.containsKey);

  bool _isWhollyDropped(AwaitedCast cast) =>
      cast.testIds.isNotEmpty && cast.testIds.every(_droppedTests.containsKey);

  // A spell works on those of its targets who have rolled, and is over when
  // nobody has.
  void _dropCasts(CharacterCombat combat, TurnRolls rolls) {
    for (final MapEntry(key: spellId, value: cast)
        in rolls.casts.entries.toList()) {
      if (!_isDropped(cast)) continue;

      rolls.casts.remove(spellId);
      if (!_isWhollyDropped(cast)) continue;

      rolls.forgetCast(spellId);
      for (final spell in combat.spells) {
        if (spell.castId == cast.rollId &&
            !ActiveSpellService.isZoneOnMap(spell)) {
          combat.removeSpell(spell);
        }
      }
    }
  }

  // The turn is over for the whole table, or the time before the fight, or the
  // fight: the damage of the hits and casts that was not rolled is not ready any
  // more, whoever made them. Returns whether it was over.
  bool _closeTurn(Encounter? encounter) {
    final turnId = encounter != null && encounter.hasBegun
        ? encounter.turnId
        : null;
    if (turnId == _openTurnId) return false;
    if (turnId != null && turnId != battleMap.confirmedTurnId) return false;

    // TODO: Consider holding "begin the fight" back until the table confirms it,
    // with a spinner, as the end of a turn. Now the game master sees the first
    // turn at once, and what an NPC hits before the confirmation is cleared here.
    _openTurnId = turnId;

    for (final hero in heroes.all) {
      heroes.turnRollsOf(hero.id)?.endTurn();
    }
    for (final token in battleMap.map.tokens) {
      if (token.kind == BattleMapTokenKind.npc) {
        npcs.turnRollsOf(token.id).endTurn();
      }
    }
    return true;
  }

  // Brings [rolls] back to [saved], but for what has come to nothing since.
  Character _bringBack(
    Character character,
    CharacterTurnState state,
    TurnRolls rolls,
    TurnRolls saved,
  ) {
    final back = state.applyTo(character);
    rolls.restore(saved);
    for (final attack in rolls.attacks.awaited) {
      if (_droppedAttackIds.contains(attack.id)) rolls.attacks.cancel(attack);
    }
    if (_droppedRollIds.contains(rolls.stuntsAwaited?.id)) {
      rolls.stuntsAwaited = null;
    }
    _dropCasts(back.combat, rolls);
    return back;
  }

  // Remembers how all are at the start of the turn, once it has given the actions
  // back and ended the effects: a rewind does not start it anew.
  void _keepTurn(Encounter? encounter) {
    final fight = encounter != null && encounter.hasBegun ? encounter : null;
    rollHistory.turnId = fight?.turnId;
    tests?.turnId = fight?.turnId;

    _states.removeWhere((state) => state.encounterId != fight?.id);
    if (fight == null) return;

    // The number of a turn only grows, so a later one has never come: what led to
    // it was not sent. The start of this one is known then, and is not now.
    _states.removeWhere((state) => state.turn > fight.turn);
    if (_states.lastOrNull?.turn == fight.turn) return;

    _states.add((
      encounterId: fight.id,
      turn: fight.turn,
      progress: {..._progress},
      heroes: [
        for (final hero in heroes.all)
          // One that is still being created takes no part in anything.
          if (hero.status == CharacterStatus.completed)
            if (heroes.turnRollsOf(hero.id) case final rolls?)
              (
                id: hero.id,
                state: CharacterTurnState.of(hero),
                rolls: rolls.copy(),
              ),
      ],
      npcs: [
        for (final npc in npcs.npcs)
          (npc: npc, state: CharacterTurnState.of(npc.character)),
      ],
      copies: [
        for (final token in battleMap.map.tokens)
          if (token.kind == BattleMapTokenKind.npc)
            if (_sheetOf(token) case (:final character, :final rolls))
              (
                token: token,
                state: CharacterTurnState.of(character),
                rolls: rolls.copy(),
              ),
      ],
      npcStunts: npcs.stuntsAwaited,
      lateHits: {},
      lateHealings: {},
      lateMana: {},
    ));
    if (_states.length > _maxStates) _states.removeAt(0);
  }

  // The remembered starts of the turns that came after the turn [turnId]: what was
  // done in it and came late has to be in them, as those turns do not take it back.
  Iterable<_TurnState> _startsAfter(String? turnId) => _states.where(
    (state) => Encounter.isBefore(turnId, '${state.encounterId}:${state.turn}'),
  );

  // Takes damage that came after its turn off the hero in the remembered starts
  // of the later ones. The sheet itself takes it by HeroDamageService, where
  // [replaced] is what the damage it replaces took.
  void addToStarts(DamageDealt damage, {HeroHit? replaced}) =>
      _changeStarts(damage, (hero, state) {
        final taken = HeroDamageService.apply(
          hero,
          damage,
          replaced: state.lateHits[damage.replacesId] ?? replaced,
        );
        state.lateHits[damage.id] = taken.hit;
        return taken.hero;
      });

  // The same for Health that came after its turn, which HealingService gives.
  void addHealthToStarts(HealthGiven given, {Healing? replaced}) =>
      _changeStarts(given, (hero, state) {
        final healed = HealingService.apply(
          hero,
          given,
          replaced: state.lateHealings[given.replacesId] ?? replaced,
        );
        if (healed == null) return hero;

        state.lateHealings[given.id] = healed.healing;
        return healed.hero;
      });

  // The same for Mana, of a hero or of the copy of an NPC.
  void addManaToStarts(ManaChanged change, {ManaTook? replaced}) {
    void take(Character character, _TurnState state) {
      final taken = ManaService.apply(
        character,
        change,
        replaced: state.lateMana[change.replacesId] ?? replaced,
      );
      if (taken != null) state.lateMana[change.id] = taken.took;
    }

    if (change.target.characterId == null) {
      _changeCopyStarts(change.target.tokenId, change.turnId, take);
    } else {
      _changeStarts(change, (hero, state) {
        take(hero, state);
        return hero;
      });
    }
  }

  // The same for a fall, of a hero or of the copy of an NPC.
  void addFallToStarts(KnockedDown knock) {
    void fall(Character character) =>
        character.combat.fall(losesPrepared: knock.losesPrepared);

    if (knock.target.characterId == null) {
      _changeCopyStarts(
        knock.target.tokenId,
        knock.turnId,
        (character, _) => fall(character),
      );
    } else {
      _changeStarts(knock, (hero, _) {
        fall(hero);
        return hero;
      });
    }
  }

  void _changeStarts(
    SheetEvent event,
    Character Function(Character hero, _TurnState state) change,
  ) {
    final id = event.target.characterId;
    final hero = id == null ? null : heroes.byId(id);
    if (hero == null) return;

    for (final state in _startsAfter(event.turnId)) {
      final index = state.heroes.indexWhere((one) => one.id == id);
      if (index < 0) continue;

      final one = state.heroes[index];
      state.heroes[index] = (
        id: one.id,
        state: CharacterTurnState.of(change(one.state.applyTo(hero), state)),
        rolls: one.rolls,
      );
    }
  }

  // The same for the bonus Health of the copy of an NPC. The map keeps the rest of
  // its Health.
  void _takeBonusFromStarts(String tokenId, int bonusLost, String? turnId) =>
      _changeCopyStarts(
        tokenId,
        turnId,
        (character, _) => character.combat.bonusHealth -= bonusLost,
      );

  void _changeCopyStarts(
    String tokenId,
    String? turnId,
    void Function(Character character, _TurnState state) change,
  ) {
    for (final state in _startsAfter(turnId)) {
      final index = state.copies.indexWhere((one) => one.token.id == tokenId);
      if (index < 0) continue;

      final one = state.copies[index];
      final sheet = _sheetOf(one.token);
      if (sheet == null) continue;

      final character = one.state.applyTo(sheet.character);
      change(character, state);
      state.copies[index] = (
        token: one.token,
        state: CharacterTurnState.of(character),
        rolls: one.rolls,
      );
    }
  }

  ({Character character, TurnRolls rolls})? _sheetOf(BattleMapToken token) {
    switch (token.kind) {
      case BattleMapTokenKind.hero:
        final hero = heroes.byId(token.sourceId);
        final rolls = heroes.turnRollsOf(token.sourceId);
        return hero == null || rolls == null
            ? null
            : (character: hero, rolls: rolls);
      case BattleMapTokenKind.npc:
        final npc = npcs.copyOf(token);
        return npc == null
            ? null
            : (character: npc.character, rolls: npcs.turnRollsOf(token.id));
    }
  }

  // Deals with the turns taken back that are new to this device: brings back the
  // start of the first of them it knows. Returns whether it has.
  bool _takeBack(Encounter encounter) {
    final turns = [
      for (final turn in encounter.rewoundTurns)
        if (!_rewoundIds.contains(encounter.turnIdOf(turn))) turn,
    ];
    // Not one that only this device has taken back, while it was alone: the table
    // may still take it back.
    _rewoundIds
      ..clear()
      ..addAll(encounter.rewoundTurns.map(encounter.turnIdOf));
    tests?.rewoundTurnIds = {..._rewoundIds};
    rollHistory.rewoundTurnIds = {..._rewoundIds};
    if (turns.isEmpty) return false;

    final index = _states.indexWhere(
      (state) =>
          state.encounterId == encounter.id && turns.contains(state.turn),
    );
    for (final turn in turns) {
      rollHistory.rewindTurn(encounter.turnIdOf(turn));
      tests?.rewindTurn(encounter.turnIdOf(turn), leavesOwn: index < 0);
    }
    if (index >= 0) {
      _restore(_states[index]);
      _states.removeRange(index, _states.length);
    }
    _turnsRewound.add(null);
    return index >= 0;
  }

  void _restore(_TurnState saved) {
    // They came to this device in that turn, and are not in the fight any more.
    final known = {
      for (final hero in saved.heroes) hero.id,
      for (final copy in saved.copies) copy.token.id,
    };
    for (final MapEntry(key: id, value: progress) in _progress.entries) {
      if (saved.progress.containsKey(id) ||
          known.contains(id) ||
          known.contains(progress.token.sourceId)) {
        continue;
      }

      _change(progress.token, (character, _, _) {
        character.combat.endEncounter();
        return character;
      });
    }
    _progress
      ..clear()
      ..addAll(saved.progress);

    for (final (:id, :state, :rolls) in saved.heroes) {
      final hero = heroes.byId(id);
      final now = heroes.turnRollsOf(id);
      if (hero == null || now == null) continue;

      heroes.bringBack(_bringBack(hero, state, now, rolls));
    }
    // Before their copies, which share the values set by hand.
    for (final (:npc, :state) in saved.npcs) {
      final now = npcs.npcById(npc.id);
      if (now == null) continue;

      npcs.update(
        now.copyWith(
          character: state.applyTo(now.character),
          defenseOverride: () => npc.defenseOverride,
          speedOverride: () => npc.speedOverride,
          armorRatingOverride: () => npc.armorRatingOverride,
        ),
      );
    }
    for (final (:token, :state, :rolls) in saved.copies) {
      _change(
        battleMap.map.tokenById(token.id) ?? token,
        (character, now, _) => _bringBack(character, state, now, rolls),
      );
    }
    final stunts = saved.npcStunts;
    npcs.stuntsAwaited = _droppedRollIds.contains(stunts?.result.id)
        ? null
        : stunts;
  }

  Character _end(
    Character character,
    TurnRolls rolls,
    TargetActionResolver targets,
  ) {
    TurnRunner.endEncounter(
      character,
      rolls,
      targets,
      onDropped: (rollId, {attackId}) =>
          _onDropped(rolls, rollId, attackId: attackId),
    );
    return character;
  }

  // The attack or the cast [rollId] waits for nobody any more.
  void _onDropped(TurnRolls rolls, String rollId, {String? attackId}) {
    tests?.cancelRoll(rollId, attackId: attackId);
    _droppedRollIds.add(rollId);
    if (rolls.stuntsAwaited?.id == rollId) rolls.stuntsAwaited = null;
    if (npcs.stuntsAwaited?.result.id == rollId) npcs.stuntsAwaited = null;
    _cancelledRolls.add(rollId);
  }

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
    npcs
      ..onBonusLost = null
      ..onManaChanged = null
      ..onFall = null;
    battleMap.removeListener(_onMapChanged);
    unawaited(_cancelledRolls.close());
    unawaited(_turnsRewound.close());
    super.dispose();
  }
}
