//lib/widgets/character/creation/character_creation_wizard.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/backgrounds.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_background.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';
import 'package:da_roller/screens/skin_selection_screen.dart';
import 'package:da_roller/services/character_creation_navigation.dart';
import 'package:da_roller/services/dice_roll_service.dart';
import 'package:da_roller/widgets/character/creation/steps/attributes_step.dart';
import 'package:da_roller/widgets/character/creation/steps/background_step.dart';
import 'package:da_roller/widgets/character/creation/steps/race_step.dart';
import 'package:da_roller/widgets/dice/panel/dice_group.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

class CharacterCreationWizard extends StatefulWidget {
  final Character character;
  final ValueChanged<Character> onCompleted;

  const CharacterCreationWizard({
    super.key,
    required this.character,
    required this.onCompleted,
  });

  @override
  State<CharacterCreationWizard> createState() =>
      _CharacterCreationWizardState();
}

class _CharacterCreationWizardState extends State<CharacterCreationWizard> {
  final _navigation = const CharacterCreationNavigation();
  final _diceGroupKey = GlobalKey<DiceGroupState>();
  final _diceRollService = DiceRollService();

  late Character _character;

  List<int?> _results = [null, null, null];

  bool _isRolling = false;
  int? _rollingAttributeIndex;

  DiceRollResult? _currentResult;
  DiceRoll? _currentRoll;

  int _diceCount = 3;
  int? _selectedModifier;
  String _modifierLabel = '';
  int? _selectedSingleDieIndex;

  DiceSetSkin _selectedSkinSet = DiceSetSkin.classic;

  bool get _isBusy => _isRolling || _rollingAttributeIndex != null;

  bool get _isAttackRoll => _currentRoll?.type == DiceRollType.attack;

  bool _isStepComplete(String stepId) {
    switch (stepId) {
      case 'attributes':
        return _character.attributes.length == 8 &&
            _character.attributes.every((attribute) => attribute.isRolled);

      case 'race':
        return _character.info.race.isNotEmpty;

      case 'background':
        final background = _getSelectedBackground();

        if (background == null) return false;

        final possibleBenefits = background
            .getPossibleAdditionalBenefitsForRace(_character.info.race);

        return possibleBenefits.isEmpty ||
            possibleBenefits.contains(_character.info.additionalBenefit);

      default:
        return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _character = widget.character;
  }

  void _updateCharacter(Character character) {
    setState(() {
      _character = character;
    });
  }

  // Finds the currently selected background.
  CharacterBackground? _getSelectedBackground() {
    for (final background in backgrounds) {
      if (background.name == _character.info.background) {
        return background;
      }
    }

    return null;
  }

  // Handles race selection and validates the current background.
  void _selectRace(String race) {
    final currentBackground = _getSelectedBackground();

    var backgroundName = _character.info.background;
    var additionalBenefit = _character.info.additionalBenefit;

    if (currentBackground != null) {
      final isAvailable = currentBackground.isAvailableForRace(race);

      if (!isAvailable) {
        backgroundName = '';
        additionalBenefit = '';
      } else {
        final possibleBenefits = currentBackground
            .getPossibleAdditionalBenefitsForRace(race);

        if (!possibleBenefits.contains(additionalBenefit)) {
          additionalBenefit = '';
        }
      }
    }

    _updateCharacter(
      _character.copyWith(
        info: _character.info.copyWith(
          race: race,
          background: backgroundName,
          additionalBenefit: additionalBenefit,
        ),
      ),
    );
  }

  // Handles background selection.
  void _selectBackground(String background) {
    if (background == _character.info.background) return;

    _updateCharacter(
      _character.copyWith(
        info: _character.info.copyWith(
          background: background,
          additionalBenefit: '',
        ),
      ),
    );
  }

  // Handles additional benefit selection.
  void _selectAdditionalBenefit(String benefit) {
    _updateCharacter(
      _character.copyWith(
        info: _character.info.copyWith(additionalBenefit: benefit),
      ),
    );
  }

  void _goNext() {
    final currentStep = _navigation.getCurrentStep(_character.creationStepId);

    if (_isBusy || !_isStepComplete(currentStep.id)) return;

    final nextStep = _navigation.getNextStep(currentStep.id);

    if (nextStep == null) {
      final completedCharacter = _character.copyWith(
        status: CharacterStatus.completed,
        clearCreationStepId: true,
      );

      widget.onCompleted(completedCharacter);
      return;
    }

    _updateCharacter(_character.copyWith(creationStepId: nextStep.id));
  }

  void _goBack() {
    if (_isBusy) return;

    final previousStep = _navigation.getPreviousStep(_character.creationStepId);

    if (previousStep == null) return;

    _updateCharacter(_character.copyWith(creationStepId: previousStep.id));
  }

  Future<void> _executeRoll(DiceRoll roll, {int? attributeIndex}) async {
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
    });

    try {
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

      if (attributeIndex != null) {
        final updatedAttributes = List.of(_character.attributes);
        final attribute = updatedAttributes[attributeIndex];

        updatedAttributes[attributeIndex] = attribute.copyWith(
          baseValue: result.attributeValue!,
          isRolled: true,
        );

        setState(() {
          _currentResult = result;
          _isRolling = false;
          _character = _character.copyWith(attributes: updatedAttributes);
        });
      } else {
        setState(() {
          _currentResult = result;
          _isRolling = false;
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isRolling = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to roll dice: $error')));
    }
  }

  Future<void> _rollAttribute(int index) async {
    if (_isBusy) return;

    if (_character.attributes[index].isRolled) return;

    setState(() {
      _rollingAttributeIndex = index;
    });

    try {
      await _executeRoll(
        const DiceRoll(type: DiceRollType.attributeGeneration, diceCount: 3),
        attributeIndex: index,
      );
    } finally {
      if (mounted) {
        setState(() {
          _rollingAttributeIndex = null;
        });
      }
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

  Future<void> _openSkinSelection() async {
    if (_isBusy) return;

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

  Widget _buildCurrentStep(CharacterCreationStep step) {
    switch (step.id) {
      case 'attributes':
        return AttributesStep(
          character: _character,
          isRolling: _isBusy,
          onRollAttribute: _rollAttribute,
        );

      case 'race':
        return RaceStep(
          selectedRace: _character.info.race,
          onSelectRace: _selectRace,
        );

      case 'background':
        return BackgroundStep(
          selectedRace: _character.info.race,
          selectedBackground: _character.info.background,
          selectedAdditionalBenefit: _character.info.additionalBenefit,
          onSelectBackground: _selectBackground,
          onSelectAdditionalBenefit: _selectAdditionalBenefit,
        );

      default:
        return _PlaceholderStep(title: step.title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _navigation.getCurrentStep(_character.creationStepId);
    final canGoBack = _navigation.canGoPrevious(currentStep.id);
    final isCurrentStepComplete = _isStepComplete(currentStep.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(value: _navigation.getProgress(currentStep.id)),
        const SizedBox(height: 16),
        Text(
          currentStep.title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Column(
            children: [
              Expanded(child: _buildCurrentStep(currentStep)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Row(
                  children: [
                    if (canGoBack)
                      OutlinedButton(
                        onPressed: _isBusy ? null : _goBack,
                        child: const Text('BACK'),
                      ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _isBusy || !isCurrentStepComplete
                          ? null
                          : _goNext,
                      child: const Text('NEXT'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        DicePanel(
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
              const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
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
      ],
    );
  }
}

class _PlaceholderStep extends StatelessWidget {
  final String title;

  const _PlaceholderStep({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('$title step will be implemented later.'));
  }
}
