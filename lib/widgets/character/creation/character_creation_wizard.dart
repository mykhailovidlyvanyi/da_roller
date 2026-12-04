// lib/widgets/character/creation/character_creation_wizard.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/character_class_service.dart';
import 'package:da_roller/services/character_creation_navigation.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dice_roll_service.dart';

import 'package:da_roller/services/talents/character_talent_service.dart';
import 'package:da_roller/services/character_language_service.dart';

import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';
import 'package:da_roller/widgets/character/attributes/attributes_section.dart';
import 'package:da_roller/widgets/character/creation/character_creation_stepper.dart';
import 'package:da_roller/widgets/character/creation/steps/attributes_step.dart';
import 'package:da_roller/widgets/character/creation/steps/background_step.dart';
import 'package:da_roller/widgets/character/creation/steps/class_step.dart';
import 'package:da_roller/widgets/character/creation/steps/equipment_step.dart';
import 'package:da_roller/widgets/character/creation/steps/gender_step.dart';
import 'package:da_roller/widgets/character/creation/steps/goals_and_relationships_step.dart';
import 'package:da_roller/widgets/character/creation/steps/name_and_appearance_step.dart';
import 'package:da_roller/widgets/character/creation/steps/race_step.dart';

import 'package:da_roller/widgets/dice/panel/dice_group.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

import 'package:da_roller/data/background/character_roll_background_bonus_tables.dart';

import 'package:da_roller/models/character/home_county.dart';

class CharacterCreationWizard extends StatefulWidget {
  final Character character;
  final ValueChanged<Character> onCompleted;
  final ValueChanged<Character> onCharacterChanged;

  const CharacterCreationWizard({
    super.key,
    required this.character,
    required this.onCompleted,
    required this.onCharacterChanged,
  });

  @override
  State<CharacterCreationWizard> createState() =>
      _CharacterCreationWizardState();
}

class _CharacterCreationWizardState extends State<CharacterCreationWizard> {
  final Set<String> _completedSteps = {};
  final Map<String, CharacterClassSelection> _classSelections = {};

  final _navigation = const CharacterCreationNavigation();
  final _diceGroupKey = GlobalKey<DiceGroupState>();
  final _diceRollService = DiceRollService();

  final _attributeAnimationController = AttributeAnimationController();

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

  bool _isDuplicateBackgroundBonus = false;

  @override
  void initState() {
    super.initState();

    _character = widget.character;

    final selectedClassId = _character.info.characterClassId;

    if (selectedClassId.isNotEmpty) {
      _classSelections[selectedClassId] = _character.classSelection;
    }
  }

  @override
  void dispose() {
    _attributeAnimationController.dispose();
    super.dispose();
  }

  bool _areRequiredFieldsCompleted(String stepId) {
    switch (stepId) {
      case 'attributes':
        return _character.attributes.length == 8 &&
            _character.attributes.every(
              (attribute) => attribute.baseValue != null,
            );

      case 'race':
        return _character.info.race.isNotEmpty;

      case 'gender':
        return _character.info.gender.isNotEmpty;

      case 'background':
        return CharacterBackgroundService.isSelectionComplete(_character);

      case 'class':
        return CharacterClassService.isStepComplete(_character);

      case 'name-and-appearances':
        return _character.info.name.trim().isNotEmpty;

      case 'equipment':
        return _character.money.totalCopperCoins > 0;

      case 'goals-and-relationships':
        return true;

      default:
        return false;
    }
  }

  Widget _buildAttributesPreview() {
    return AttributesSection(
      attributes: _character.attributes,
      readOnly: true,
      animationController: _attributeAnimationController,
      onChanged: (_) {},
      onRoll: (_) {},
    );
  }

  // Attribute change detection.

  bool _attributesHaveChanged(
    List<CharacterAttribute> oldAttributes,
    List<CharacterAttribute> newAttributes,
  ) {
    if (oldAttributes.length != newAttributes.length) return true;

    for (var i = 0; i < oldAttributes.length; i++) {
      final oldAttribute = oldAttributes[i];
      final newAttribute = newAttributes[i];

      if (oldAttribute.name != newAttribute.name ||
          oldAttribute.baseValue != newAttribute.baseValue) {
        return true;
      }

      if (!_mapsAreEqual(oldAttribute.bonuses, newAttribute.bonuses)) {
        return true;
      }

      if (!_focusesAreEqual(oldAttribute.focuses, newAttribute.focuses)) {
        return true;
      }
    }

    return false;
  }

  bool _mapsAreEqual(Map<String, int> first, Map<String, int> second) {
    if (first.length != second.length) return false;

    for (final entry in first.entries) {
      if (second[entry.key] != entry.value) return false;
    }

    return true;
  }

