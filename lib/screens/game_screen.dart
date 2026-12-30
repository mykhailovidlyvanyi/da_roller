//lib/screens/game_screen.dart

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/services/healing_service.dart';
import 'package:da_roller/services/mana_service.dart';
import 'package:da_roller/widgets/battle_map/roll_panels.dart';
import 'package:da_roller/widgets/battle_map/spell_casts_panel.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/actions_section/action_notes.dart';
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/spell_turn_roller.dart';
import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/encounter_turns_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_follow_up_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/spell_effects_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/data/stunts/stunt_tables.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/battle_map/battle_rules.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/class_stunt_service.dart';
import 'package:da_roller/services/stunt_cost_service.dart';

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/character/character.dart';

import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/history/roll_history_drawer.dart';
import 'package:da_roller/widgets/dice/mishap/magic_mishap_drawer.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';
import 'package:da_roller/widgets/common/borrowed_focus.dart';
import 'package:da_roller/widgets/common/measure_size.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';

import 'package:da_roller/widgets/effects/confetti_overlay.dart';

import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/character/export_character_button.dart';
import 'package:da_roller/widgets/table/game_table_button.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_button.dart';
import 'package:da_roller/widgets/battle_map/battle_map_status.dart';
import 'package:da_roller/widgets/battle_map/battle_map_switcher.dart';
import 'package:da_roller/widgets/battle_map/character_status_card.dart';
import 'package:da_roller/widgets/battle_map/status_test_buttons.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

typedef _RolledStunts = ({int stuntPoints, DiceRoll roll, List<Stunt> stunts});

class GameScreen extends StatefulWidget {
  final Character? character;
  final ValueChanged<Character>? onCharacterChanged;
  final VoidCallback onBackToCharacters;

  // Where the rolls of the table are kept, so they outlive the screen. Rolls
  // of other players are added to it as they come. The screen keeps its own
  // history when none is given. Without a character nothing is recorded.
  final RollHistoryController? rollHistory;

  // The table of players this device sits at. Rolls of the character go to
  // the other players there. Without a character there is no table.
  final GameTableController? gameTable;

  // The battle map this device shares. Without it there is no button to it.
  final BattleMapController? battleMap;

  // The NPCs of the game master and the heroes of this device, by their ids.
  // Attacks on their tokens hit on their Defence and take their Health;
  // without them the GM decides. A hero hit goes to [onCharacterChanged].
  final NpcRosterController? npcs;
  final Character? Function(String characterId)? heroById;

  // The tests between the heroes at the table. With it a spell cast on a hero
  // asks them for its test, the hero may make only the tests asked of them
  // until they do, and the damage of a hit on a hero goes to the device that
  // holds their sheet rather than to [heroById].
  final TargetTestsController? targetTests;

  // See BattleRules.resolvesAttacks. Off, the NPCs and heroes above are not
  // looked at.
  final bool resolvesAttacks;

  // See CharacterController.turnRolls.
  final TurnRolls? turnRolls;

  // Keeps the turns of the hero in step with the fight on the battle map.
  // Without it they count them by themselves.
  final EncounterTurnsController? turns;

  // Puts what the hero casts on the battle map, and what is on their token on the
  // sheet. Without it a spell stays on the sheet of its caster.
  final SpellEffectsController? spellEffects;

  // Holds the casts that somebody may stop, and those that take off other spells.
  // Without it nobody can.
  final SpellCastsController? spellCasts;

  // Rolls the dice in place of the dice animation, so tests choose them.
  @visibleForTesting
  final DiceRoller? diceRoller;

