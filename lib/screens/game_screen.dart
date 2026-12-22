//lib/screens/game_screen.dart

import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/models/actions/effect_roll_stage.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/spells/spell_test.dart';
import 'package:da_roller/models/table/target_test.dart';
import 'package:da_roller/services/target_test_service.dart';
import 'package:da_roller/data/stunts/stunt_tables.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/battle_rules.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/dice/talent_reminder.dart';
import 'package:da_roller/models/spells/magic_mishap.dart';
import 'package:da_roller/services/class_stunt_service.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/magic_mishap_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/recovery_service.dart';
import 'package:da_roller/services/reroll_service.dart';
import 'package:da_roller/services/stunt_cost_service.dart';
import 'package:da_roller/services/target_stats_service.dart';
import 'package:da_roller/services/talents/talent_reminder_service.dart';

import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/character/character.dart';

import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';
import 'package:da_roller/widgets/dice/mishap/magic_mishap_panel.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';
import 'package:da_roller/widgets/common/measure_size.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';

import 'package:da_roller/widgets/effects/confetti_overlay.dart';

import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/character/export_character_button.dart';
import 'package:da_roller/widgets/table/game_table_button.dart';
import 'package:da_roller/widgets/battle_map/battle_map_board.dart';
import 'package:da_roller/widgets/battle_map/battle_map_button.dart';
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

  // The last damage that took Health off a token of the battle map, so a
  // reroll of it can replace it.
  ({
    DiceRollResult damage,
    bool isPenetrating,
    int healthLost,
    int healthBefore,
  })?
  _lastHit;

  // The last damage sent to a hero, so a reroll of it can replace it.
  ({DiceRollResult damage, bool isPenetrating, String id})? _lastHeroHit;

  // The stunt points the stunts panel shows and the table they buy from.
  // Null while the panel is closed. It follows the stunt points of the dice
  // panel: rolls that cannot generate stunt points, such as damage, keep it
  // open, as the rest of the points may still be spent. A new roll that can
  // generate them replaces them, or closes the panel when it has none.
  _RolledStunts? _stunts;

  bool _showRollHistory = false;

  // The right to reroll the last roll, and the Mana before it: a new result of
  // rest replaces what the first one restored.
  ({RerollOffer offer, int? manaBefore})? _reroll;

  // What a talent may give after the last roll.
  TalentReminder? _talentReminder;

  // The magic mishap being handled and the casting roll that caused it.
  // While it is set its panel is open and the rest of the screen, but the
  // dice panel, is dimmed and cannot be tapped.
  ({MagicMishap mishap, DiceRollResult castingRoll})? _magicMishap;

  // Whether the player put away the mishap block of the dice panel.
  bool _isMishapBadgeDismissed = false;

  // Whether the attributes column of the sheet is folded to the side.
  bool _attributesFolded = false;

  // Whether the battle map takes the place of the sheet.
  bool _showsBattleMap = false;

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
    widget.targetTests?.addListener(_onTargetTestsChanged);
    _renameAtTable();
  }

  void _onTargetTestsChanged() {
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
  ({TestRequest request, TestSide side})? _testOf(DiceRoll roll) =>
      _awaitedTests.firstWhereOrNull(
        (test) => TargetTestService.matches(
          roll,
          test.request.focusIdsOf(test.side),
          _character.attributes,
        ),
      );

  // A hero with a test to make may make only that one.
  bool _allowsRoll(DiceRoll roll) {
    final awaited = _awaitedTests;
    if (awaited.isEmpty || _testOf(roll) != null) return true;

    final other = awaited.first.request.partyOf(awaited.first.side.other);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.targetTestRollFirst(other.name))),
      );
    return false;
  }

  // Asks the hero [target] for the test of [spell], from the token of this
  // hero. Null when either has no token or there is no table of tests.
  String? _requestSpellTest(
    Spell spell,
    RollTarget target,
    int spellpower,
    int? castDragonDie, {
    bool isSecondary = false,
  }) {
    final tests = widget.targetTests;
    final test = spell.test;
    final targetId = target.characterId;
    final token = widget.battleMap?.map.tokens.firstWhereOrNull(
      (token) =>
          token.kind == BattleMapTokenKind.hero &&
          token.sourceId == _character.id,
    );
    if (tests == null || test == null || targetId == null || token == null) {
      return null;
    }

    return tests.request(
      initiator: TestParty(
        characterId: _character.id,
        name: token.label,
        tokenId: token.id,
      ),
      target: TestParty(
        characterId: targetId,
        name: target.name,
        tokenId: target.tokenId,
      ),
      focusIds: test.focusIds,
      difficulty: switch (test.difficulty) {
        AgainstSpellpower() => TestAgainst(spellpower),
        OpposedSpellTest(:final casterFocusIds) => TestOpposed(casterFocusIds),
      },
      source: SpellTestSource(
        spell.id,
        spellName: spell.customName,
        castDragonDie: castDragonDie,
        isSecondary: isSecondary,
      ),
    );
  }

  // The open tests of the casts of the spell [spellId] by this hero, oldest
  // first: those of its first target ([secondary] false), of the ones it went
  // on to (true), or all of them (null).
  List<TestRequest> _spellTestsOf(String spellId, {bool? secondary}) => [
    if (_hasCharacter)
      for (final request
          in widget.targetTests?.involving(_character.id) ?? const [])
        if (request.source
            case SpellTestSource(spellId: final id, :final isSecondary)
            when id == spellId &&
                (secondary == null || isSecondary == secondary) &&
                request.initiator.characterId == _character.id)
          request,
  ];

  CastTest? _castTestOf(String spellId) {
    final request = _spellTestsOf(spellId, secondary: false).lastOrNull;
    return request == null ? null : _castTestFrom(request);
  }

  List<CastTest> _castSecondaryTestsOf(String spellId) => [
    for (final request in _spellTestsOf(spellId, secondary: true))
      _castTestFrom(request),
  ];

  CastTest _castTestFrom(TestRequest request) {
    return (
      target: request.target.rollTarget,
      stage: switch (widget.targetTests!.outcomeOf(request.id)) {
        TestWon(winner: TestSide.target) => TargetTestStage.passed,
        TestWon(winner: TestSide.initiator) => TargetTestStage.failed,
        _ => TargetTestStage.awaited,
      },
      castDragonDie: switch (request.source) {
        SpellTestSource(:final castDragonDie) => castDragonDie,
      },
    );
  }

  void _closeSpellTests(String spellId, {bool? secondary}) {
    for (final request in _spellTestsOf(spellId, secondary: secondary)) {
      widget.targetTests?.cancel(request.id);
    }
  }

  void _cancelOwnTests() {
    if (_hasCharacter) widget.targetTests?.cancelAllBy(_character.id);
  }

  bool get _hasCharacter => widget.character != null;

  // Every finished roll goes to the history of the character, the rolls of
  // the dice panel itself included.
  void _recordRoll(DiceRollResult result) {
    if (!_hasCharacter) return;

    final record = RollRecord.local(
      characterId: _character.id,
      characterName: _character.info.name,
      result: result,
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
    widget.targetTests?.removeListener(_onTargetTestsChanged);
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
  }

  Future<DiceRollResult?> _executeRoll(DiceRoll roll) async {
    if (_dice.isRolling) return null;

    setState(() {
      _showConfetti = false;
    });

    final test = _testOf(roll);
    final made = test == null
        ? roll
        : TargetTestService.asTestRoll(roll, test.request, test.side);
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

    if (test != null) {
      widget.targetTests?.submitRoll(
        test.request.id,
        test.side,
        TargetTestService.testRollOf(
          result,
          RollRecord.local(
            characterId: _character.id,
            characterName: _character.info.name,
            result: result,
          ),
          _character.attributes,
        ),
      );
    }

    final rerollOffer = RerollService.offerFor(_character, result);
    final talentReminder = TalentReminderService.reminderFor(
      _character,
      result,
    );

    // The sheet counts the result only after this method returns it.
    setState(() {
      _reroll = rerollOffer == null
          ? null
          : (offer: rerollOffer, manaBefore: _character.combat.currentMana);
      _talentReminder = talentReminder;
    });

    final mishap = MagicMishapService.fromCastingRoll(
      result,
      cheaperSchools: OwnBonusService.cheaperSchools(_character),
    );

    if (mishap != null) {
      final castingRoll = result;

      setState(() {
        _magicMishap = (mishap: mishap, castingRoll: castingRoll);
        _isMishapBadgeDismissed = false;
        _stunts = null;
        _showRollHistory = false;
      });
    }

    if (!result.hasStunts) return result;

    final stuntCount = result.stuntCount ?? 0;

    _celebrate((l10n) => l10n.stuntCount(stuntCount));

    return result;
  }

  // Makes the last roll again. Its bonuses are those of the first one, and the
  // sheet does not see it: what an effect gave once is not used up again.
  Future<void> _rollAgain() async {
    final reroll = _reroll;
    if (reroll == null) return;

    final (:offer, :manaBefore) = reroll;
    final result = await _executeRoll(
      offer.result.roll.asReroll(talentId: offer.talentId),
    );

    if (result == null || !mounted) return;
    _rerollHit(offer.result, result);
    if (result.roll.subject is RestManaRollSubject) {
      _replaceRestMana(
        before: manaBefore,
        from: offer.result.total,
        to: result.total,
      );
    }
  }

  // Counts from the Mana before the rest, as max Mana may have cut the first
  // result. Mana spent since then stays spent.
  void _replaceRestMana({
    required int? before,
    required int from,
    required int to,
  }) {
    final combat = _character.combat;
    final current = combat.currentMana;
    final maxMana = combat.maxMana;
    if (before == null || current == null || maxMana == null) return;

    int restored(int total) =>
        min(RecoveryService.restManaPerHour(total), maxMana - before);

    combat.currentMana = current + restored(to) - restored(from);
    _onCharacterChanged(_character.copyWith(combat: combat));
  }

  void _dismissReroll() {
    setState(() {
      _reroll = null;
    });
  }

  void _dismissTalentReminder() {
    setState(() {
      _talentReminder = null;
    });
  }

  void _dismissMishapBadge() {
    setState(() {
      _isMishapBadgeDismissed = true;
    });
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
    if (rolled == null || _magicMishap != null) return;

    setState(() {
      _stunts = rolled;
      _showRollHistory = false;
    });
  }

  void _openRollHistory() {
    setState(() {
      _showRollHistory = true;
      _stunts = null;
    });
  }

  void _closeRollHistory() {
    setState(() {
      _showRollHistory = false;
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

  // The tests of a mishap take the effects of actions too, such as the
  // penalty of Guard Up.
  Future<DiceRollResult?> _rollMishap(DiceRoll roll) async {
    final languageCode = Localizations.localeOf(context).languageCode;

    final result = await _executeRoll(
      CombatEffectService.applyTo(
        roll,
        character: _character,
        nameOf: (effect) => getCombatEffectName(effect.kind, languageCode),
      ),
    );

    if (result != null && mounted && CombatEffectService.isTest(roll)) {
      _onCharacterChanged(
        _character.copyWith(combat: _character.combat..endNextTestEffects()),
      );
    }

    return result;
  }

  // Mana and Health the magic mishap takes from the character.
  void _spendMishapMana(int amount) {
    final combat = _character.combat;

    if (!combat.spendMana(amount)) return;

    _onCharacterChanged(_character.copyWith(combat: combat));
  }

  // Of a token on the battle map. Null for a hero or an NPC this device no
  // longer has and for a token that has left the map.
  TargetStats? _targetStatsOf(RollTarget target) {
    final token = widget.battleMap?.map.tokenById(target.tokenId);
    if (token == null) return null;

    switch (token.kind) {
      case BattleMapTokenKind.hero:
        final hero = _heroOf(token);
        return hero == null ? null : TargetStatsService.ofHero(hero);
      case BattleMapTokenKind.npc:
        final npc = widget.npcs?.npcs.firstWhereOrNull(
          (npc) => npc.id == token.sourceId,
        );
        return npc == null ? null : TargetStatsService.ofNpc(npc);
    }
  }

  // Another hero of the device: a hero never acts against their own token.
  Character? _heroOf(BattleMapToken token) =>
      widget.heroById?.call(token.sourceId);

  // Takes the damage of a hit, less the armour of the target, off its Health,
  // and notes it in the history of this device.
  void _hitTarget(DiceRollResult damage, {required bool isPenetrating}) {
    if (_sendHeroHit(damage, isPenetrating: isPenetrating)) return;

    final target = damage.roll.target;
    final stats = target == null ? null : _targetStatsOf(target);
    if (target == null || stats == null) return;

    final healthLost = stats.healthLost(
      damage.total,
      isPenetrating: isPenetrating,
    );
    final health = _changeHealth(target, -healthLost);
    if (health == null) return;

    _lastHit = (
      damage: damage,
      isPenetrating: isPenetrating,
      healthLost: healthLost,
      healthBefore: health.before,
    );
    _noteHealth(
      target,
      before: health.before,
      damage: damage.total,
      armor: stats.armorAgainst(isPenetrating: isPenetrating),
      after: health.after,
    );
  }

  // The damage each target takes from one roll, as the secondary targets of
  // a spell share one. A hero gets it on their own sheet, an NPC on its
  // token. A reroll of the shared roll changes none of them.
  void _hitTargets(List<TargetHit> hits, {required bool isPenetrating}) {
    for (final (:target, :damage) in hits) {
      final tests = widget.targetTests;
      if (target.characterId != null) {
        tests?.dealDamage(
          target: target,
          damage: damage,
          isPenetrating: isPenetrating,
        );
        continue;
      }

      final stats = _targetStatsOf(target);
      if (stats == null) continue;

      final healthLost = stats.healthLost(damage, isPenetrating: isPenetrating);
      final health = _changeHealth(target, -healthLost);
      if (health == null) continue;

      _noteHealth(
        target,
        before: health.before,
        damage: damage,
        armor: stats.armorAgainst(isPenetrating: isPenetrating),
        after: health.after,
      );
    }
  }

  // A reroll of the damage of the last hit replaces it: the target gets back
  // what the first roll took, then loses what the new one deals. The note
  // counts from the Health before the first roll.
  void _rerollHit(DiceRollResult first, DiceRollResult reroll) {
    final heroHit = _lastHeroHit;
    if (heroHit != null && identical(heroHit.damage, first)) {
      _sendHeroHit(
        reroll,
        isPenetrating: heroHit.isPenetrating,
        replacesId: heroHit.id,
      );
      return;
    }

    final hit = _lastHit;
    final target = reroll.roll.target;
    if (hit == null || !identical(hit.damage, first) || target == null) return;

    final stats = _targetStatsOf(target);
    if (stats == null) return;

    final healthLost = stats.healthLost(
      reroll.total,
      isPenetrating: hit.isPenetrating,
    );
    final health = _changeHealth(target, hit.healthLost - healthLost);
    if (health == null) return;

    _lastHit = (
      damage: reroll,
      isPenetrating: hit.isPenetrating,
      healthLost: healthLost,
      healthBefore: hit.healthBefore,
    );
    _noteHealth(
      target,
      before: hit.healthBefore,
      damage: reroll.total,
      armor: stats.armorAgainst(isPenetrating: hit.isPenetrating),
      after: health.after,
    );
  }

  // Sends the damage of a hit on a hero to the device that holds their sheet,
  // which takes their armour off it. False when it is not sent: the target is
  // an NPC, or there is no table of tests.
  bool _sendHeroHit(
    DiceRollResult damage, {
    required bool isPenetrating,
    String? replacesId,
  }) {
    final tests = widget.targetTests;
    final target = damage.roll.target;
    if (tests == null || target == null || target.characterId == null) {
      return false;
    }

    final id = tests.dealDamage(
      target: target,
      damage: damage.total,
      isPenetrating: isPenetrating,
      replacesId: replacesId,
    );
    _lastHeroHit = (damage: damage, isPenetrating: isPenetrating, id: id);
    return true;
  }

  // A hero's Health is on their sheet, as they have only one token; that of
  // an NPC copy is on its token. Returns the Health before and after, with
  // any bonus Health, or null for a target that has none this screen can
  // change.
  ({int before, int after})? _changeHealth(RollTarget target, int change) {
    final battleMap = widget.battleMap;
    final token = battleMap?.map.tokenById(target.tokenId);
    if (battleMap == null || token == null) return null;

    if (token.kind == BattleMapTokenKind.npc) {
      final before = token.health;
      if (before == null) return null;

      battleMap.perform(
        ChangeBattleMapTokenHealth(tokenId: token.id, change: change),
        by: BattleMapActor.hero(_character.id),
      );
      return (
        before: before,
        after: battleMap.map.tokenById(token.id)?.health ?? before,
      );
    }

    final hero = _heroOf(token);
    if (hero == null) return null;

    final combat = hero.combat;
    int total() => combat.currentHealth + combat.bonusHealth;
    final before = total();
    if (change < 0) combat.takeDamage(-change);
    if (change > 0) combat.heal(change);
    final after = total();
    if (after != before) {
      widget.onCharacterChanged?.call(hero.copyWith(combat: combat));
    }

    return (before: before, after: after);
  }

  void _noteHealth(
    RollTarget target, {
    required int before,
    required int damage,
    required int armor,
    required int after,
  }) {
    _rollHistory.add(
      HealthNote(
        name: target.name,
        characterId: target.characterId,
        before: before,
        damage: damage,
        armor: armor,
        after: after,
      ),
    );
  }

  void _loseMishapHealth(int amount) {
    final combat = _character.combat;

    combat.takeDamage(amount);
    _onCharacterChanged(_character.copyWith(combat: combat));
  }

  void _closeMagicMishap() {
    setState(() {
      _magicMishap = null;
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
                      onStartEffect: _hasCharacter ? _startStuntEffect : null,
                      activeEffects: {
                        for (final effect in _character.combat.effects)
                          effect.kind,
                      },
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

  // The magic mishap panel, sliding out of the top edge of the dice panel
  // as the stunts panel does.
  Widget _buildMagicMishapDrawer() {
    final magicMishap = _magicMishap;

    return Align(
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final insets = _sectionInsets(constraints.maxWidth);

          return RisingDrawer(
            left: insets.left,
            right: insets.right,
            child: magicMishap == null
                ? null
                : ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.7,
                    ),
                    child: ListenableBuilder(
                      listenable: _dice,
                      builder: (context, _) => MagicMishapPanel(
                        // A new mishap starts from its first step.
                        key: ObjectKey(magicMishap.castingRoll),
                        mishap: magicMishap.mishap,
                        attributes: _character.attributes,
                        combat: _character.combat,
                        onRoll: _rollMishap,
                        isRolling: _dice.isRolling,
                        onSpendMana: _spendMishapMana,
                        onLoseHealth: _loseMishapHealth,
                        onClose: _closeMagicMishap,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildRollHistoryOverlay(double sheetTop) {
    return _buildSheetOverlay(
      sheetTop: sheetTop,
      onClose: _closeRollHistory,
      child: ListenableBuilder(
        listenable: _rollHistory,
        builder: (context, _) => RollHistoryPanel(
          entries: _rollHistory.entriesFor(_character.id),
          onClose: _closeRollHistory,
        ),
      ),
    );
  }

  // A panel over the character sheet. It leaves the attributes column and
  // the dice panel uncovered; a tap beside it closes it.
  Widget _buildSheetOverlay({
    required double sheetTop,
    required VoidCallback onClose,
    required Widget child,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final left = _showsBattleMap
            ? 0.0
            : CharacterSheet.attributesColumnWidth(
                constraints.maxWidth,
                attributesFolded: _attributesFolded,
              );

        return Stack(
          children: [
            Positioned(
              left: left,
              right: 0,
              top: sheetTop,
              bottom: _dicePanelHeight,
              child: GestureDetector(
                onTap: onClose,
                child: Container(color: AppColors.scrim.withValues(alpha: 0.5)),
              ),
            ),
            Positioned(
              left: left,
              right: 8,
              top: sheetTop + 8,
              bottom: _dicePanelHeight + 8,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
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
    String spellName(TestRequest request) => switch (request.source) {
      SpellTestSource(:final spellId, :final spellName) =>
        spellName ??
            switch (findSpellById(spellId)) {
              final spell? => getSpellName(spell, languageCode),
              null => spellId,
            },
    };

    final notes = <({String key, String text})>[
      for (final (:request, :side) in _awaitedTests)
        (
          key: 'target-test-request-${request.id}',
          text: tests.wasTied(request.id)
              ? l10n.targetTestTie
              : l10n.targetTestRequest(
                  request.partyOf(side.other).name,
                  spellName(request),
                ),
        ),
      for (final request in tests.awaitedFrom(_character.id))
        if (tests.rollOf(request.id, TestSide.target) == null)
          (
            key: 'target-test-waiting-${request.id}',
            text: l10n.targetTestWaitingFor(request.target.name),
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
      for (final note in notes)
        Container(
          key: ValueKey(note.key),
          constraints: const BoxConstraints(maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.testRequest),
          ),
          child: Text(
            note.text,
            style: const TextStyle(color: AppColors.foreground, fontSize: 12),
          ),
        ),
    ];
  }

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

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Character sheet, or the battle map in its place
            Positioned.fill(
              child: CharacterController(
                character: _character,
                onCharacterChanged: _onCharacterChanged,
                onRoll: _executeRoll,
                onLeveledUp: _onLeveledUp,
                attributesFolded: _attributesFolded,
                onAttributesFoldedChanged: (folded) =>
                    setState(() => _attributesFolded = folded),
                coveredHeight: _dicePanelHeight,
                statsOf: widget.resolvesAttacks ? _targetStatsOf : null,
                onTargetHit: widget.resolvesAttacks ? _hitTarget : null,
                testHighlight: _testHighlight,
                onRequestTest: widget.targetTests == null
                    ? null
                    : _requestSpellTest,
                castTestOf: widget.targetTests == null ? null : _castTestOf,
                castSecondaryTestsOf: widget.targetTests == null
                    ? null
                    : _castSecondaryTestsOf,
                onSpellTestsClosed: _closeSpellTests,
                onTargetsHit: widget.resolvesAttacks ? _hitTargets : null,
                onTurnReset: _cancelOwnTests,
                layoutBuilder: (sheet, turn) => BattleMapSwitcher(
                  showsMap: _showsBattleMap,
                  onCloseMap: _closeBattleMap,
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
                      status: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          CharacterStatusCard.of(turn.character),
                          // The folded attributes column of the sheet, under
                          // the card, and the notes of the tests beside it.
                          Flexible(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                turn.attributes,
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 8,
                                  children: [
                                    ..._buildTestNotes(context),
                                    StatusTestButtons(
                                      combat: turn.character.combat,
                                      onChanged: turn.onCombatChanged,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      turnControls: turn.controls,
                      actionPanelOf: turn.actionList,
                      turnNumber: turn.turnNumber,
                      moveAllowance: turn.moveAllowance,
                      onWalked: turn.onWalked,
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
                child: IconButton(
                  onPressed: widget.onBackToCharacters,
                  icon: const Icon(Icons.arrow_back),
                  tooltip: context.l10n.backToCharacters,
                ),
              ),

            // The table of players and export of the character to a file.
            // The dice roller has no character for either.
            if (widget.character != null && !_showsBattleMap)
              Positioned(
                top: 4,
                right: 8,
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

            // Stunts panel
            Positioned(
              left: 0,
              right: 0,
              top: sheetTop,
              bottom: _dicePanelHeight,
              child: _buildStuntsDrawer(),
            ),

            // While a magic mishap is handled everything but its panel and
            // the dice panel is dimmed and cannot be tapped.
            if (_magicMishap != null)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: _dicePanelHeight,
                child: AbsorbPointer(
                  key: const ValueKey('magic-mishap-overlay'),
                  child: ColoredBox(
                    color: AppColors.scrim.withValues(alpha: 0.6),
                  ),
                ),
              ),

            // Magic mishap panel
            Positioned(
              left: 0,
              right: 0,
              top: sheetTop,
              bottom: _dicePanelHeight,
              child: _buildMagicMishapDrawer(),
            ),

            // Roll history, above a magic mishap too: closing it shows the
            // mishap again.
            if (_showRollHistory)
              Positioned.fill(child: _buildRollHistoryOverlay(sheetTop)),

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
                  onOpenHistory: _hasCharacter ? _openRollHistory : null,
                  magicMishapRoll: _magicMishap?.castingRoll,
                  showsMagicMishap: !_isMishapBadgeDismissed,
                  onDismissMagicMishap: _dismissMishapBadge,
                  rerollOffer: _reroll?.offer,
                  onReroll: _rollAgain,
                  onDismissReroll: _dismissReroll,
                  talentReminder: _talentReminder,
                  onDismissTalentReminder: _dismissTalentReminder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
