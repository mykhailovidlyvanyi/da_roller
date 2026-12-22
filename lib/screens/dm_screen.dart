//lib/screens/dm_screen.dart

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/l10n/action/combat_effect_name.dart';
import 'package:da_roller/data/stunts/stunt_tables.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/services/combat_effect_service.dart';
import 'package:da_roller/services/npc_file_service.dart';
import 'package:da_roller/services/stunt_cost_service.dart';
import 'package:da_roller/services/target_test_service.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

import 'package:da_roller/widgets/common/measure_size.dart';
import 'package:da_roller/widgets/common/raised_panel.dart';
import 'package:da_roller/widgets/common/rising_drawer.dart';
import 'package:da_roller/widgets/common/side_drawer.dart';
import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/history/roll_history_drawer.dart';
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

  // The tests asked of the NPCs on the map, which the game master rolls.
  // Without it there are none.
  final TargetTestsController? targetTests;

  // Tests roll set dice with it; the dice panel rolls otherwise.
  final DiceRoller? diceRoller;

  const DmScreen({
    super.key,
    this.roster,
    this.fileService = const NpcFileService(),
    this.rollHistory,
    this.gameTable,
    this.battleMap,
    this.targetTests,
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
        widget.gameTable ?? GameTableController(rollHistory: _rollHistory);
    _dice.addListener(_updateStuntsOnRoll);
    for (final listenable in _testSources) {
      listenable?.addListener(_cancelGoneTests);
    }
    _cancelGoneTests();
    _openNpcId = _roster.selected?.id;
    _roster.addListener(_closeCopyOfOther);
  }

  @override
  void dispose() {
    _roster.removeListener(_closeCopyOfOther);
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

  void _updateCopy(BattleMapToken token, Npc changed) {
    final combat = changed.character.combat;

    _roster.updateCopy(token.id, changed);
    widget.battleMap?.perform(
      SetBattleMapTokenHealth(
        tokenId: token.id,
        health: combat.currentHealth,
        maxHealth: combat.maxHealth,
      ),
      by: const BattleMapActor.gameMaster(),
    );
  }

  // -- Rolls ----------------------------------------------------------------

  Future<DiceRollResult?> _roll(
    Npc npc,
    DiceRoll roll, {
    String? tokenName,
  }) async {
    if (_dice.isRolling) return null;

    _rollingNpcId = npc.id;
    _rollingTokenName = tokenName;
    if (roll.canGenerateStunts) _stuntsNpcId = npc.id;
    setState(() => _confettiStunts = null);

    try {
      final result = await _dice.roll(roll);

      if (mounted && result != null && result.hasStunts) {
        setState(() => _confettiStunts = result.stuntCount ?? 0);
      }

      return result;
    } catch (error) {
      if (mounted) {
        _showMessage(context.l10n.unableToRollDice(error.toString()));
      }
      return null;
    } finally {
      _rollingNpcId = null;
      _rollingTokenName = null;
    }
  }

  // Every finished roll goes to the roll history, and to the table when
  // its NPC shares its rolls. A roll of the dice panel with no NPC open
  // stays on this screen.
  void _recordRoll(DiceRollResult result) {
    final rollingId = _rollingNpcId;
    final rolling = rollingId == null ? null : _roster.npcById(rollingId);
    final npc = rolling ?? _roster.selected;
    final tokenName = rolling == null ? _openToken?.label : _rollingTokenName;

    final record = RollRecord.local(
      characterId: npc?.id ?? DmScreen.gmName,
      characterName: npc == null
          ? DmScreen.gmName
          : DmScreen.rollerName(tokenName ?? _displayName(npc)),
      result: result,
      isGmOnly: npc != null && !npc.sharesRolls,
    );

    _rollHistory.add(record);

    if (npc != null && npc.sharesRolls) {
      unawaited(_gameTable.shareRoll(record));
    }
  }

  // -- Tests of the NPCs ----------------------------------------------------

  // What decides which tests there is still an NPC for.
  List<Listenable?> get _testSources => [
    widget.targetTests,
    widget.battleMap,
    _roster,
  ];

  Npc? _npcOfToken(String tokenId) {
    final token = widget.battleMap?.map.tokenById(tokenId);

    return token == null ? null : _roster.copyOf(token);
  }

  // Nobody can roll for an NPC that left the map or was deleted, so the caster
  // does not wait for it.
  void _cancelGoneTests() {
    final tests = widget.targetTests;
    if (tests == null) return;

    for (final (:request, :side) in tests.involvingNpcs) {
      if (tests.isAwaiting(request.id, side) &&
          _npcOfToken(request.partyOf(side).tokenId) == null) {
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
            winner: null,
          )
        else if (tests.outcomeOf(request.id) case TestWon(:final winner)
            when request.isOpposed && !_dismissedTests.contains(request.id))
          (
            npc: npc,
            request: request,
            side: side,
            wasTied: false,
            winner: winner,
          ),
  ];

  Future<void> _rollTest(NpcTest test, DiceRoll roll) async {
    final languageCode = Localizations.localeOf(context).languageCode;
    final (:npc, :request, :side, wasTied: _, winner: _) = test;
    final roller = request.partyOf(side).name;

    final result = await _roll(
      npc,
      TargetTestService.asTestRoll(
        CombatEffectService.applyTo(
          roll,
          character: npc.character,
          nameOf: (effect) => getCombatEffectName(effect.kind, languageCode),
        ),
        request,
        side,
      ),
      tokenName: roller,
    );
    if (result == null) return;

    _endNextTestEffects(request.partyOf(side).tokenId);
    widget.targetTests?.submitRoll(
      request.id,
      side,
      TargetTestService.testRollOf(
        result,
        RollRecord.local(
          characterId: npc.id,
          characterName: DmScreen.rollerName(roller),
          result: result,
          isGmOnly: !npc.sharesRolls,
        ),
        npc.character.attributes,
      ),
    );
  }

  // The copy may have changed while the dice were rolling.
  void _endNextTestEffects(String tokenId) {
    final token = widget.battleMap?.map.tokenById(tokenId);
    final npc = token == null ? null : _roster.copyOf(token);
    if (token == null || npc == null) return;

    npc.character.combat.endNextTestEffects();
    _updateCopy(token, npc);
  }

  Widget _buildNpcTests(TargetTestsController targetTests) => ListenableBuilder(
    listenable: Listenable.merge([targetTests, widget.battleMap, _dice]),
    builder: (context, _) {
      final tests = _npcTests(targetTests);
      if (tests.isEmpty) return const SizedBox.shrink();

      return NpcTestsPanel(
        tests: tests,
        canRoll: !_dice.isRolling,
        onRoll: _rollTest,
        onDismiss: (test) =>
            setState(() => _dismissedTests.add(test.request.id)),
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
    if (rolled == null) return;

    setState(() {
      _stunts = rolled;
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

  void _openBattleMap() => setState(() => _showsBattleMap = true);

  void _closeBattleMap() => setState(() => _showsBattleMap = false);

  void _onDicePanelSizeChanged(Size size) {
    if (!mounted || size.height == _dicePanelHeight) return;

    setState(() => _dicePanelHeight = size.height);
  }

  // -- NPCs -----------------------------------------------------------------

  Future<void> _confirmDelete(Npc npc) async {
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
      listenable: Listenable.merge([_roster, widget.battleMap, _activeToken]),
      builder: (context, _) {
        final selected = _roster.selected;
        final openToken = _openToken;

        return Scaffold(
          backgroundColor: AppColors.background,
          // The battle map has its own top bar.
          appBar: _showsBattleMap
              ? null
              : AppBar(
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
          body: Stack(
            children: [
              // The NPCs, or the battle map in their place.
              Positioned.fill(
                bottom: _dicePanelHeight,
                child: BattleMapSwitcher(
                  showsMap: _showsBattleMap,
                  onCloseMap: _closeBattleMap,
                  mapBuilder: (_) => BattleMapBoard.gameMaster(
                    controller: widget.battleMap!,
                    onClose: _closeBattleMap,
                    roster: _roster,
                    activeToken: _activeToken,
                  ),
                  sheet: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _NpcTabs(
                        roster: _roster,
                        onDelete: _confirmDelete,
                        onImport: _import,
                      ),
                      const Divider(height: 1, color: AppColors.divider),
                      Expanded(
                        child: switch (selected) {
                          null => _EmptyRoster(
                            onAdd: _roster.add,
                            onImport: _import,
                          ),
                          final npc when npc.isSaved => NpcHeroSheet(
                            key: ValueKey('sheet-${npc.id}'),
                            npc: openToken == null
                                ? npc
                                : _roster.copyOf(openToken) ?? npc,
                            onChanged: openToken == null
                                ? _roster.update
                                : (changed) => _updateCopy(openToken, changed),
                            onRoll: (roll) =>
                                _roll(npc, roll, tokenName: openToken?.label),
                            copies:
                                widget.battleMap?.map.copiesOf(npc.id) ??
                                const [],
                            openCopyId: openToken?.id,
                            onCopyOpened: (id) => _activeToken.value = id,
                            attributesFolded: _attributesFolded,
                            onAttributesFoldedChanged: (folded) =>
                                setState(() => _attributesFolded = folded),
                            onEdit: () =>
                                _roster.setSaved(npc.id, saved: false),
                          ),
                          final npc => NpcEditForm(
                            key: ValueKey('form-${npc.id}'),
                            npc: npc,
                            onChanged: _roster.update,
                            onSave: () => _roster.setSaved(npc.id, saved: true),
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // The tests of the NPCs, over the map as over the sheets. They
              // move aside with the roll history, as far as there is room.
              if (widget.targetTests case final targetTests?)
                Positioned.fill(
                  top: 72,
                  bottom: _dicePanelHeight + 12,
                  child: LayoutBuilder(
                    builder: (context, constraints) => AnimatedPadding(
                      duration: SideDrawer.duration,
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.only(
                        right: max(
                          0,
                          min(
                            RollHistoryDrawer.widthIn(
                                  constraints.maxWidth,
                                  isOpen: _showRollHistory,
                                ) +
                                12,
                            constraints.maxWidth - NpcTestsPanel.width,
                          ),
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: _buildNpcTests(targetTests),
                      ),
                    ),
                  ),
                ),

              // Stunts panel, sliding out of the top edge of the dice panel.
              Positioned.fill(
                bottom: _dicePanelHeight,
                child: _buildStuntsDrawer(),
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
                  showsHiddenTargetNumbers: true,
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
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStuntsDrawer() {
    final token = _openToken;
    final npc = token == null ? _roster.selected : _roster.copyOf(token);
    final stunts = npc?.id == _stuntsNpcId ? _stunts : null;
    final isSheet = npc?.isSaved ?? false;

    return Align(
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Over a hero sheet it is as wide as its sections, over the form
          // as wide as the form.
          final side = max(
            RaisedPanel.shadowRoom,
            (constraints.maxWidth - _sheetMaxWidth) / 2,
          );
          final insets = isSheet
              ? _sectionInsets(constraints.maxWidth)
              : EdgeInsets.only(left: side, right: side);

          return RisingDrawer(
            left: max(insets.left, RaisedPanel.shadowRoom),
            right: max(insets.right, RaisedPanel.shadowRoom),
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

// A row of NPC tabs with buttons that add a new one or import some from a
// file at the end. An NPC whose rolls are hidden from the players has a
// crossed eye. The "x" of a tab deletes its NPC, the open one or not. Tabs
// are dragged into another order: right away with a mouse, after a long
// press on a phone, where a plain drag scrolls the row.
class _NpcTabs extends StatelessWidget {
  static const double _height = 56;

  final NpcRosterController roster;
  final ValueChanged<Npc> onDelete;
  final VoidCallback onImport;

  const _NpcTabs({
    required this.roster,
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
          child: _AddOrImport(onAdd: roster.add, onImport: onImport),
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
      avatar: npc.sharesRolls
          ? null
          : const Icon(Icons.visibility_off, size: 16, color: AppColors.muted),
      tooltip: npc.sharesRolls ? null : l10n.npcRollsHidden,
      label: Text(name.isEmpty ? l10n.npcUnnamed : name),
      selected: isOpen,
      showCheckmark: false,
      selectedColor: AppColors.surfaceRaised,
      backgroundColor: AppColors.background,
      side: BorderSide(color: isOpen ? AppColors.selected : AppColors.border),
      onSelected: (_) => roster.select(index),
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