  const GameScreen({
    super.key,
    this.character,
    this.onCharacterChanged,
    required this.onBackToCharacters,
    this.rollHistory,
    this.gameTable,
    this.battleMap,
    this.npcs,
    this.heroById,
    this.targetTests,
    this.resolvesAttacks = BattleRules.resolvesAttacks,
    this.turnRolls,
    this.turns,
    this.spellEffects,
    this.spellCasts,
    this.diceRoller,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _dice = DiceRollController(
    roller: widget.diceRoller,
    onRolled: _recordRoll,
  );

  late final RollHistoryController _rollHistory;
  late final bool _ownsRollHistory;

  late Character _character;

  bool _showConfetti = false;

  late final _targets = TargetActionResolver(
    battleMap: widget.battleMap,
    npcs: widget.npcs,
    heroById: widget.heroById,
    onHeroChanged: (hero) => widget.onCharacterChanged?.call(hero),
    tests: widget.targetTests,
    rollHistory: _rollHistory,
    actorId: () => _hasCharacter ? _character.id : null,
    onHealthRefused: _tellHealthRefused,
  );

  // Rolls what the spells on the tokens wait for from turn to turn. Null without a
  // battle map.
  late final _spellTurns = switch (widget.battleMap) {
    final battleMap? => SpellTurnRoller(
      battleMap: battleMap,
      targets: _targets,
      resolvesAttacks: widget.resolvesAttacks,
      by: () => _actor,
      characterOf: (token) => _isOwn(token) ? _character : null,
      roll: (_, roll) => _executeRoll(roll, isAwaitedElsewhere: true),
      canReroll: (result) => _followUps.canReroll(result),
      casts: widget.spellCasts,
      changeCombat: (_, change) {
        if (!mounted) {
          // A failed test comes to stand when the screen is left.
          final hero = widget.heroById?.call(_character.id);
          if (hero == null) return;

          change(hero.combat);
          widget.onCharacterChanged?.call(hero.copyWith());
          return;
        }

        final combat = _character.combat;
        change(combat);
        _onCharacterChanged(_character.copyWith(combat: combat));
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
    widget.targetTests?.settleRoll(
      first.id,
      reroll: reroll == null ? null : _recordOf(reroll),
    );
  }

  RollRecord _recordOf(DiceRollResult result) => RollRecord.local(
    characterId: _character.id,
    characterName: _character.info.name,
    result: result,
  );

  List<SpellEscapeButton> _escapesOf(TokenEffect effect) =>
      switch (_spellTurns) {
        final roller? => spellEscapeButtons(roller, effect, context.l10n),
        null => const [],
      };

  bool _isOwn(BattleMapToken token) =>
      _hasCharacter &&
      token.kind == BattleMapTokenKind.hero &&
      token.sourceId == _character.id;

  void _tellHealthRefused(RollTarget target, HealthRefusalReason reason) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(healthRefusedText(context.l10n, target.name, reason)),
      ),
    );
  }

  // The stunt points the stunts panel shows and the table they buy from.
  // Null while the panel is closed. It follows the stunt points of the dice
  // panel: rolls that cannot generate stunt points, such as damage, keep it
  // open, as the rest of the points may still be spent. A new roll that can
  // generate them replaces them, or closes the panel when it has none.
  _RolledStunts? _stunts;

  bool _showRollHistory = false;

  // The magic mishap, reroll and talent reminder of the last roll. While a
  // mishap is handled its panel is open and the rest of the screen, but the
  // dice panel, is dimmed and cannot be used.
  late final _followUps = RollFollowUpController(
    onRerolled: _onRerolled,
    onRerollGone: _settleRoll,
  );

  late final _rollOwner = RollOwner(
    read: () => _character,
    write: _onCharacterChanged,
    roll: _executeRoll,
  );

  // Whether the attributes column of the sheet is folded to the side.
  bool _attributesFolded = false;

  // Whether the battle map takes the place of the sheet.
  bool _showsBattleMap = false;

  // Whether the grimoire is open over the battle map.
  bool _isMapGrimoireOpen = false;

  // Height of the dice panel, so the stunts panel slides out of its top
  // edge and the roll history stays above it.
  double _dicePanelHeight = 0;

  // Text under the confetti. Built at show time, so it follows the
  // language of the app.
  String Function(AppLocalizations l10n) _confettiText = (_) => '';

  @override
  void initState() {
    super.initState();
    _character = widget.character ?? Character();
    _ownsRollHistory = widget.rollHistory == null;
    _rollHistory = widget.rollHistory ?? RollHistoryController();
    _dice.addListener(_updateStuntsOnRoll);
    _dice.allows = _allowsRoll;
    _followUps.addListener(_rebuild);
    widget.targetTests?.addListener(_rebuild);
    _answers = widget.targetTests?.attacksAnswered.listen(
      (answer) => _onAttackAnswered(answer.attackId, answer.isHit),
    );
    _refusals = widget.targetTests?.healthRefused.listen(
      (refusal) => _tellHealthRefused(refusal.given.target, refusal.reason),
    );
    widget.turns?.addListener(_followTurns);
    widget.spellEffects?.addListener(_followTurns);
    widget.spellCasts?.addListener(_followTurns);
    _stoppedCasts = widget.spellCasts?.stoppedCasts.listen(_forgetRoll);
    _cancelledRolls = widget.turns?.cancelledRolls.listen(_forgetRoll);
    _rewinds = widget.turns?.turnsRewound.listen((_) => _forgetRewound());
    _restoreAwaitedStunts();
    _renameAtTable();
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
    setState(() => _showConfetti = false);
    _restoreAwaitedStunts();
  }

  void _forgetRoll(String rollId) {
    _dice.cancelRoll(rollId);
    _followUps.forgetRoll(rollId);
  }

  // A turn of the hero has come, the encounter is over, or a spell on them has
  // changed.
  void _followTurns() {
    if (!mounted) return;

    setState(() {
      if (!_hasCharacter) return;
      _character = widget.heroById?.call(_character.id) ?? _character;
    });
  }

  VoidCallback? _endOfSpell(TokenEffect effect) =>
      widget.spellEffects?.endOf(effect, by: _actor);

  BattleMapActor get _actor => BattleMapActor.hero(_character.id);

  String? get _tokenId =>
      _hasCharacter ? widget.battleMap?.map.heroToken(_character.id)?.id : null;

  // The stunt points of an attack come only once it is known to hit.
  void _onAttackAnswered(String attackId, bool? isHit) {
    final result = _dice.answerAttack(attackId, isHit: isHit);
    if (result == null) return;

    widget.turnRolls?.stuntsAwaited = null;
    _celebrateStunts(result);
  }

  void _onRollDropped(String rollId, {String? attackId}) {
    widget.targetTests?.cancelRoll(rollId, attackId: attackId);
    _forgetRoll(rollId);
    final rolls = widget.turnRolls;
    if (rolls?.stuntsAwaited?.id == rollId) rolls?.stuntsAwaited = null;
  }

  // The hero may have been closed while the attack waited: its answer has come
  // since then, or is still to come.
  void _restoreAwaitedStunts() {
    final awaited = widget.turnRolls?.stuntsAwaited;
    final attackId = awaited?.roll.askedAttackId;
    if (awaited == null || attackId == null) return;

    _dice.restoreStunts(awaited);
    if (widget.targetTests?.answerTo(attackId) case (:final isHit)) {
      _onAttackAnswered(attackId, isHit);
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  // The tests the hero has to roll, each with the side they roll on.
  List<({TestRequest request, TestSide side})> get _awaitedTests {
    final tests = widget.targetTests;
    if (tests == null || !_hasCharacter) return const [];

    return [
      for (final request in tests.awaitingRollOf(_character.id))
        if (request.rollingSideOf(_character.id) case final side?)
          (request: request, side: side),
    ];
  }

  TestHighlight get _testHighlight => TargetTestService.merge([
    for (final (:request, :side) in _awaitedTests)
      TargetTestService.highlightOf(
        request.focusIdsOf(side),
        _character.attributes,
      ),
  ]);

  // The test [roll] is made for, or null for a roll of no test.
  // A magic mishap covers the sheet, so until it is over every roll is its own.
  // A reroll belongs to the roll it replaces.
  ({TestRequest request, TestSide side})? _testOf(DiceRoll roll) =>
      _followUps.mishap != null || roll.reroll != null || _isSpellTurnRoll
      ? null
      : _awaitedTests.firstWhereOrNull(
          (test) => TargetTestService.matches(
            roll,
            test.request.focusIdsOf(test.side),
            _character.attributes,
          ),
        );

  // The test against a zone that the hero makes before other rolls, see
  // SpellZoneRule.testsBeforeRolls. One that has failed and may be made again is made.
  SpellZoneTestStep? get _awaitedZoneTest =>
      _spellTurns?.steps.whereType<SpellZoneTestStep>().firstWhereOrNull(
        (step) =>
            _isOwn(step.target) &&
            !step.isRerollAwaited &&
            (spellZoneRules[step.zone.spellId]?.testsBeforeRolls ?? false),
      );

  // A hero with tests to make may make only them. A magic mishap comes
  // first, and so may a reroll, which the next roll would take away.
  bool _allowsRoll(DiceRoll roll) {
    if (_followUps.mishap != null || roll.reroll != null || _isSpellTurnRoll) {
      return true;
    }

    if (_testOf(roll) != null) return true;

    final l10n = context.l10n;
    final awaited = _awaitedTests.firstOrNull;
    final zoneTest = _awaitedZoneTest;
    final String text;
    if (awaited != null) {
      final other = awaited.request.partyOf(awaited.side.other);
      text = l10n.targetTestRollFirst(other.name);
    } else if (zoneTest != null) {
      text = l10n.zoneTestRollFirst(
        getSpellName(zoneTest.spell, l10n.localeName),
      );
    } else {
      return true;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    return false;
  }

  bool get _hasCharacter => widget.character != null;

  // Every finished roll goes to the history of the character, the rolls of
  // the dice panel itself included.
  void _recordRoll(DiceRollResult result) {
    if (!_hasCharacter) return;

    if (result.roll.canGenerateStunts) {
      widget.turnRolls?.stuntsAwaited = result.isAwaitingAnswer ? result : null;
    }

    final record = RollRecord.local(
      characterId: _character.id,
      characterName: _character.info.name,
      result: result,
      turnId: _rollHistory.turnId,
    );

    _rollHistory.add(record);
    unawaited(widget.gameTable?.shareRoll(record));
  }

  // At the table the player goes by the name of the character they play.
  void _renameAtTable() {
    if (!_hasCharacter) return;

    unawaited(widget.gameTable?.rename(_character.info.name));
  }

  // The stunt points of the dice panel and the table they buy from, or
  // null when there are none.
  _RolledStunts? _rolledStunts() {
    final stuntPoints = _dice.stuntPoints;
    final roll = _dice.stuntRoll;
    final stunts = roll == null ? null : stuntTableFor(roll.type);

    if (stuntPoints == null || roll == null || stunts == null) return null;

    return (stuntPoints: stuntPoints, roll: roll, stunts: stunts);
  }

  // An open stunts panel follows the stunt points of the dice panel.
  void _updateStuntsOnRoll() {
    if (_stunts == null) return;

    final rolled = _rolledStunts();

    if (rolled != _stunts) {
      setState(() {
        _stunts = rolled;
      });
    }
  }

  @override
  void didUpdateWidget(covariant GameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.character?.id != widget.character?.id &&
        widget.character != null) {
      _character = widget.character!;
    }
  }

  @override
  void dispose() {
    widget.targetTests?.removeListener(_rebuild);
    unawaited(_answers?.cancel());
    unawaited(_refusals?.cancel());
    widget.turns?.removeListener(_followTurns);
    widget.spellEffects?.removeListener(_followTurns);
    widget.spellCasts?.removeListener(_followTurns);
    unawaited(_stoppedCasts?.cancel());
    unawaited(_cancelledRolls?.cancel());
    unawaited(_rewinds?.cancel());
    _followUps.dispose();
    _dice.removeListener(_updateStuntsOnRoll);
    _dice.dispose();
    if (_ownsRollHistory) _rollHistory.dispose();
    super.dispose();
  }

  void _onCharacterChanged(Character character) {
    final isRenamed = character.info.name != _character.info.name;

    setState(() {
      _character = character;
    });

    if (isRenamed) _renameAtTable();

    widget.onCharacterChanged?.call(character);

    // With what the spells on their token add to it now.
    final kept = widget.heroById?.call(character.id);
    if (kept != null && !identical(kept, _character)) {
      setState(() => _character = kept);
    }
  }

  // Whether the dice roll for a spell on a token, see SpellTurnRoller: such a roll is
  // never the test of another cast.
  bool _isSpellTurnRoll = false;

  Future<DiceRollResult?> _executeRoll(
    DiceRoll roll, {
    bool isAwaitedElsewhere = false,
  }) async {
    if (_dice.isRolling) return null;

    final release = widget.turns?.hold();
    _isSpellTurnRoll = isAwaitedElsewhere;
    try {
      return await _rollDice(roll);
    } finally {
      _isSpellTurnRoll = false;
      release?.call();
    }
  }

  // The sheet does not know what the test is against, so it has added the rest only.
  DiceRoll _againstSpellpower(DiceRoll roll, TestSource source) {
    final languageCode = Localizations.localeOf(context).languageCode;

    return ActiveSpellService.againstSpellpower(
      roll,
      character: _character,
      nameOf: (spell) => getSpellName(spell, languageCode),
      castSpellId: source.spellId,
    );
  }

  Future<DiceRollResult?> _rollDice(DiceRoll roll) async {
    setState(() {
      _showConfetti = false;
    });

    final test = _testOf(roll);
    final made = test == null
        ? roll
        : TargetTestService.asTestRoll(
            test.request.isAgainstSpellpowerOf(test.side)
                ? _againstSpellpower(roll, test.request.source)
                : roll,
            test.request,
            test.side,
          );
    final DiceRollResult? result;

    try {
      result = await _dice.roll(made);
    } catch (error) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.unableToRollDice(error.toString())),
        ),
      );
      return null;
    }

