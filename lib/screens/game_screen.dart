//lib/screens/game_screen.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/controllers/roll_history_controller.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_record.dart';

import 'package:da_roller/models/character/character.dart';

import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';
import 'package:da_roller/widgets/dice/stunts/stunts_table.dart';
import 'package:da_roller/widgets/common/measure_size.dart';

import 'package:da_roller/widgets/effects/confetti_overlay.dart';

import 'package:da_roller/widgets/character/character_controller.dart';
import 'package:da_roller/widgets/character/character_sheet.dart';
import 'package:da_roller/widgets/character/export_character_button.dart';
import 'package:da_roller/widgets/table/game_table_button.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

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

  const GameScreen({
    super.key,
    this.character,
    this.onCharacterChanged,
    required this.onBackToCharacters,
    this.rollHistory,
    this.gameTable,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _dice = DiceRollController(onRolled: _recordRoll);

  late final RollHistoryController _rollHistory;
  late final bool _ownsRollHistory;

  late Character _character;

  bool _showConfetti = false;

  bool _showStunts = false;

  bool _showRollHistory = false;

  // Whether the attributes column of the sheet is folded to the side.
  bool _attributesFolded = false;

  // Height of the dice panel, so the stunts table stays above it.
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
    _dice.addListener(_closeStuntsOnRoll);
    _renameAtTable();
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

  // A new roll replaces the stunt points the table was opened for.
  void _closeStuntsOnRoll() {
    if (_showStunts && _dice.isRolling) {
      setState(() {
        _showStunts = false;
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
    _dice.removeListener(_closeStuntsOnRoll);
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

    final DiceRollResult? result;

    try {
      result = await _dice.roll(roll);
    } catch (error) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.unableToRollDice(error.toString())),
        ),
      );
      return null;
    }

    if (!mounted || result == null || !result.hasStunts) return result;

    final stuntCount = result.stuntCount ?? 0;

    _celebrate((l10n) => l10n.stuntCount(stuntCount));

    return result;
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

  void _openStunts() {
    setState(() {
      _showStunts = true;
      _showRollHistory = false;
    });
  }

  void _openRollHistory() {
    setState(() {
      _showRollHistory = true;
      _showStunts = false;
    });
  }

  void _closeRollHistory() {
    setState(() {
      _showRollHistory = false;
    });
  }

  void _closeStunts() {
    setState(() {
      _showStunts = false;
    });
  }

  void _onDicePanelSizeChanged(Size size) {
    if (!mounted || size.height == _dicePanelHeight) return;

    setState(() {
      _dicePanelHeight = size.height;
    });
  }

  Widget _buildStuntsOverlay(double sheetTop) {
    final stuntPoints = _dice.currentResult?.stuntCount;

    if (stuntPoints == null) return const SizedBox.shrink();

    return _buildSheetOverlay(
      sheetTop: sheetTop,
      onClose: _closeStunts,
      child: StuntsTable(
        title: context.l10n.combatStunts,
        stunts: combatStunts,
        stuntPoints: stuntPoints,
        onClose: _closeStunts,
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
          records: _rollHistory.recordsFor(_character.id),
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
        final left = CharacterSheet.attributesColumnWidth(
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
            // Character sheet
            Positioned.fill(
              top: sheetTop,
              child: CharacterController(
                character: _character,
                onCharacterChanged: _onCharacterChanged,
                onRoll: _executeRoll,
                onLeveledUp: _onLeveledUp,
                attributesFolded: _attributesFolded,
                onAttributesFoldedChanged: (folded) =>
                    setState(() => _attributesFolded = folded),
              ),
            ),

            // Back to character selection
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
            if (widget.character != null)
              Positioned(
                top: 4,
                right: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.gameTable case final gameTable?)
                      GameTableButton(
                        controller: gameTable,
                        characterName: _character.info.name,
                      ),
                    ExportCharacterButton(character: _character),
                  ],
                ),
              ),

            // Stunts table
            if (_showStunts)
              Positioned.fill(child: _buildStuntsOverlay(sheetTop)),

            // Roll history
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
                  onOpenStunts: _openStunts,
                  onOpenHistory: _hasCharacter ? _openRollHistory : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