  bool _focusesAreEqual(
    List<CharacterFocusAssignment> first,
    List<CharacterFocusAssignment> second,
  ) {
    if (first.length != second.length) return false;

    for (var i = 0; i < first.length; i++) {
      final firstFocus = first[i];
      final secondFocus = second[i];

      if (firstFocus.focusId != secondFocus.focusId ||
          firstFocus.customName != secondFocus.customName ||
          firstFocus.source.type != secondFocus.source.type ||
          firstFocus.source.id != secondFocus.source.id) {
        return false;
      }
    }

    return true;
  }

  void _notifyAttributeChanges(
    List<CharacterAttribute> oldAttributes,
    List<CharacterAttribute> newAttributes,
  ) {
    if (!_attributesHaveChanged(oldAttributes, newAttributes)) return;

    _attributeAnimationController.update(oldAttributes, newAttributes);
  }

  void _updateCharacter(Character character) {
    _notifyAttributeChanges(_character.attributes, character.attributes);

    setState(() {
      _character = character;
    });

    widget.onCharacterChanged(character);
  }

  // Applies a rules update. A null result means the change was rejected.
  void _applyUpdate(Character? updatedCharacter) {
    if (updatedCharacter == null) return;

    _updateCharacter(updatedCharacter);
  }

  // Handles race selection and validates the current background.
  void _selectRace(String race) {
    if (race == _character.info.race) return;

    _changeRaceOrGender(race: race);
  }

  // Handles gender selection and validates the current background.
  void _selectGender(String gender) {
    if (gender == _character.info.gender) return;

    _changeRaceOrGender(gender: gender);
  }

  void _changeRaceOrGender({String? race, String? gender}) {
    final updatedCharacter = CharacterBackgroundService.changeRaceOrGender(
      _character,
      race: race,
      gender: gender,
    );

    // A duplicate warning only makes sense while roll bonuses are kept.
    if (updatedCharacter.rollBackgroundBonuses.isEmpty) {
      _isDuplicateBackgroundBonus = false;
    }

    _updateCharacter(updatedCharacter);
  }

  // Handles Background selection using its stable ID.
  void _selectBackground(String backgroundId) {
    final updatedCharacter = CharacterBackgroundService.selectBackground(
      _character,
      backgroundId,
    );

    if (updatedCharacter == null) return;

    _isDuplicateBackgroundBonus = false;
    _updateCharacter(updatedCharacter);
  }

  void _selectHomeCounty(HomeCounty? homeCounty) {
    _applyUpdate(
      CharacterBackgroundService.selectHomeCounty(_character, homeCounty),
    );
  }

  // The Background attribute is always selected automatically.
  void _selectAttribute(String _) {
    _applyUpdate(CharacterBackgroundService.syncAttributeBonus(_character));
  }

  void _selectFocus(String focus) {
    _applyUpdate(CharacterBackgroundService.selectFocus(_character, focus));
  }

  // All Background languages are always selected automatically.
  void _selectLanguages(List<String> _) {
    _applyUpdate(CharacterBackgroundService.syncLanguages(_character));
  }

  // Handles Class selection.
  void _selectClass(String classId) {
    final availableClasses = CharacterClassService.availableClassesFor(
      _character,
    );

    if (!availableClasses.contains(classId)) return;
    if (classId == _character.info.characterClassId) return;

    // Save the current class selections before switching.
    final currentClassId = _character.info.characterClassId;

    if (currentClassId.isNotEmpty) {
      _classSelections[currentClassId] = _character.classSelection;
    }

    // Restore previously saved selections or create an empty selection.
    final restoredSelection =
        _classSelections[classId] ?? CharacterClassSelection();

    _classSelections[classId] = restoredSelection;

    final updatedCharacter = _character.copyWith(
      info: _character.info.copyWith(characterClassId: classId),
      classSelection: restoredSelection,
    );

    _updateCharacter(
      CharacterClassService.withUpdatedWeaponProficiencies(updatedCharacter),
    );
  }

  // Handles class weapon group and power selections.
  void _updateClassSelection(CharacterClassSelection selection) {
    final currentClassId = _character.info.characterClassId;

    if (currentClassId.isNotEmpty) {
      _classSelections[currentClassId] = selection;
    }

    final updatedCharacter = _character.copyWith(classSelection: selection);

    _updateCharacter(
      CharacterClassService.withUpdatedWeaponProficiencies(updatedCharacter),
    );
  }