    if (!mounted || result == null) return result;

    // First, as the test has to tell whether it may be made again.
    final hasMishap = _followUps.handle(_rollOwner, result);
    if (test == null) {
      widget.turns?.reportRoll(result, tokenId: _tokenId, by: _actor);
    } else {
      widget.targetTests?.submitRoll(
        test.request.id,
        test.side,
        TargetTestService.testRollOf(
          result,
          _recordOf(result),
          _character.attributes,
          canReroll: _followUps.canReroll(result),
        ),
      );
    }

    if (hasMishap) {
      setState(() {
        _stunts = null;
        _showRollHistory = false;
      });
    }

    _celebrateStunts(result);

    return result;
  }

  void _celebrateStunts(DiceRollResult result) {
    if (!result.hasStunts) return;

    final stuntCount = result.stuntCount ?? 0;
    _celebrate((l10n) => l10n.stuntCount(stuntCount));
  }

  void _celebrate(String Function(AppLocalizations l10n) text) {
    setState(() {
      _confettiText = text;
      _showConfetti = true;
    });
  }

  void _onLeveledUp() {
    _celebrate((l10n) => l10n.levelUpCongratulations);
  }

  Future<void> _openSkinSelection() async {
    if (_dice.isRolling) return;

    final skin = await SkinSelectionScreen.pick(context, _dice.skin);

    if (skin != null) _dice.changeSkin(skin);
  }

  void _toggleStunts() {
    if (_stunts != null) {
      _closeStunts();
    } else {
      _openStunts();
    }
  }

  void _openStunts() {
    final rolled = _rolledStunts();

    // A magic mishap comes from a failed cast, which has no stunt points,
    // and the stunts panel would open under its overlay.
    if (rolled == null || _followUps.mishap != null) return;

    setState(() {
      _stunts = rolled;
      _showRollHistory = false;
    });
  }

  // The stunt points of a dismissed Spellbloom are for spell stunts only.
  void _openBloomStunts(int points) {
    const roll = DiceRoll(type: DiceRollType.spellcasting, diceCount: 3);
    final stunts = stuntTableFor(roll.type);
    if (stunts == null || _followUps.mishap != null) return;

    setState(() {
      _stunts = (stuntPoints: points, roll: roll, stunts: stunts);
      _showRollHistory = false;
    });
  }

  void _toggleRollHistory() {
    setState(() {
      _showRollHistory = !_showRollHistory;
      if (_showRollHistory) _stunts = null;
    });
  }

  void _toggleFavoriteStunt(String stuntId) {
    _onCharacterChanged(
      _character.withFavoriteStunt(
        stuntId,
        isFavorite: !_character.favoriteStuntIds.contains(stuntId),
      ),
    );
  }

  void _startStuntEffect(CombatEffectKind kind) {
    _onCharacterChanged(
      _character.copyWith(
        combat: _character.combat..addEffect(CombatEffect(kind)),
      ),
    );
  }

  void _closeStunts() {
    setState(() {
      _stunts = null;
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

  void _openBattleMap() => setState(() => _showsBattleMap = true);

  void _closeBattleMap() => setState(() => _showsBattleMap = false);

  void _onDicePanelSizeChanged(Size size) {
    if (!mounted || size.height == _dicePanelHeight) return;

    setState(() {
      _dicePanelHeight = size.height;
    });
  }

  // The stunts panel, sliding out of the top edge of the dice panel. It is
  // as wide as the sections of the character sheet and covers their bottom
  // without dimming the rest.
  Widget _buildStuntsDrawer() {
    final stunts = _stunts;
    final classStunts = ClassStuntService.stunts(
      character: _character,
      roll: stunts?.roll,
    );

    return Align(
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final insets = _sectionInsets(constraints.maxWidth);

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
                      stunts: withOwnStunts(stunts.stunts, [
                        for (final own in classStunts) own.stunt,
                      ]),
                      stuntSources: {
                        for (final own in classStunts) own.stunt.id: own.source,
                      },
                      stuntPoints: stunts.stuntPoints,
                      stuntPointBonuses: stunts.roll.stuntPointBonuses,
                      sureStuntPoints: stunts.roll.sureStuntPoints,
                      onStartEffect: _hasCharacter ? _startStuntEffect : null,
                      activeEffects: {
                        for (final effect in _character.combat.effects)
                          effect.kind,
                      },
                      onSeizeInitiative: widget.turns?.seizeOf(
                        _tokenId,
                        by: _actor,
                      ),
                      isFirst: widget.turns?.hasSeized(_tokenId) ?? false,
                      costReductions: StuntCostService.reductions(
                        character: _character,
                        roll: stunts.roll,
                      ),
                      onClose: _closeStunts,
                      favoriteStuntIds: _character.favoriteStuntIds,
                      onToggleFavorite: _hasCharacter
                          ? _toggleFavoriteStunt
                          : null,
                    ),
                  ),
          );
        },
      ),
    );
  }

  // Over the character sheet or the battle map. Even open it leaves the
  // attributes column and the dice panel uncovered.
  Widget _buildRollHistory(double sheetTop) {
    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.only(
          left: _showsBattleMap
              ? 0
              : CharacterSheet.attributesColumnWidth(
                  constraints.maxWidth,
                  attributesFolded: _attributesFolded,
                ),
          top: sheetTop,
          bottom: _dicePanelHeight,
        ),
        child: RollHistoryDrawer(
          isOpen: _showRollHistory,
          onToggle: _toggleRollHistory,
          history: _rollHistory,
          entriesOf: () => _rollHistory.entriesFor(_character.id),
        ),
      ),
    );
  }

  // What the tests of this hero stand at, beside their attributes on the
  // battle map: what they are asked to roll, whose test they wait for, and how an
  // opposed test came out.
  List<Widget> _buildTestNotes(BuildContext context) {
    final tests = widget.targetTests;
    if (tests == null || !_hasCharacter) return const [];

    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    final notes = <({String key, String text})>[
      for (final (:request, :side) in _awaitedTests)
        (
          key: 'target-test-request-${request.id}',
          text: tests.wasTied(request.id)
              ? l10n.targetTestTie
              : l10n.targetTestRequest(
                  request.partyOf(side.other).name,
                  testSpellName(request.source, languageCode),
                ),
        ),
      for (final request in tests.awaitedFrom(_character.id))
        if (tests.rollOf(request.id, TestSide.target) == null)
          (
            key: 'target-test-waiting-${request.id}',
            text: l10n.targetTestWaitingFor(request.target.name),
          )
        else if (tests.mayReroll(request.id, TestSide.target))
          (
            key: 'target-test-reroll-${request.id}',
            text: l10n.targetTestMayReroll(request.target.name),
          ),
      for (final request in tests.involving(_character.id))
        if (request.isOpposed)
          if (tests.outcomeOf(request.id) case TestWon(:final winner))
            (
              key: 'target-test-won-${request.id}',
              text: l10n.targetTestWon(request.partyOf(winner).name),
            ),
    ];

    return [
      for (final note in notes) TestNote(note.text, key: ValueKey(note.key)),
    ];
  }

  Widget _buildSpellTurn(SpellTurnRoller roller) => ListenableBuilder(
    listenable: Listenable.merge([widget.battleMap, widget.spellCasts, _dice]),
    builder: (context, _) {
      final steps = roller.steps;
      final casts = switch (widget.spellCasts) {
        final casts? => SpellCastsPanel.of(
          casts,
          roller,
          onOpenStunts: (bloom) => _openBloomStunts(bloom.points),
          canRoll: !_dice.isRolling,
        ),
        null => null,
      };
      if (steps.isEmpty && casts == null) return const SizedBox.shrink();

      return RollPanels(
        isHistoryOpen: _showRollHistory,
        // The close button of the grimoire is at the top.
        isAtTop: _showsBattleMap && !_isMapGrimoireOpen,
        panelWidth: SpellTurnPanel.width,
        children: [
          ?casts,
          if (steps.isNotEmpty)
            SpellTurnPanel(
              roller: roller,
              steps: steps,
              canRoll: !_dice.isRolling,
            ),
        ],
      );
    },
  );

  void _onConfettiComplete() {
    if (!mounted) return;

    setState(() {
      _showConfetti = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = AppColors.background;
    const sheetTop = 56.0;
    final hasMishap = _followUps.mishap != null;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Character sheet, or the battle map in its place
            Positioned.fill(
              child: BorrowedFocus(
                excluding: hasMishap,
                child: CharacterController(
                  character: _character,
                  onCharacterChanged: _onCharacterChanged,
                  onRoll: _executeRoll,
                  onLeveledUp: _onLeveledUp,
                  attributesFolded: _attributesFolded,
                  onAttributesFoldedChanged: (folded) =>
                      setState(() => _attributesFolded = folded),
                  coveredHeight: _dicePanelHeight,
                  statsOf: widget.resolvesAttacks ? _targets.statsOf : null,
                  effectsOnTarget: _targets.effectsOn,
                  isTargetHere: _targets.isTargetHere,
                  asksForHit: widget.resolvesAttacks
                      ? _targets.asksForHit
                      : null,
                  onAskForHit: _targets.askForHit,
                  answerTo: _targets.answerTo,
                  onTargetHit: widget.resolvesAttacks
                      ? _targets.hitTarget
                      : null,
                  onTargetHealed: widget.resolvesAttacks
                      ? _targets.healTarget
                      : null,
                  onTargetsHealed: widget.resolvesAttacks
                      ? _targets.healTargets
                      : null,
                  onTargetRevived: widget.resolvesAttacks
                      ? _targets.reviveTarget
                      : null,
                  selfTarget: widget.resolvesAttacks
                      ? _targets.selfTarget
                      : null,
                  targetsInReach: _targets.targetsInReach,
                  testHighlight: _testHighlight,
                  onRequestTest: widget.targetTests == null
                      ? null
                      : _targets.requestSpellTest,
                  castTestOf: widget.targetTests == null
                      ? null
                      : _targets.castTestOf,
                  castSecondaryTestsOf: widget.targetTests == null
                      ? null
                      : _targets.castSecondaryTestsOf,
                  onSpellTestsClosed: _targets.closeSpellTests,
                  onTargetsHit: widget.resolvesAttacks
                      ? _targets.hitTargets
                      : null,
                  onSpellCast: (cast) => widget.spellEffects?.cast(
                    cast,
                    casterId: _tokenId,
                    character: _character,
                  ),
                  caster: widget.spellCasts?.casterOf(_tokenId),
                  endSpell: _endOfSpell,
                  escapesOf: _escapesOf,
                  onMapGrimoireChanged: (isOpen) =>
                      setState(() => _isMapGrimoireOpen = isOpen),
                  onTurnReset: _targets.startTurn,
                  onEncounterEnd: _targets.cancelTests,
                  isCastOpen: _targets.isCastOpen,
                  awaitedTargetsOf: _targets.awaitedTargetsOf,
                  onRollDropped: _onRollDropped,
                  turnRolls: widget.turnRolls,
                  sharedTurn: widget.turns?.turnOf(_tokenId, by: _actor),
                  turns: widget.turns,
                  layoutBuilder: (sheet, turn) => BattleMapSwitcher(
                    showsMap: _showsBattleMap,
                    onCloseMap: _closeBattleMap,
                    isMapCovered: turn.isGrimoireOpen,
                    sheet: Padding(
                      padding: const EdgeInsets.only(top: sheetTop),
                      child: sheet,
                    ),
                    mapBuilder: (_) => Padding(
                      padding: EdgeInsets.only(bottom: _dicePanelHeight),
                      child: BattleMapBoard.hero(
                        controller: widget.battleMap!,
                        onClose: _closeBattleMap,
                        characterId: _character.id,
                        characterName: _character.info.name,
                        hasMana: ManaService.hasMana(_character),
                        casts: widget.spellCasts,
                        status: BattleMapStatus(
                          card: CharacterStatusCard.of(turn.character),
                          attributes: turn.attributes,
                          notes: [
                            ..._buildTestNotes(context),
                            StatusTestButtons(
                              combat: turn.character.combat,
                              isHealingForbidden: HealingService.isForbidden(
                                turn.character,
                              ),
                              onChanged: turn.onCombatChanged,
                            ),
                          ],
                        ),
                        turnControls: turn.controls,
                        initiative: turn.initiative,
                        onEndTurn: turn.onEndTurn,
                        onRewind: turn.onRewind,
                        actionPanelOf: turn.actionList,
                        turnNumber: turn.turnNumber,
                        moveAllowance: turn.moveAllowance,
                        onWalked: turn.onWalked,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Back to character selection. The battle map has its own top bar.
            if (!_showsBattleMap)
              Positioned(
                top: 4,
                left: 8,
                child: BorrowedFocus(
                  excluding: hasMishap,
                  child: IconButton(
                    onPressed: widget.onBackToCharacters,
                    icon: const Icon(Icons.arrow_back),
                    tooltip: context.l10n.backToCharacters,
                  ),
                ),
              ),

            // The table of players and export of the character to a file.
            // The dice roller has no character for either.
            if (widget.character != null && !_showsBattleMap)
              Positioned(
                top: 4,
                right: 8,
                child: BorrowedFocus(
                  excluding: hasMishap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.battleMap != null)
                        BattleMapButton(onPressed: _openBattleMap),
                      if (widget.gameTable case final gameTable?)
                        GameTableButton(
                          controller: gameTable,
                          characterName: _character.info.name,
                        ),
                      ExportCharacterButton(character: _character),
                    ],
                  ),
                ),
              ),

            // What the spells wait for at the start of a turn.
            if (_spellTurns case final roller? when _hasCharacter)
              Positioned.fill(
                top: 72,
                bottom: _dicePanelHeight + 12,
                child: BorrowedFocus(
                  excluding: hasMishap,
                  child: _buildSpellTurn(roller),
                ),
              ),

            // Stunts panel
            Positioned(
              left: 0,
              right: 0,
              top: sheetTop,
              bottom: _dicePanelHeight,
              child: _buildStuntsDrawer(),
            ),

            // While a magic mishap is handled everything but its panel and
            // the dice panel is dimmed and cannot be used.
            Positioned.fill(
              bottom: _dicePanelHeight,
              // Always there, or the panels after it would be built anew.
              child: hasMishap
                  ? const MagicMishapOverlay()
                  : const SizedBox.shrink(),
            ),

            // Magic mishap panel
            Positioned(
              left: 0,
              right: 0,
              top: sheetTop,
              bottom: _dicePanelHeight,
              child: MagicMishapDrawer(
                followUps: _followUps,
                dice: _dice,
                insetsOf: _sectionInsets,
              ),
            ),

            // Roll history, above a magic mishap too: closing it shows the
            // mishap again.
            if (_hasCharacter)
              Positioned.fill(child: _buildRollHistory(sheetTop)),

            // Dark overlay
            if (_showConfetti)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    color: AppColors.scrim.withValues(alpha: 0.6),
                  ),
                ),
              ),

            // Confetti animation
            if (_showConfetti)
              Positioned.fill(
                child: ConfettiOverlay(
                  text: _confettiText(context.l10n),
                  onComplete: _onConfettiComplete,
                ),
              ),

            // Dice panel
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
                  onToggleHistory: _hasCharacter ? _toggleRollHistory : null,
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
      ),
    );
  }
}
