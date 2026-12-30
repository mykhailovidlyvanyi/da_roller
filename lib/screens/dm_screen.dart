//lib/screens/dm_screen.dart

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/widgets/battle_map/roll_panels.dart';
import 'package:da_roller/widgets/battle_map/spell_casts_panel.dart';
import 'package:da_roller/widgets/battle_map/spell_deaths_panel.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/controllers/spell_turn_roller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/models/battle_map/battle_rules.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/widgets/battle_map/battle_map_status.dart';
import 'package:da_roller/widgets/battle_map/character_status_card.dart';
import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_follow_up_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/models/spells/spell_cast.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/stunts/stunt_tables.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/character_actions_service.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/npc_file_service.dart';
import 'package:da_roller/services/stunt_cost_service.dart';
import 'package:da_roller/services/target_test_service.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

import 'package:da_roller/widgets/common/borrowed_focus.dart';
import 'package:da_roller/widgets/common/measure_size.dart';
import 'package:da_roller/widgets/common/raised_panel.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/history/roll_history_drawer.dart';
import 'package:da_roller/widgets/dice/mishap/magic_mishap_drawer.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/dm/npc_edit_form.dart';
import 'package:da_roller/widgets/dm/npc_hero_sheet.dart';
import 'package:da_roller/widgets/dm/npc_tests_panel.dart';
import 'package:da_roller/widgets/effects/confetti_overlay.dart';
import 'package:da_roller/widgets/table/game_table_button.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_button.dart';
import 'package:da_roller/widgets/battle_map/battle_map_switcher.dart';

// The game master's screen: NPCs as tabs, each with its stat block, and a
// dice panel that rolls for the open NPC. The app has no link to it yet; it
// opens at the "/dm" route, "#/dm" on the web.
//
// At a table the game master sits as "GM". The rolls of every NPC that
// shares its rolls go to the players as "GM (name of the NPC)", the NPCs
// added after joining included.
class DmScreen extends StatefulWidget {
  static const routeName = '/dm';

  // The name of the game master at the table.
  static const gmName = 'GM';

  // Tests pass their own controller; the screen creates one otherwise.
  final NpcRosterController? roster;

  // Exports NPCs to a file and imports them back.
  final NpcFileService fileService;

  // Rolls of the NPCs and of the players at the table. The screen keeps its
  // own when none is given.
  final RollHistoryController? rollHistory;

  // The table the game master sits at. The screen keeps its own when none
  // is given.
  final GameTableController? gameTable;

  // The battle map this device shares. Without it there is no button to it.
  final BattleMapController? battleMap;

  // Keeps the turns of the NPCs in step with the fight on the battle map.
  // Without it the game master counts them on the sheets.
  final EncounterTurnsController? turns;

  // Puts what the NPCs cast on the battle map. Without it a spell stays on the
  // sheet of its caster.
  final SpellEffectsController? spellEffects;

  // See GameScreen.spellCasts.
  final SpellCastsController? spellCasts;

  // Asks to confirm the deaths some spells answer to. Without it nothing comes of them.
  final SpellDeathsController? spellDeaths;

  // The tests asked of the NPCs on the map, which the game master rolls.
  // Without it there are none.
  final TargetTestsController? targetTests;

  // The heroes of this device, by their ids. Attacks of the NPCs on their
  // tokens hit on their Defence; without them every one may hit.
  final Character? Function(String characterId)? heroById;

  // See BattleRules.resolvesAttacks.
  final bool resolvesAttacks;

  // Tests roll set dice with it; the dice panel rolls otherwise.
  final DiceRoller? diceRoller;

  const DmScreen({
    super.key,
    this.roster,
    this.fileService = const NpcFileService(),
    this.rollHistory,
    this.gameTable,
    this.battleMap,
    this.turns,
    this.spellEffects,
    this.spellCasts,
    this.spellDeaths,
    this.targetTests,
    this.heroById,
    this.resolvesAttacks = BattleRules.resolvesAttacks,
    this.diceRoller,
  });

  // How a roll of [npcName] reads at the table and in the roll history.
  static String rollerName(String npcName) => '$gmName ($npcName)';

  @override
  State<DmScreen> createState() => _DmScreenState();
}

typedef _RolledStunts = ({int stuntPoints, DiceRoll roll});

class _DmScreenState extends State<DmScreen> {
  // Widest the form gets, as in NpcEditForm, so the stunts panel lines up
  // with it.
  static const _sheetMaxWidth = 640.0;

  late final NpcRosterController _roster;
  late final bool _ownsRoster;

  late final RollHistoryController _rollHistory;
  late final bool _ownsRollHistory;

  late final GameTableController _gameTable;
  late final bool _ownsGameTable;

  late final _dice = DiceRollController(
    roller: widget.diceRoller,
    onRolled: _recordRoll,
  );

  // The NPC the running roll is for. Rolls of the dice panel itself are for
  // the open NPC.
  String? _rollingNpcId;

  // The label of the token that makes the running test, as it tells copies of
  // one NPC apart. Null for other rolls.
  String? _rollingTokenName;

  // The active token of the battle map. The sheet shows its copy of the NPC.
  final _activeToken = ValueNotifier<String?>(null);

  // Keeps the sheets and the battle map as they are when another NPC, with a
  // turn of its own, comes around them.
  final _switcherKey = GlobalKey();

  late final _targets = TargetActionResolver(
    battleMap: widget.battleMap,
    npcs: _roster,
    heroById: widget.heroById,
    tests: widget.targetTests,
    rollHistory: _rollHistory,
    actorId: () => _openToken?.id,
    isGameMaster: true,
    onHealthRefused: _tellHealthRefused,
  );

