//lib/screens/game_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

import 'package:da_roller/models/character/character.dart';

import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

import 'package:da_roller/widgets/effects/confetti_overlay.dart';

import 'package:da_roller/widgets/character/character_controller.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

class GameScreen extends StatefulWidget {
  final Character? character;
  final ValueChanged<Character>? onCharacterChanged;
  final VoidCallback onBackToCharacters;

  const GameScreen({
    super.key,
    this.character,
    this.onCharacterChanged,
    required this.onBackToCharacters,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _dice = DiceRollController();

  late Character _character;

  bool _showConfetti = false;

  // Text under the confetti. Built at show time, so it follows the
  // language of the app.
  String Function(AppLocalizations l10n) _confettiText = (_) => '';

  @override
  void initState() {
    super.initState();
    _character = widget.character ?? Character();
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
    _dice.dispose();
    super.dispose();
  }

  void _onCharacterChanged(Character character) {
    setState(() {
      _character = character;
    });

    widget.onCharacterChanged?.call(character);
  }

  Future<void> _executeRoll(DiceRoll roll) async {
    if (_dice.isRolling) return;

    setState(() {
      _showConfetti = false;
    });

    final DiceRollResult? result;

    try {
      result = await _dice.roll(roll);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.unableToRollDice(error.toString())),
        ),
      );
      return;
    }

    if (!mounted || result == null || !result.hasStunts) return;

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

  void _onConfettiComplete() {
    if (!mounted) return;

    setState(() {
      _showConfetti = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF181818);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Character sheet
            Positioned.fill(
              top: 56,
              child: CharacterController(
                character: _character,
                onCharacterChanged: _onCharacterChanged,
                onRoll: _executeRoll,
                onLeveledUp: _onLeveledUp,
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

            // Dark overlay
            if (_showConfetti)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(color: Colors.black.withValues(alpha: 0.6)),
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
              child: DicePanel(
                controller: _dice,
                onOpenSkinSelection: _openSkinSelection,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
