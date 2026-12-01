//lib/screens/dice_screen.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

import 'package:da_roller/models/character/character.dart';

import 'package:da_roller/services/dice_roll_service.dart';

import 'package:da_roller/widgets/dice/panel/dice_group.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

import 'package:da_roller/widgets/effects/confetti_overlay.dart';

import 'package:da_roller/widgets/character/character_controller.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

class DiceScreen extends StatefulWidget {
  final Character? character;
  final ValueChanged<Character>? onCharacterChanged;
  final VoidCallback onBackToCharacters;

  const DiceScreen({
    super.key,
    this.character,
    this.onCharacterChanged,
    required this.onBackToCharacters,
  });

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen> {
  final _diceGroupKey = GlobalKey<DiceGroupState>();
  final _diceRollService = DiceRollService();

  late Character _character;

  List<int?> _results = [null, null, null];

  bool _isRolling = false;
  bool _showConfetti = false;

  DiceRollResult? _currentResult;

  int _diceCount = 3;
  int? _selectedModifier;
  String _modifierLabel = '';

  int? _selectedSingleDieIndex;

  DiceRoll? _currentRoll;

  DiceSetSkin _selectedSkinSet = DiceSetSkin.classic;

  bool get _isAttackRoll => _currentRoll?.type == DiceRollType.attack;

  @override
  void initState() {
    super.initState();
    _character = widget.character ?? Character();
  }

  @override
  void didUpdateWidget(covariant DiceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.character?.id != widget.character?.id &&
        widget.character != null) {
      _character = widget.character!;
    }
  }

  void _onCharacterChanged(Character character) {
    setState(() {
      _character = character;
    });

    widget.onCharacterChanged?.call(character);
  }

  Future<void> _executeRoll(DiceRoll roll) async {
    if (_isRolling) return;

    setState(() {
      _currentRoll = roll;
      _currentResult = null;

      _diceCount = roll.diceCount;

      _selectedModifier = roll.modifierLabel == null ? null : roll.modifier;

      _modifierLabel = roll.modifierLabel ?? '';

      _selectedSingleDieIndex = roll.type == DiceRollType.simple1d6roll
          ? roll.targetDieIndex
          : null;

      _results = List.filled(roll.diceCount < 3 ? 3 : roll.diceCount, null);

      _isRolling = true;
      _showConfetti = false;
    });

    try {
      // Wait until DiceGroup is rebuilt with the new diceCount.
      await WidgetsBinding.instance.endOfFrame;

      if (!mounted) return;

      final diceGroup = _diceGroupKey.currentState;

      if (diceGroup == null) {
        throw StateError('DiceGroup is not mounted.');
      }

      final diceResults = await diceGroup.roll(roll);

      if (!mounted) return;

      final result = _diceRollService.createResult(
        roll: roll,
        diceResults: diceResults,
      );

      setState(() {
        _currentResult = result;

        if (result.hasStunts) {
          _showConfetti = true;
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _isRolling = false;
        });
      }

      rethrow;
    }
  }

  void _onResultsChanged(List<int?> results) {
    if (!mounted) return;

    setState(() {
      _results = List.of(results);
    });
  }

  void _onRollingChanged(bool isRolling) {
    if (!mounted) return;

    setState(() {
      _isRolling = isRolling;
    });
  }

  void _onConfettiComplete() {
    if (!mounted) return;

    setState(() {
      _showConfetti = false;
    });
  }

  Future<void> _openSkinSelection() async {
    if (_isRolling) return;

    final selectedSkinSet = await Navigator.push<DiceSetSkin>(
      context,
      MaterialPageRoute(
        builder: (_) => SkinSelectionScreen(selectedSkinSet: _selectedSkinSet),
      ),
    );

    if (!mounted || selectedSkinSet == null) return;

    if (selectedSkinSet.id != _selectedSkinSet.id) {
      setState(() {
        _selectedSkinSet = selectedSkinSet;
        _results = List.filled(_diceCount < 3 ? 3 : _diceCount, null);
        _currentResult = null;
      });
    }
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
              ),
            ),

            // Back to character selection
            Positioned(
              top: 4,
              left: 8,
              child: IconButton(
                onPressed: widget.onBackToCharacters,
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Back to characters',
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
                  stuntCount: _currentResult?.stuntCount ?? 0,
                  onComplete: _onConfettiComplete,
                ),
              ),

            // Dice panel
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DicePanel(
                diceGroupKey: _diceGroupKey,
                results: _results,
                isRolling: _isRolling,
                selectedSkinSet: _selectedSkinSet,
                modifier: _selectedModifier,
                modifierLabel: _modifierLabel,
                diceCount: _diceCount,
                onResultsChanged: _onResultsChanged,
                onRollingChanged: _onRollingChanged,
                onOpenSkinSelection: _openSkinSelection,
                onRollAll: () {
                  _executeRoll(
                    const DiceRoll(
                      type: DiceRollType.simple3d6roll,
                      diceCount: 3,
                    ),
                  );
                },
                rollResult: _currentResult,
                isAttackRoll: _isAttackRoll,
                onSingleRollRequested: (index) {
                  _executeRoll(
                    DiceRoll(
                      type: DiceRollType.simple1d6roll,
                      diceCount: 1,
                      targetDieIndex: index,
                    ),
                  );
                },
                selectedSingleDieIndex: _selectedSingleDieIndex,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