  // Rolls what the spells on the tokens wait for from turn to turn. Null without a
  // battle map.
  late final _spellTurns = switch (widget.battleMap) {
    final battleMap? => SpellTurnRoller(
      battleMap: battleMap,
      targets: _targets,
      resolvesAttacks: widget.resolvesAttacks,
      by: () => const BattleMapActor.gameMaster(),
      characterOf: (token) => _npcOfToken(token.id)?.character,
      roll: (token, roll) async {
        final npc = _npcOfToken(token.id);
        return npc == null
            ? null
            : _roll(
                npc,
                roll,
                tokenId: token.id,
                tokenName: token.label,
                isTest: true,
              );
      },
      canReroll: (result) => _followUps.canReroll(result),
      casts: widget.spellCasts,
      changeCombat: (token, change) {
        final npc = _npcOfToken(token.id);
        if (npc == null) return;

        change(npc.character.combat);
        _updateCopy(token.id, npc);
      },
    ),
    null => null,
  };

  void _onRerolled(DiceRollResult first, DiceRollResult reroll) {
    _targets.rerollHit(first, reroll);
    _settleRoll(first, reroll: reroll);
  }

  // What waits for a failed test that could be made again goes on: it was, or it
  // stands.
  void _settleRoll(DiceRollResult first, {DiceRollResult? reroll}) {
    _spellTurns?.settleRoll(first, reroll: reroll);

    final record = _testRecords.remove(first.id);
    widget.targetTests?.settleRoll(
      first.id,
      reroll: reroll == null ? null : record?.call(reroll),
    );
  }

  // How the other devices see the tests of the NPCs that may be made again, by the
  // ids of their rolls.
  final Map<String, RollRecord Function(DiceRollResult result)> _testRecords =
      {};

  List<SpellEscapeButton> _escapesOf(TokenEffect effect) =>
      switch (_spellTurns) {
        final roller? => spellEscapeButtons(roller, effect, context.l10n),
        null => const [],
      };

  void _tellHealthRefused(RollTarget target, HealthRefusalReason reason) {
    if (!mounted) return;

    _showMessage(healthRefusedText(context.l10n, target.name, reason));
  }

  // The magic mishap, reroll and talent reminder of the last roll, each of the
  // copy that rolled. A mishap dims the screen as it does for a player.
  late final _followUps = RollFollowUpController(
    onRerolled: _onRerolled,
    onRerollGone: _settleRoll,
  );

  // The settled opposed tests the game master put away.
  final Set<String> _dismissedTests = {};

  // The NPC whose roll the stunt points came from. The stunts button and
  // panel show only while it is open, and come back with it.
  String? _stuntsNpcId;

  // The stunt points the stunts panel shows; null while it is closed. It
  // follows the stunt points of the dice panel, as on the game screen.
  _RolledStunts? _stunts;

  bool _showRollHistory = false;

  // Stunt points the confetti celebrates; null while there is none.
  int? _confettiStunts;

  double _dicePanelHeight = 0;

  // Whether the battle map takes the place of the NPCs.
  bool _showsBattleMap = false;

  // Whether the grimoire of the copy that acts is open over the battle map.
  bool _isMapGrimoireOpen = false;

  // Whether the attributes column of a saved NPC's sheet is folded.
  bool _attributesFolded = false;

  @override
  void initState() {
    super.initState();
    _ownsRoster = widget.roster == null;
    _roster = widget.roster ?? NpcRosterController();
    _ownsRollHistory = widget.rollHistory == null;
    _rollHistory = widget.rollHistory ?? RollHistoryController();
    _ownsGameTable = widget.gameTable == null;
    _gameTable =
        widget.gameTable ??
        GameTableController(
          rollHistory: _rollHistory,
          battleMap: widget.battleMap,
        );
    // A hero of this device may have come to the table first.
    unawaited(_gameTable.rename(DmScreen.gmName, isGameMaster: true));
    _dice.addListener(_updateStuntsOnRoll);
    _answers = widget.targetTests?.attacksAnswered.listen(
      (answer) => _onAttackAnswered(answer.attackId, answer.isHit),
    );
    _refusals = widget.targetTests?.healthRefused.listen(
      (refusal) => _tellHealthRefused(refusal.given.target, refusal.reason),
    );
    _stoppedCasts = widget.spellCasts?.stoppedCasts.listen(_forgetRoll);
    _cancelledRolls = widget.turns?.cancelledRolls.listen(_forgetRoll);
    _rewinds = widget.turns?.turnsRewound.listen((_) => _forgetRewound());
    _restoreAwaitedStunts();
    for (final listenable in _testSources) {
      listenable?.addListener(_cancelGoneTests);
    }
    _cancelGoneTests();
    _roster.addListener(_followUps.forgetGone);
    widget.battleMap?.addListener(_followUps.forgetGone);
    _openNpcId = _roster.selected?.id;
    _roster.addListener(_closeCopyOfOther);
    _activeToken.addListener(_forgetMapGrimoire);
    widget.battleMap?.addListener(_followTurn);
    _dice.addListener(_followTurn);
  }

  @override
  void dispose() {
    widget.battleMap?.removeListener(_followTurn);
    _dice.removeListener(_followTurn);
    unawaited(_answers?.cancel());
    unawaited(_refusals?.cancel());
    unawaited(_stoppedCasts?.cancel());
    unawaited(_cancelledRolls?.cancel());
    unawaited(_rewinds?.cancel());
    _roster.removeListener(_closeCopyOfOther);
    _roster.removeListener(_followUps.forgetGone);
    widget.battleMap?.removeListener(_followUps.forgetGone);
    _followUps.dispose();
    for (final listenable in _testSources) {
      listenable?.removeListener(_cancelGoneTests);
    }
    _dice.removeListener(_updateStuntsOnRoll);
    _dice.dispose();
    if (_ownsGameTable) _gameTable.dispose();
    if (_ownsRollHistory) _rollHistory.dispose();
    if (_ownsRoster) _roster.dispose();
    _activeToken.dispose();
    super.dispose();
  }

  String _displayName(Npc npc) {
    final name = npc.name.trim();
    return name.isEmpty ? context.l10n.npcUnnamed : name;
  }

  // -- Copies on the battle map ---------------------------------------------

  // The NPC that was open last, to tell when another one is.
  String? _openNpcId;

  // The grimoire goes with the sheet of the copy that acted.
  void _forgetMapGrimoire() => _isMapGrimoireOpen = false;