  // Resets all data selected on the current creation step.
  Character _resetStepData(Character character, String stepId) {
    switch (stepId) {
      case 'race':
        return character.copyWith(info: character.info.copyWith(race: ''));

      case 'gender':
        return character.copyWith(info: character.info.copyWith(gender: ''));

      case 'background':
        return CharacterBackgroundService.resetStep(character);

      case 'class':
        return CharacterClassService.withUpdatedWeaponProficiencies(
          character.copyWith(
            info: character.info.copyWith(characterClassId: ''),
            classSelection: CharacterClassSelection(),
          ),
        );

      case 'name-and-appearances':
        return character.copyWith(
          info: character.info.copyWith(
            name: '',
            age: '',
            weight: '',
            height: '',
            appearance: '',
            experience: '',
            clearAvatar: true,
          ),
        );

      case 'equipment':
        return character.copyWith(
          inventory: CharacterInventory(),
          equipment: const CharacterEquipment(),
          money: CharacterMoney(),
        );

      case 'goals-and-relationships':
        return character.copyWith(
          info: character.info.copyWith(goals: '', relationships: ''),
        );

      default:
        return character;
    }
  }

  // Marks the current step as completed and moves to the next step.
  void _goNext() {
    final currentStep = _navigation.getCurrentStep(_character.creationStepId);

    final isBusy = _isBusy;
    final areFieldsCompleted = _areRequiredFieldsCompleted(currentStep.id);

    if (isBusy || !areFieldsCompleted) return;

    final nextStep = _navigation.getNextStep(currentStep.id);

    _completedSteps.add(currentStep.id);

    if (nextStep == null) {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: _character.talents,
        characterClassId: _character.info.characterClassId,
        classSelection: _character.classSelection,
      );

      var completedCharacter = _character.copyWith(
        status: CharacterStatus.completed,
        clearCreationStepId: true,
        talents: talents,
      );

      final background = CharacterBackgroundService.selectedBackground(
        _character,
      );

      if (background != null) {
        completedCharacter = CharacterLanguageService.syncBackgroundLanguages(
          character: completedCharacter,
          backgroundId: background.id,
          backgroundBenefits: background
              .getBackgroundBonusLanguageChooseAllForRace(
                completedCharacter.info.race,
              ),
          rollBonuses: completedCharacter.rollBackgroundBonuses,
        );
      }

      widget.onCompleted(completedCharacter);
      return;
    }

    var updatedCharacter = _character;

    if (nextStep.id == 'equipment') {
      updatedCharacter =
          CharacterEquipmentService.addMandatoryStartingEquipment(
            updatedCharacter,
          );
    }

    updatedCharacter = updatedCharacter.copyWith(creationStepId: nextStep.id);

    _attributeAnimationController.reset();

    setState(() {
      _character = updatedCharacter;
    });