  // Another NPC is open now, so the copy that acted does no more.
  void _closeCopyOfOther() {
    final openId = _roster.selected?.id;
    if (openId == _openNpcId) return;

    _openNpcId = openId;
    if (_activeToken.value != null && _openToken == null) {
      _activeToken.value = null;
    }
  }

  // The active token while it is a copy of the open NPC. Null when the sheet
  // shows the NPC itself, which its new copies start from.
  BattleMapToken? get _openToken {
    final id = _activeToken.value;
    final token = id == null ? null : widget.battleMap?.map.tokenById(id);

    return token != null &&
            token.kind == BattleMapTokenKind.npc &&
            token.sourceId == _roster.selected?.id
        ? token
        : null;
  }

  // The turn the active token has followed already, so another one the game
  // master chooses in it stays.
  ({String fightId, int turn})? _followedTurn;

  // The NPC whose turn comes acts on the battle map. The turn of a hero leaves
  // the choice as it is. The sheets never change by themselves: a turn that came
  // while they were open is followed once the map is.
  void _followTurn() {
    final map = widget.battleMap?.map;
    final encounter = map?.encounter;
    if (!_showsBattleMap || _dice.isRolling) return;
    if (encounter == null || !encounter.hasBegun) return;

    final turn = (fightId: encounter.id, turn: encounter.turn);
    if (turn == _followedTurn) return;
    _followedTurn = turn;

    final token = map?.currentToken;
    if (token?.kind != BattleMapTokenKind.npc) return;
    final index = _roster.npcs.indexWhere((npc) => npc.id == token?.sourceId);
    if (index < 0) return;

    // The token first: another open NPC would take back one that is not its own.
    _activeToken.value = token?.id;
    _roster.select(index);
  }

  void _updateCopy(String tokenId, Npc changed) {
    final combat = changed.character.combat;

    _roster.updateCopy(tokenId, changed);
    widget.battleMap?.perform(
      SetBattleMapTokenHealth(
        tokenId: tokenId,
        health: combat.currentHealth,
        maxHealth: combat.maxHealth,
      ),
      by: const BattleMapActor.gameMaster(),
    );
  }

  void _castOnMap(String tokenId, SpellCast cast) {
    final npc = _npcOfToken(tokenId);
    if (npc == null) return;

    widget.spellEffects?.cast(
      cast,
      casterId: tokenId,
      character: npc.character,
    );
  }

  // Takes a walk out of the turn [turnNumber] of a copy. The table may hear of
  // it when the sheet of another copy is open already, or that turn is over.
  ValueChanged<int> _walkerOf(String tokenId, int turnNumber) => (meters) {
    final token = widget.battleMap?.map.tokenById(tokenId);
    final npc = token == null ? null : _roster.copyOf(token);
    if (!mounted ||
        npc == null ||
        turnNumber != _roster.turnRollsOf(tokenId).turnNumber) {
      return;
    }

    final character = npc.character;
    final allowance = CharacterActionsService.moveAllowance(
      character,
      speedOverride: npc.speedOverride,
    );
    if (allowance == null) return;

    final combat = character.combat..walk(meters, allowance);
    _updateCopy(
      tokenId,
      npc.copyWith(character: character.copyWith(combat: combat)),
    );
  };

  // -- Rolls ----------------------------------------------------------------

  Future<DiceRollResult?> _roll(
    Npc npc,
    DiceRoll roll, {
    String? tokenId,
    String? tokenName,
    bool isTest = false,
  }) async {
    if (_dice.isRolling) return null;

    final release = widget.turns?.hold();
    _rollingNpcId = npc.id;
    _rollingTokenName = tokenName;
    if (roll.canGenerateStunts) _stuntsNpcId = npc.id;
    setState(() => _confettiStunts = null);

    try {
      final result = await _dice.roll(roll);

      if (result != null && !isTest) {
        widget.turns?.reportRoll(
          result,
          tokenId: tokenId,
          by: const BattleMapActor.gameMaster(),
          hidesDetails:
              _roster.npcById(npc.id)?.hidesRollDetails ?? npc.hidesRollDetails,
        );
      }

      if (mounted && result != null) {
        final owner = _rollOwnerOf(npc.id, tokenId: tokenId);
        if (_followUps.handle(owner, result)) {
          setState(() {
            _stunts = null;
            _showRollHistory = false;
          });
        }
      }

      if (mounted && result != null) _celebrateStunts(result);

      return result;
    } catch (error) {
      if (mounted) {
        _showMessage(context.l10n.unableToRollDice(error.toString()));
      }
      return null;
    } finally {
      _rollingNpcId = null;
      _rollingTokenName = null;
      release?.call();
    }
  }

  void _celebrateStunts(DiceRollResult result) {
    if (!result.hasStunts) return;

    setState(() => _confettiStunts = result.stuntCount ?? 0);
  }

  StreamSubscription<AttackAnswered>? _answers;
  StreamSubscription<HealthRefusal>? _refusals;
  StreamSubscription<String>? _cancelledRolls;
  StreamSubscription<String>? _stoppedCasts;
  StreamSubscription<void>? _rewinds;

  // The turn was taken back, and what the dice panel shows of it goes too.
  void _forgetRewound() {
    _dice.forgetRolls(_rollHistory.isRewound);
    _followUps.forgetRolls(_rollHistory.isRewound);
    setState(() => _confettiStunts = null);
    _restoreAwaitedStunts();
  }

  void _forgetRoll(String rollId) {
    _dice.cancelRoll(rollId);
    _followUps.forgetRoll(rollId);
  }

  // The stunt points of an attack come only once it is known to hit. They stay
  // out of sight while another NPC is open, see _stuntsNpcId.
  void _onAttackAnswered(String attackId, bool? isHit) {
    final result = _dice.answerAttack(attackId, isHit: isHit);
    if (result == null) return;

    _roster.stuntsAwaited = null;
    if (_roster.selected?.id == _stuntsNpcId) _celebrateStunts(result);
  }

  void _onRollDropped(String rollId, {String? attackId}) {
    widget.targetTests?.cancelRoll(rollId, attackId: attackId);
    _forgetRoll(rollId);
    if (_roster.stuntsAwaited?.result.id == rollId) {
      _roster.stuntsAwaited = null;
    }
  }

  // The screen may have been closed while the attack waited, see
  // TurnRolls.stuntsAwaited.
  void _restoreAwaitedStunts() {
    final awaited = _roster.stuntsAwaited;
    final attackId = awaited?.result.roll.askedAttackId;
    if (awaited == null || attackId == null) return;

    _stuntsNpcId = awaited.npcId;
    _dice.restoreStunts(awaited.result);
    if (widget.targetTests?.answerTo(attackId) case (:final isHit)) {
      _onAttackAnswered(attackId, isHit);
    }
  }

  // The copy [tokenId] of the NPC, or the NPC its new copies start from.
  RollOwner _rollOwnerOf(String npcId, {String? tokenId}) {
    Npc? read() =>
        tokenId == null ? _roster.npcById(npcId) : _npcOfToken(tokenId);

    return RollOwner(
      read: () => read()?.character,
      write: (character) {
        final changed = read()?.copyWith(character: character);
        if (changed == null) return;

        if (tokenId == null) {
          _roster.update(changed);
        } else {
          _updateCopy(tokenId, changed);
        }
      },
      roll: (roll) async {
        final npc = read();
        if (npc == null) return null;

        return _roll(
          npc,
          roll,
          tokenId: tokenId,
          tokenName: tokenId == null
              ? null
              : widget.battleMap?.map.tokenById(tokenId)?.label,
        );
      },
    );
  }

  // Every finished roll goes to the roll history and to the table. A roll of
  // the dice panel with no NPC open stays on this screen.
  void _recordRoll(DiceRollResult result) {
    final rollingId = _rollingNpcId;
    final rolling = rollingId == null ? null : _roster.npcById(rollingId);
    final npc = rolling ?? _roster.selected;
    final tokenName = rolling == null ? _openToken?.label : _rollingTokenName;

    if (result.roll.canGenerateStunts) {
      _roster.stuntsAwaited = npc != null && result.isAwaitingAnswer
          ? (npcId: npc.id, result: result)
          : null;
    }

    final record = RollRecord.local(
      characterId: npc?.id ?? DmScreen.gmName,
      characterName: npc == null
          ? DmScreen.gmName
          : DmScreen.rollerName(tokenName ?? _displayName(npc)),
      result: result,
      hidesDetails: npc?.hidesRollDetails ?? false,
      turnId: _rollHistory.turnId,
    );

    _rollHistory.add(record);

    if (npc != null) {
      unawaited(_gameTable.shareRoll(record));
    }
  }

  // -- Tests of the NPCs ----------------------------------------------------

  // What decides which tests there is still an NPC for.
  List<Listenable?> get _testSources => [
    widget.targetTests,
    widget.battleMap,
    _roster,
    _gameTable,
  ];

  Npc? _npcOfToken(String tokenId) {
    final token = widget.battleMap?.map.tokenById(tokenId);

    return token == null ? null : _roster.copyOf(token);
  }

  // The tokens of the NPCs this device has had. Another game master at the table
  // may have others.
  final _ownNpcTokens = <String>{};

  // Nobody can roll for an NPC that left the map or was deleted, so the caster
  // does not wait for it. The tests such an NPC asked for are over too.
  void _cancelGoneTests() {
    final tests = widget.targetTests;
    final map = widget.battleMap?.map;
    if (tests == null || map == null) return;

    _ownNpcTokens.addAll([
      for (final token in map.tokens)
        if (_roster.npcById(token.sourceId) != null) token.id,
    ]);
    final isOnlyGameMaster = _gameTable.isOnlyGameMaster;
    bool isGone(String tokenId) =>
        map.tokenById(tokenId) == null ||
        (_npcOfToken(tokenId) == null &&
            (isOnlyGameMaster || _ownNpcTokens.contains(tokenId)));

    for (final (:request, :side) in tests.involvingNpcs) {
      if ((tests.isAwaiting(request.id, side) ||
              tests.mayReroll(request.id, side)) &&
          isGone(request.partyOf(side).tokenId)) {
        tests.cancel(request.id);
      }
    }
    for (final request in tests.askedByNpcs) {
      if (isGone(request.initiator.tokenId)) {
        tests.cancel(request.id);
      }
    }
  }

  // The tests the NPCs have to roll, and the opposed ones that are settled.
  List<NpcTest> _npcTests(TargetTestsController tests) => [
    for (final (:request, :side) in tests.involvingNpcs)
      if (_npcOfToken(request.partyOf(side).tokenId) case final npc?)
        if (tests.isAwaiting(request.id, side))
          (
            npc: npc,
            request: request,
            side: side,
            wasTied: tests.wasTied(request.id),
            mayReroll: false,
            winner: null,
          )
        else if (tests.mayReroll(request.id, side))
          (
            npc: npc,
            request: request,
            side: side,
            wasTied: false,
            mayReroll: true,
            winner: null,
          )
        else if (tests.outcomeOf(request.id) case TestWon(:final winner)
            when request.isOpposed && !_dismissedTests.contains(request.id))
          (
            npc: npc,
            request: request,
            side: side,
            wasTied: false,
            mayReroll: false,
            winner: winner,
          ),
  ];

  Future<void> _rollTest(NpcTest test, DiceRoll roll) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final (:npc, :request, :side, wasTied: _, mayReroll: _, winner: _) = test;
    final roller = request.partyOf(side).name;

    final result = await _roll(
      npc,
      TargetTestService.asTestRoll(
        ActiveSpellService.withTestEffects(
          CombatEffectService.applyTo(
            roll,
            character: npc.character,
            nameOf: (effect) => getCombatEffectName(effect.kind, languageCode),
          ),
          character: npc.character,
          nameOf: (spell) => getSpellName(spell, languageCode),
          isAgainstSpellpower: request.isAgainstSpellpowerOf(side),
          castSpellId: request.source.spellId,
        ),
        request,
        side,
      ),
      tokenId: request.partyOf(side).tokenId,
      tokenName: roller,
      isTest: true,
    );
    if (result == null) return;