    widget.onCharacterChanged(updatedCharacter);
  }

  // Returns to the previous step and resets the current step's data.

  void _goBack() {
    if (_isBusy) return;

    final currentStep = _navigation.getCurrentStep(_character.creationStepId);
    final currentIndex = _navigation.steps.indexWhere(
      (step) => step.id == currentStep.id,
    );

    if (currentIndex <= 0) return;

    final previousStep = _navigation.steps[currentIndex - 1];

    _completedSteps.remove(currentStep.id);

    if (currentStep.id == 'class') {
      _classSelections.clear();
    }

    if (currentStep.id == 'background') {
      _isDuplicateBackgroundBonus = false;
    }

    final updatedCharacter = _resetStepData(
      _character,
      currentStep.id,
    ).copyWith(creationStepId: previousStep.id);

    final attributesChanged = _attributesHaveChanged(
      _character.attributes,
      updatedCharacter.attributes,
    );

    if (attributesChanged) {
      _notifyAttributeChanges(
        _character.attributes,
        updatedCharacter.attributes,
      );
    } else {
      _attributeAnimationController.reset();
    }

    setState(() {
      _character = updatedCharacter;
    });

    widget.onCharacterChanged(updatedCharacter);
  }

  Future<void> _executeRoll(
    DiceRoll roll, {
    int? attributeIndex,
    ValueChanged<DiceRollResult>? onCompleted,
  }) async {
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
        final updatedAttributes = List<CharacterAttribute>.of(
          _character.attributes,
        );
        final attribute = updatedAttributes[attributeIndex];

        updatedAttributes[attributeIndex] = attribute.copyWith(
          baseValue: result.attributeValue!,
        );

        final updatedCharacter = _character.copyWith(
          attributes: updatedAttributes,
        );

        _notifyAttributeChanges(_character.attributes, updatedAttributes);

        setState(() {
          _currentResult = result;
          _isRolling = false;
          _character = updatedCharacter;
        });

        widget.onCharacterChanged(updatedCharacter);
      } else {
        setState(() {
          _currentResult = result;
          _isRolling = false;
        });

        onCompleted?.call(result);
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

  Future<void> _rollStartingMoney() async {
    if (_isBusy || _character.money.totalCopperCoins > 0) return;

    await _executeRoll(
      const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
      onCompleted: (result) {
        final money = CharacterEquipmentService.createStartingMoney(
          result.total,
        );

        _updateCharacter(_character.copyWith(money: money));
      },
    );
  }

  Future<void> _rollBackgroundBonus() async {
    if (_isBusy || !CharacterBackgroundService.canAddRollBonus(_character)) {
      return;
    }

    final raceId = _character.info.race;
    final backgroundId = _character.info.backgroundId;

    await _executeRoll(
      const DiceRoll(type: DiceRollType.simple2d6roll, diceCount: 2),
      onCompleted: (result) {
        final entry = findCharacterRollBackgroundBonusEntry(
          raceId: raceId,
          backgroundId: backgroundId,
          diceSum: result.total,
        );

        if (entry == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No Background bonus for this roll.')),
          );
          return;
        }

        final bonus = entry.createBonus(result.diceResults);

        if (CharacterBackgroundService.isDuplicateRollBonus(
          _character,
          bonus,
        )) {
          setState(() {
            _isDuplicateBackgroundBonus = true;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Duplicate bonus. Roll again to get a different bonus.',
              ),
            ),
          );
          return;
        }

        _isDuplicateBackgroundBonus = false;

        _updateCharacter(
          CharacterBackgroundService.addRollBonus(_character, bonus),
        );
      },
    );
  }

  Future<void> _rollAttribute(int index) async {
    if (_isBusy) return;

    if (_character.attributes[index].baseValue != null) return;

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

      case 'gender':
        return GenderStep(
          selectedGender: _character.info.gender,
          onSelectGender: _selectGender,
        );

      case 'background':
        return BackgroundStep(
          selectedRace: _character.info.race,
          selectedGender: _character.info.gender,
          selectedBackgroundId: _character.info.backgroundId,
          selectedAttribute: _character.info.backgroundBonusAttribute,
          selectedFocus: _character.info.backgroundBonusFocus,
          selectedLanguages: _character.info.backgroundBonusLanguages,
          rollBackgroundBonuses: _character.rollBackgroundBonuses,
          isRollingBackgroundBonus: _isBusy,
          isDuplicateBackgroundBonus: _isDuplicateBackgroundBonus,
          onRollBackgroundBonus: _rollBackgroundBonus,
          onSelectBackground: _selectBackground,
          onSelectAttribute: _selectAttribute,
          onSelectFocus: _selectFocus,
          onSelectLanguages: _selectLanguages,
          selectedHomeCounty: _character.info.homeCounty,
          onSelectHomeCounty: _selectHomeCounty,
        );

      case 'class':
        return ClassStep(
          availableClasses: CharacterClassService.availableClassesFor(
            _character,
          ),
          selectedClass: _character.info.characterClassId,
          classSelection: _character.classSelection,
          onSelectClass: _selectClass,
          onClassSelectionChanged: _updateClassSelection,
        );

      case 'name-and-appearances':
        return NameAndAppearanceStep(
          info: _character.info,
          onChanged: (info) {
            _updateCharacter(_character.copyWith(info: info));
          },
        );

      case 'equipment':
        return EquipmentStep(
          character: _character,
          onChanged: _updateCharacter,
          onRollStartingMoney: _rollStartingMoney,
          isRolling: _isBusy,
        );

      case 'goals-and-relationships':
        return GoalsAndRelationshipsStep(
          info: _character.info,
          onChanged: (info) {
            _updateCharacter(_character.copyWith(info: info));
          },
        );

      default:
        return _PlaceholderStep(title: step.title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _navigation.getCurrentStep(_character.creationStepId);
    final canGoBack = _navigation.canGoPrevious(currentStep.id);
    final areRequiredFieldsCompleted = _areRequiredFieldsCompleted(
      currentStep.id,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CharacterCreationStepper(
          steps: _navigation.steps,
          currentStepId: currentStep.id,
          isStepCompleted: (stepId) => _completedSteps.contains(stepId),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 800;

              final rightColumn = Column(
                children: [
                  Expanded(child: _buildCurrentStep(currentStep)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Row(
                      children: [
                        if (canGoBack)
                          OutlinedButton(
                            onPressed: _isBusy ? null : _goBack,
                            child: const Text('BACK'),
                          ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: _isBusy || !areRequiredFieldsCompleted
                              ? null
                              : _goNext,
                          child: const Text('NEXT'),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 280, child: _buildAttributesPreview()),
                    const SizedBox(width: 16),
                    Expanded(child: rightColumn),
                  ],
                );
              }

              return Column(
                children: [
                  SizedBox(height: 220, child: _buildAttributesPreview()),
                  const Divider(),
                  Expanded(child: rightColumn),
                ],
              );
            },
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