    _endNextTestEffects(request.partyOf(side).tokenId);
    RollRecord recordOf(DiceRollResult result) => RollRecord.local(
      characterId: npc.id,
      characterName: DmScreen.rollerName(roller),
      result: result,
      hidesDetails: npc.hidesRollDetails,
    );
    final canReroll = _followUps.canReroll(result);
    if (canReroll) _testRecords[result.id] = recordOf;
    widget.targetTests?.submitRoll(
      request.id,
      side,
      TargetTestService.testRollOf(
        result,
        recordOf(result),
        npc.character.attributes,
        canReroll: canReroll,
      ),
    );
  }

  // The copy may have changed while the dice were rolling.
  void _endNextTestEffects(String tokenId) {
    final npc = _npcOfToken(tokenId);
    if (npc == null) return;

    npc.character.combat.endNextTestEffects();
    _updateCopy(tokenId, npc);
  }

  Widget _buildAwaitedRolls(TargetTestsController targetTests) =>
      ListenableBuilder(
        listenable: Listenable.merge([
          targetTests,
          widget.battleMap,
          widget.spellCasts,
          widget.spellDeaths,
          _dice,
        ]),
        builder: (context, _) {
          final tests = _npcTests(targetTests);
          final spellTurns = _spellTurns;
          final steps = spellTurns?.steps ?? const <SpellTurnStep>[];
          final bumps = spellTurns?.bumps ?? const <SpellBump>[];
          final hasSpells = steps.isNotEmpty || bumps.isNotEmpty;
          final casts = switch ((widget.spellCasts, spellTurns)) {
            (final casts?, final roller?) => SpellCastsPanel.of(
              casts,
              roller,
              onOpenStunts: _openBloomStunts,
              canRoll: !_dice.isRolling,
            ),
            _ => null,
          };
          final deaths = switch (widget.spellDeaths) {
            final deaths? => SpellDeathsPanel.of(deaths),
            null => null,
          };
          if (tests.isEmpty && !hasSpells && casts == null && deaths == null) {
            return const SizedBox.shrink();
          }

          return RollPanels(
            isHistoryOpen: _showRollHistory,
            // The close button of the grimoire is at the top.
            isAtTop: _showsBattleMap && !_isMapGrimoireOpen,
            panelWidth: NpcTestsPanel.width,
            children: [
              ?deaths,
              ?casts,
              if (spellTurns != null && hasSpells)
                SpellTurnPanel(
                  roller: spellTurns,
                  steps: steps,
                  bumps: bumps,
                  canRoll: !_dice.isRolling,
                ),
              if (tests.isNotEmpty)
                NpcTestsPanel(
                  tests: tests,
                  canRoll: !_dice.isRolling,
                  onRoll: _rollTest,
                  onDismiss: (test) =>
                      setState(() => _dismissedTests.add(test.request.id)),
                ),
            ],
          );
        },
      );

  Future<void> _openSkinSelection() async {
    if (_dice.isRolling) return;

    final skin = await SkinSelectionScreen.pick(context, _dice.skin);

    if (skin != null) _dice.changeSkin(skin);
  }

  // -- Stunts and roll history ----------------------------------------------

  _RolledStunts? _rolledStunts() {
    final stuntPoints = _dice.stuntPoints;
    final roll = _dice.stuntRoll;

    if (stuntPoints == null || roll == null) return null;

    return (stuntPoints: stuntPoints, roll: roll);
  }

  void _updateStuntsOnRoll() {
    if (_stunts == null) return;

    final rolled = _rolledStunts();

    if (rolled != _stunts) setState(() => _stunts = rolled);
  }

  void _toggleStunts() {
    if (_stunts != null) {
      setState(() => _stunts = null);
      return;
    }

    final rolled = _rolledStunts();
    if (rolled == null || _followUps.mishap != null) return;

    setState(() {
      _stunts = rolled;
      _showRollHistory = false;
    });
  }

  // The stunt points of a dismissed Spellbloom are for spell stunts only.
  void _openBloomStunts(BloomPoints bloom) {
    if (_followUps.mishap != null) return;

    _stuntsNpcId = bloom.token.sourceId;
    setState(() {
      _stunts = (
        stuntPoints: bloom.points,
        roll: const DiceRoll(type: DiceRollType.spellcasting, diceCount: 3),
      );
      _showRollHistory = false;
    });
  }

  void _toggleRollHistory() {
    setState(() {
      _showRollHistory = !_showRollHistory;
      if (_showRollHistory) _stunts = null;
    });
  }

  // Room beside the panels that slide over the sheet. The battle map has no
  // attributes column, so there they are in the middle.
  EdgeInsets _sectionInsets(double maxWidth) {
    final insets = CharacterSheet.sectionInsets(
      maxWidth,
      attributesFolded: _attributesFolded,
    );

    return _showsBattleMap ? insets.copyWith(left: insets.right) : insets;
  }

  // Over the hero sheet of [npc] the panels are as wide as its sections, over
  // its form as wide as the form.
  EdgeInsets _drawerInsets(double maxWidth, Npc? npc) {
    final side = (maxWidth - _sheetMaxWidth) / 2;
    final insets = npc?.isSaved ?? false
        ? _sectionInsets(maxWidth)
        : EdgeInsets.only(left: max(0, side), right: max(0, side));

    return EdgeInsets.only(
      left: max(insets.left, RaisedPanel.shadowRoom),
      right: max(insets.right, RaisedPanel.shadowRoom),
    );
  }

  void _openBattleMap() {
    setState(() => _showsBattleMap = true);
    _followTurn();
  }

  void _closeBattleMap() => setState(() => _showsBattleMap = false);

  void _onDicePanelSizeChanged(Size size) {
    if (!mounted || size.height == _dicePanelHeight) return;

    setState(() => _dicePanelHeight = size.height);
  }

  // The sheet of the open NPC waits for the dice, so another one does not take
  // its place before they land.
  void _unlessRolling(VoidCallback change) {
    if (!_dice.isRolling) change();
  }

  void _openNpc(int index) => _unlessRolling(() => _roster.select(index));

  void _addNpc() => _unlessRolling(_roster.add);

  // -- NPCs -----------------------------------------------------------------

  Future<void> _confirmDelete(Npc npc) async {
    if (_dice.isRolling) return;

    final l10n = context.l10n;
    final name = _displayName(npc);
    final copies = widget.battleMap?.map.copiesOf(npc.id).length ?? 0;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: Text(l10n.npcDelete),
        content: Text(
          [
            l10n.npcDeleteConfirm(name),
            if (copies > 0) l10n.npcDeleteTokens(copies),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.npcDeleteAction),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    _roster.remove(npc.id);
    widget.battleMap?.perform(
      RemoveNpcFromBattleMap(npc.id),
      by: const BattleMapActor.gameMaster(),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export(List<Npc> npcs) async {
    final l10n = context.l10n;
    String message;

    try {
      final isSaved = await widget.fileService.export(npcs);

      // Cancelling the dialog needs no message.
      if (!isSaved) return;

      message = l10n.npcExported;
    } catch (error) {
      message = l10n.characterExportFailed(error.toString());
    }

    if (mounted) _showMessage(message);
  }

  // Adds the NPCs of a file as new tabs and opens the first of them.
  Future<void> _import() async {
    if (_dice.isRolling) return;

    final List<Npc>? npcs;

    try {
      npcs = await widget.fileService.import();
    } catch (_) {
      if (mounted) _showMessage(context.l10n.npcImportFailed);
      return;
    }

    if (!mounted || npcs == null) return;

    _roster.addAll(npcs);
  }

  // -- Layout ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final confettiStunts = _confettiStunts;

    return ListenableBuilder(
      listenable: Listenable.merge([
        _roster,
        widget.battleMap,
        widget.targetTests,
        widget.turns,
        widget.spellCasts,
        _activeToken,
        _followUps,
      ]),
      builder: (context, _) {
        final selected = _roster.selected;
        final openToken = _openToken;
        final hasMishap = _followUps.mishap != null;

        return Scaffold(
          backgroundColor: AppColors.background,
          // The battle map has its own top bar.
          appBar: _showsBattleMap
              ? null
              : _DimmedAppBar(
                  isDimmed: hasMishap,
                  appBar: AppBar(
                    backgroundColor: AppColors.background,
                    // Or it jumps to the middle on Apple devices with no NPC open.
                    centerTitle: false,
                    title: Text(l10n.dmTitle),
                    actions: [
                      if (widget.battleMap != null)
                        BattleMapButton(onPressed: _openBattleMap),
                      GameTableButton(
                        controller: _gameTable,
                        characterName: DmScreen.gmName,
                        isGameMaster: true,
                      ),
                      if (selected != null)
                        PopupMenuButton<bool>(
                          tooltip: l10n.npcExport,
                          icon: const Icon(Icons.download),
                          color: AppColors.surfaceRaised,
                          // True exports every NPC, false only the open one.
                          onSelected: (all) =>
                              _export(all ? _roster.npcs : [selected]),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: false,
                              child: Text(l10n.npcExportOne),
                            ),
                            PopupMenuItem(
                              value: true,
                              child: Text(l10n.npcExportAll),
                            ),
                          ],
                        ),
                      if (selected != null)
                        IconButton(
                          tooltip: l10n.npcDelete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _confirmDelete(selected),
                        ),
                    ],
                  ),
                ),
          body: Stack(
            children: [
              // The NPCs, or the battle map in their place.
              Positioned.fill(
                bottom: _dicePanelHeight,
                child: BorrowedFocus(
                  excluding: hasMishap,
                  child: _buildSheetOrMap(selected, openToken),
                ),
              ),

              // The tests of the NPCs, and what the spells wait for at the start
              // of a turn.
              if (widget.targetTests case final targetTests?)
                Positioned.fill(
                  top: 72,
                  bottom: _dicePanelHeight + 12,
                  child: BorrowedFocus(
                    excluding: hasMishap,
                    child: _buildAwaitedRolls(targetTests),
                  ),
                ),

              // Stunts panel, sliding out of the top edge of the dice panel.
              Positioned.fill(
                bottom: _dicePanelHeight,
                child: _buildStuntsDrawer(),
              ),

              // While a magic mishap is handled everything but its panel and
              // the dice panel is dimmed and cannot be used.
              Positioned.fill(
                bottom: _dicePanelHeight,
                child: hasMishap
                    ? const MagicMishapOverlay()
                    : const SizedBox.shrink(),
              ),
              Positioned.fill(
                bottom: _dicePanelHeight,
                child: MagicMishapDrawer(
                  followUps: _followUps,
                  dice: _dice,
                  insetsOf: (maxWidth) => _drawerInsets(maxWidth, selected),
                ),
              ),

              // Rolls of every NPC and of the players at the table, under the
              // tabs of the NPCs or the top bar of the battle map.
              Positioned.fill(
                top: _showsBattleMap
                    ? MediaQuery.paddingOf(context).top + kToolbarHeight
                    : _NpcTabs._height,
                bottom: _dicePanelHeight,
                child: RollHistoryDrawer(
                  isOpen: _showRollHistory,
                  onToggle: _toggleRollHistory,
                  history: _rollHistory,
                  entriesOf: () => _rollHistory.entries,
                  isGameMaster: true,
                ),
              ),

              // Confetti for the stunt points of a roll, as on the game
              // screen.
              if (confettiStunts != null) ...[
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      color: AppColors.scrim.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ConfettiOverlay(
                    text: l10n.stuntCount(confettiStunts),
                    onComplete: () {
                      if (mounted) setState(() => _confettiStunts = null);
                    },
                  ),
                ),
              ],

              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: MeasureSize(
                  onChange: _onDicePanelSizeChanged,
                  child: DicePanel(
                    controller: _dice,
                    onOpenSkinSelection: _openSkinSelection,
                    onToggleStunts: _toggleStunts,
                    isStuntsOpen: _stunts != null,
                    showsStunts: selected?.id == _stuntsNpcId,
                    onToggleHistory: _toggleRollHistory,
                    magicMishapRoll: _followUps.mishap?.castingRoll,
                    showsMagicMishap: !_followUps.isMishapBadgeDismissed,
                    onDismissMagicMishap: _followUps.dismissMishapBadge,
                    rerollOffer: _followUps.rerollOffer,
                    onReroll: _followUps.rollAgain,
                    onDismissReroll: _followUps.dismissReroll,
                    talentReminder: _followUps.talentReminder,
                    onDismissTalentReminder: _followUps.dismissTalentReminder,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // The sheet of the open NPC and the battle map, both with the turn of the
  // copy that acts.
  Widget _buildSheetOrMap(Npc? selected, BattleMapToken? openToken) {
    if (selected == null) {
      return _buildSwitcher(_EmptyRoster(onAdd: _addNpc, onImport: _import));
    }

    final npc = openToken == null
        ? selected
        : _roster.copyOf(openToken) ?? selected;

    return NpcHeroSheet(
      key: ValueKey('sheet-${npc.id}'),
      npc: npc,
      onChanged: openToken == null
          ? _roster.update
          : (changed) => _updateCopy(openToken.id, changed),
      onRoll: (roll) =>
          _roll(npc, roll, tokenId: openToken?.id, tokenName: openToken?.label),
      copies: widget.battleMap?.map.copiesOf(npc.id) ?? const [],
      openCopyId: openToken?.id,
      onCopyOpened: (id) {
        _unlessRolling(() => _activeToken.value = id);
      },
      attributesFolded: _attributesFolded,
      onAttributesFoldedChanged: (folded) =>
          setState(() => _attributesFolded = folded),
      onEdit: () => _roster.setSaved(npc.id, saved: false),
      targets: _targets,
      resolvesAttacks: widget.resolvesAttacks,
      turnRolls: openToken == null ? null : _roster.turnRollsOf(openToken.id),
      sharedTurn: widget.turns?.turnOf(
        openToken?.id,
        by: const BattleMapActor.gameMaster(),
      ),
      onMapGrimoireChanged: (isOpen) =>
          setState(() => _isMapGrimoireOpen = isOpen),
      onRollDropped: _onRollDropped,
      onSpellCast: openToken == null
          ? null
          : (cast) => _castOnMap(openToken.id, cast),
      caster: widget.spellCasts?.casterOf(openToken?.id),
      endSpell: (effect) => widget.spellEffects?.endOf(
        effect,
        by: const BattleMapActor.gameMaster(),
      ),
      escapesOf: _escapesOf,
      layoutBuilder: (sheet, turn) => _buildSwitcher(
        // An NPC in the form acts on the map all the same.
        selected.isSaved
            ? KeyedSubtree(
                key: ValueKey('sheet-${npc.id}-${openToken?.id}'),
                child: sheet,
              )
            : NpcEditForm(
                key: ValueKey('form-${npc.id}'),
                npc: selected,
                onChanged: _roster.update,
                onSave: () => _roster.setSaved(npc.id, saved: true),
              ),
        acting: openToken == null
            ? null
            : (token: openToken, npc: npc, turn: turn),
      ),
    );
  }

  Widget _buildSwitcher(
    Widget sheet, {
    ({BattleMapToken token, Npc npc, HeroTurn turn})? acting,
  }) {
    final turn = acting?.turn;

    return BattleMapSwitcher(
      key: _switcherKey,
      showsMap: _showsBattleMap,
      onCloseMap: _closeBattleMap,
      isMapCovered: turn?.isGrimoireOpen ?? false,
      mapBuilder: (_) => BattleMapBoard.gameMaster(
        controller: widget.battleMap!,
        onClose: _closeBattleMap,
        roster: _roster,
        activeToken: _activeToken,
        casts: widget.spellCasts,
        canChangeActive: () => !_dice.isRolling,
        status: acting == null
            ? null
            : _buildStatus(acting.token, acting.npc, acting.turn),
        turnControls: turn?.controls,
        initiative: turn?.initiative,
        onEndTurn: widget.turns?.endOf(by: const BattleMapActor.gameMaster()),
        onRewind: widget.turns?.rewindOf(by: const BattleMapActor.gameMaster()),
        actionPanelOf: turn == null
            ? null
            : (cost, onReach, target, onPickArea) => KeyedSubtree(
                key: ValueKey('actions-of-${acting?.token.id}'),
                child: turn.actionList(cost, onReach, target, onPickArea),
              ),
        turnNumber: turn?.turnNumber ?? 0,
        moveAllowance: turn?.moveAllowance,
        onWalked: acting == null
            ? null
            : _walkerOf(acting.token.id, acting.turn.turnNumber),
      ),
      sheet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NpcTabs(
            roster: _roster,
            onSelect: _openNpc,
            onAdd: _addNpc,
            onDelete: _confirmDelete,
            onImport: _import,
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(child: sheet),
        ],
      ),
    );
  }

  // How the copy that acts is doing, and which heroes it waits for.
  Widget _buildStatus(BattleMapToken token, Npc npc, HeroTurn turn) {
    final tests = widget.targetTests;

    return BattleMapStatus(
      card: CharacterStatusCard.of(
        turn.character,
        // The bars of another copy do not slide from those of this one.
        key: ValueKey('status-${token.id}'),
        name: token.label,
        speedOverride: npc.speedOverride,
        defenceOverride: npc.defenseOverride,
        armorOverride: npc.armorRatingOverride,
      ),
      attributes: turn.attributes,
      notes: [
        if (tests != null)
          for (final request in tests.awaitedFrom(token.id))
            // The game master rolls for an NPC, in NpcTestsPanel.
            if (!request.target.isNpc)
              if (tests.rollOf(request.id, TestSide.target) == null)
                TestNote(
                  context.l10n.targetTestWaitingFor(request.target.name),
                  key: ValueKey('target-test-waiting-${request.id}'),
                )
              else if (tests.mayReroll(request.id, TestSide.target))
                TestNote(
                  context.l10n.targetTestMayReroll(request.target.name),
                  key: ValueKey('target-test-reroll-${request.id}'),
                ),
      ],
    );
  }

  Widget _buildStuntsDrawer() {
    final token = _openToken;
    final npc = token == null ? _roster.selected : _roster.copyOf(token);
    final stunts = npc?.id == _stuntsNpcId ? _stunts : null;

    return Align(
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final insets = _drawerInsets(constraints.maxWidth, npc);

          return RisingDrawer(
            left: insets.left,
            right: insets.right,
            child: stunts == null
                ? null
                : ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.7,
                    ),
                    child: StuntsTable(
                      title: stunts.roll.type == DiceRollType.spellcasting
                          ? context.l10n.spellStunts
                          : context.l10n.combatStunts,
                      stunts: withOwnStunts(
                        stuntTableFor(stunts.roll.type) ?? const [],
                        npc?.customStuntsFor(stunts.roll.type) ?? const [],
                      ),
                      // Stars of an NPC are set in its form.
                      favoriteStuntIds: npc?.favoriteStuntIds ?? const [],
                      customStuntOwner: npc == null ? null : _displayName(npc),
                      stuntPoints: stunts.stuntPoints,
                      onSeizeInitiative: widget.turns?.seizeOf(
                        token?.id,
                        by: const BattleMapActor.gameMaster(),
                      ),
                      isFirst: widget.turns?.hasSeized(token?.id) ?? false,
                      costReductions: npc == null
                          ? const {}
                          : StuntCostService.reductions(
                              character: npc.character,
                              roll: stunts.roll,
                            ),
                      onClose: () => setState(() => _stunts = null),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

// The app bar, dimmed with the rest of the screen by a magic mishap.
class _DimmedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AppBar appBar;
  final bool isDimmed;

  const _DimmedAppBar({required this.appBar, required this.isDimmed});

  @override
  Size get preferredSize => appBar.preferredSize;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      BorrowedFocus(excluding: isDimmed, child: appBar),
      if (isDimmed)
        const Positioned.fill(
          child: MagicMishapOverlay(
            key: ValueKey('magic-mishap-app-bar-overlay'),
          ),
        ),
    ],
  );
}

// A row of NPC tabs with buttons that add a new one or import some from a
// file at the end. An NPC whose rolls are hidden from the players has a
// crossed eye. The "x" of a tab deletes its NPC, the open one or not. Tabs
// are dragged into another order: right away with a mouse, after a long
// press on a phone, where a plain drag scrolls the row.
class _NpcTabs extends StatelessWidget {
  static const double _height = 56;

  final NpcRosterController roster;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final ValueChanged<Npc> onDelete;
  final VoidCallback onImport;

  const _NpcTabs({
    required this.roster,
    required this.onSelect,
    required this.onAdd,
    required this.onDelete,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    final npcs = roster.npcs;

    final isTouch = switch (Theme.of(context).platform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => true,
      _ => false,
    };

    return SizedBox(
      height: _height,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        buildDefaultDragHandles: false,
        // Without the raised card the list puts under a dragged item.
        proxyDecorator: (child, _, _) =>
            Material(type: MaterialType.transparency, child: child),
        onReorderItem: roster.move,
        itemCount: npcs.length,
        itemBuilder: (context, index) {
          final npc = npcs[index];
          final tab = Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildTab(context, index),
            ),
          );

          return isTouch
              ? ReorderableDelayedDragStartListener(
                  key: ValueKey('npc-tab-${npc.id}'),
                  index: index,
                  child: tab,
                )
              : ReorderableDragStartListener(
                  key: ValueKey('npc-tab-${npc.id}'),
                  index: index,
                  child: tab,
                );
        },
        footer: Center(
          child: _AddOrImport(onAdd: onAdd, onImport: onImport),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, int index) {
    final l10n = context.l10n;
    final npc = roster.npcs[index];
    final name = npc.name.trim();
    final isOpen = index == roster.selectedIndex;

    return InputChip(
      avatar: npc.hidesRollDetails
          ? const Icon(Icons.visibility_off, size: 16, color: AppColors.muted)
          : null,
      tooltip: npc.hidesRollDetails ? l10n.npcRollDetailsHidden : null,
      label: Text(name.isEmpty ? l10n.npcUnnamed : name),
      selected: isOpen,
      showCheckmark: false,
      selectedColor: AppColors.surfaceRaised,
      backgroundColor: AppColors.background,
      side: BorderSide(color: isOpen ? AppColors.selected : AppColors.border),
      onSelected: (_) => onSelect(index),
      deleteIcon: const Icon(Icons.close, size: 16),
      deleteIconColor: AppColors.muted,
      deleteButtonTooltipMessage: l10n.npcDelete,
      onDeleted: () => onDelete(npc),
    );
  }
}

// The two ways to get a new tab, a blank NPC or NPCs of a file, as one
// block in the shape of a tab.
class _AddOrImport extends StatelessWidget {
  static const double _height = 32;

  final VoidCallback onAdd;
  final VoidCallback onImport;

  const _AddOrImport({required this.onAdd, required this.onImport});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget button(String tooltip, IconData icon, VoidCallback onTap) => Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: _height,
          child: Icon(
            icon,
            size: 20,
            color: AppColors.action,
            semanticLabel: tooltip,
          ),
        ),
      ),
    );

    return Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(l10n.npcAdd, Icons.add, onAdd),
          const SizedBox(
            height: _height,
            child: VerticalDivider(width: 1, color: AppColors.border),
          ),
          button(l10n.npcImport, Icons.upload_file, onImport),
        ],
      ),
    );
  }
}

class _EmptyRoster extends StatelessWidget {
  final VoidCallback onAdd;
  final VoidCallback onImport;

  const _EmptyRoster({required this.onAdd, required this.onImport});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.npcEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.action,
                foregroundColor: AppColors.onAction,
              ),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.npcAdd),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppColors.action),
              onPressed: onImport,
              icon: const Icon(Icons.upload_file),
              label: Text(l10n.npcImport),
            ),
          ],
        ),
      ),
    );
  }
}
