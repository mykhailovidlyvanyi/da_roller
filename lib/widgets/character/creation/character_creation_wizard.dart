// lib/widgets/character/creation/character_creation_wizard.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/character_class_service.dart';
import 'package:da_roller/services/character_creation_navigation.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/character_spell_service.dart';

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
import 'package:da_roller/widgets/character/creation/steps/grimoire_step.dart';
import 'package:da_roller/widgets/character/creation/steps/goals_and_relationships_step.dart';
import 'package:da_roller/widgets/character/creation/steps/name_and_appearance_step.dart';
import 'package:da_roller/widgets/character/creation/steps/race_step.dart';

import 'package:da_roller/widgets/dice/dice_roll_controller.dart';
import 'package:da_roller/widgets/dice/panel/dice_panel.dart';

import 'package:da_roller/data/background/character_roll_background_bonus_tables.dart';

import 'package:da_roller/models/character/home_county.dart';

class CharacterCreationWizard extends StatefulWidget {
  final Character character;
  final ValueChanged<Character> onCompleted;
  final ValueChanged<Character> onCharacterChanged;

  // Saves the current state as a draft. The Save as Draft button is hidden
  // when it is null.
  final VoidCallback? onSaveDraft;

  // Shows the Save as Draft button as Saved until the next change.
  final bool isDraftSaved;

  const CharacterCreationWizard({
    super.key,
    required this.character,
    required this.onCompleted,
    required this.onCharacterChanged,
    this.onSaveDraft,
    this.isDraftSaved = false,
  });

  @override
  State<CharacterCreationWizard> createState() =>
      _CharacterCreationWizardState();
}

class _CharacterCreationWizardState extends State<CharacterCreationWizard> {
  final Set<CharacterCreationStep> _completedSteps = {};
  final Map<String, CharacterClassSelection> _classSelections = {};

  final _dice = DiceRollController();

  final _attributeAnimationController = AttributeAnimationController();

  late Character _character;

  // The Grimoire step is shown only once a mage is selected.
  CharacterCreationNavigation get _navigation =>
      CharacterCreationNavigation.forCharacter(_character);

  int? _rollingAttributeIndex;

  bool get _isBusy => _dice.isRolling || _rollingAttributeIndex != null;

  bool _isDuplicateBackgroundBonus = false;

  @override
  void initState() {
    super.initState();

    _character = widget.character;

    // A continued draft has passed every step before the current one.
    final currentStep = _navigation.getCurrentStep(_character.creationStep);
    _completedSteps.addAll(
      _navigation.steps.takeWhile((step) => step != currentStep),
    );

    _dice.addListener(_onDiceChanged);

    final selectedClassId = _character.info.characterClassId;

    if (selectedClassId.isNotEmpty) {
      _classSelections[selectedClassId] = _character.classSelection;
    }
  }

  @override
  void dispose() {
    _dice
      ..removeListener(_onDiceChanged)
      ..dispose();
    _attributeAnimationController.dispose();
    super.dispose();
  }

  bool _areRequiredFieldsCompleted(CharacterCreationStep step) {
    switch (step) {
      case CharacterCreationStep.attributes:
        return _character.attributes.length == 8 &&
            _character.attributes.every(
              (attribute) => attribute.baseValue != null,
            );

      case CharacterCreationStep.race:
        return _character.info.race.isNotEmpty;

      case CharacterCreationStep.gender:
        return _character.info.gender.isNotEmpty;

      case CharacterCreationStep.background:
        return CharacterBackgroundService.isSelectionComplete(_character);

      case CharacterCreationStep.characterClass:
        return CharacterClassService.isStepComplete(_character);

      case CharacterCreationStep.grimoire:
        return CharacterSpellService.isStepComplete(_character);

      case CharacterCreationStep.nameAndAppearances:
        return _character.info.name.trim().isNotEmpty;

      case CharacterCreationStep.equipment:
        return CharacterEquipmentService.isStepComplete(_character);

      case CharacterCreationStep.goalsAndRelationships:
        return true;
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
    return !const ListEquality<CharacterAttribute>().equals(
      oldAttributes,
      newAttributes,
    );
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

  void _selectFocus(String focus) {
    _applyUpdate(CharacterBackgroundService.selectFocus(_character, focus));
  }

  void _selectCaste(String caste) {
    _applyUpdate(CharacterBackgroundService.selectCaste(_character, caste));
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

    // Each class rolls its own starting Health and Mana.
    final updatedCharacter = _character.copyWith(
      info: _character.info.copyWith(characterClassId: classId),
      classSelection: restoredSelection,
    );

    _updateCharacter(
      CharacterClassService.withoutStartingResources(
        CharacterClassService.withoutUnavailableOptions(
          CharacterClassService.withUpdatedWeaponProficiencies(
            updatedCharacter,
          ),
        ),
      ),
    );
  }

  // Handles class weapon group and power selections.
  void _addSpell(String spellId) {
    _applyUpdate(CharacterSpellService.addSpell(_character, spellId));
  }

  void _removeSpell(String spellId) {
    _updateCharacter(CharacterSpellService.removeSpell(_character, spellId));
  }

  void _updateClassSelection(CharacterClassSelection selection) {
    _updateCharacter(
      CharacterClassService.withoutUnavailableOptions(
        CharacterClassService.withUpdatedWeaponProficiencies(
          _character.copyWith(classSelection: selection),
        ),
      ),
    );
  }

  // Resets all data selected on the current creation step.
  Character _resetStepData(Character character, CharacterCreationStep step) {
    switch (step) {
      // The first step: there is no previous step to return to.
      case CharacterCreationStep.attributes:
        return character;

      case CharacterCreationStep.race:
        return character.copyWith(info: character.info.copyWith(race: ''));

      case CharacterCreationStep.gender:
        return character.copyWith(info: character.info.copyWith(gender: ''));

      case CharacterCreationStep.background:
        return CharacterBackgroundService.resetStep(character);

      case CharacterCreationStep.characterClass:
        return CharacterClassService.withoutStartingResources(
          CharacterClassService.withUpdatedWeaponProficiencies(
            character.copyWith(
              info: character.info.copyWith(characterClassId: ''),
              classSelection: CharacterClassSelection(),
            ),
          ),
        );

      case CharacterCreationStep.grimoire:
        return character.copyWith(spellIds: const []);

      case CharacterCreationStep.nameAndAppearances:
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

      case CharacterCreationStep.equipment:
        return character.copyWith(
          inventory: CharacterInventory(),
          equipment: const CharacterEquipment(),
          money: CharacterMoney(),
          clearStartingMoneyRoll: true,
          startingWeaponIds: const [],
        );

      case CharacterCreationStep.goalsAndRelationships:
        return character.copyWith(
          info: character.info.copyWith(goals: '', relationships: ''),
        );
    }
  }

  // Marks the current step as completed and moves to the next step.
  void _goNext() {
    final currentStep = _navigation.getCurrentStep(_character.creationStep);

    final isBusy = _isBusy;
    final areFieldsCompleted = _areRequiredFieldsCompleted(currentStep);

    if (isBusy || !areFieldsCompleted) return;

    final nextStep = _navigation.getNextStep(currentStep);

    _completedSteps.add(currentStep);

    if (nextStep == null) {
      final talents = CharacterTalentService.syncClassTalents(
        currentTalents: _character.talents,
        characterClassId: _character.info.characterClassId,
        classSelection: _character.classSelection,
      );

      var completedCharacter = _character.copyWith(
        status: CharacterStatus.completed,
        level: 1,
        clearCreationStep: true,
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

    if (currentStep == CharacterCreationStep.equipment) {
      updatedCharacter = CharacterEquipmentService.equipBestGear(
        updatedCharacter,
      );
    }

    if (nextStep == CharacterCreationStep.equipment) {
      updatedCharacter =
          CharacterEquipmentService.addMandatoryStartingEquipment(
            updatedCharacter,
          );
    }

    updatedCharacter = updatedCharacter.copyWith(creationStep: nextStep);

    _attributeAnimationController.reset();

    setState(() {
      _character = updatedCharacter;
    });

    widget.onCharacterChanged(updatedCharacter);
  }

  // Returns to the previous step and resets the current step's data.

  void _goBack() {
    if (_isBusy) return;

    final currentStep = _navigation.getCurrentStep(_character.creationStep);
    final previousStep = _navigation.getPreviousStep(currentStep);

    if (previousStep == null) return;

    _completedSteps.remove(currentStep);

    if (currentStep == CharacterCreationStep.characterClass) {
      _classSelections.clear();
    }

    if (currentStep == CharacterCreationStep.background) {
      _isDuplicateBackgroundBonus = false;
    }

    final updatedCharacter = _resetStepData(
      _character,
      currentStep,
    ).copyWith(creationStep: previousStep);

    if (_attributesHaveChanged(
      _character.attributes,
      updatedCharacter.attributes,
    )) {
      _attributeAnimationController.update(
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

  // Rebuilds the wizard when the dice start or stop rolling.
  void _onDiceChanged() {
    if (mounted) setState(() {});
  }

  // Rolls the dice and returns the result, or null when no result is
  // available (a roll in progress, an error, or the wizard was closed).
  Future<DiceRollResult?> _roll(DiceRoll roll) async {
    try {
      final result = await _dice.roll(roll);

      return mounted ? result : null;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToRollDice('$error'))),
        );
      }

      return null;
    }
  }

  Future<void> _rollStartingMoney() async {
    if (_isBusy || _character.startingMoneyRoll != null) return;

    final result = await _roll(
      const DiceRoll(type: DiceRollType.simple3d6roll, diceCount: 3),
    );

    if (result == null) return;

    final money = CharacterEquipmentService.createStartingMoney(result.total);

    _updateCharacter(
      _character.copyWith(money: money, startingMoneyRoll: result.total),
    );
  }

  Future<void> _rollStartingHealth() async {
    if (_isBusy || _character.health != null) return;

    final modifier = CharacterClassService.startingHealthModifier(_character);

    if (modifier == null) return;

    // The panel adds the class base value and Constitution to the die, so
    // its total is the starting Health.
    final result = await _roll(
      DiceRoll(
        type: DiceRollType.simple1d6roll,
        diceCount: CharacterHealth.diceCount,
        targetDieIndex: 0,
        modifier: modifier,
        modifierLabel: context.l10n.health,
      ),
    );

    if (result == null) return;

    _updateCharacter(
      CharacterClassService.withStartingHealthRoll(_character, result.diceSum),
    );
  }

  Future<void> _rollStartingMana() async {
    if (_isBusy || _character.mana != null) return;

    final modifier = CharacterClassService.startingManaModifier(_character);

    if (modifier == null) return;

    // The panel adds the class base value and Magic to the die, so its
    // total is the starting Mana.
    final result = await _roll(
      DiceRoll(
        type: DiceRollType.simple1d6roll,
        diceCount: CharacterMana.diceCount,
        targetDieIndex: 0,
        modifier: modifier,
        modifierLabel: context.l10n.mana,
      ),
    );

    if (result == null) return;

    _updateCharacter(
      CharacterClassService.withStartingManaRoll(_character, result.diceSum),
    );
  }

  Future<void> _rollBackgroundBonus() async {
    if (_isBusy || !CharacterBackgroundService.canAddRollBonus(_character)) {
      return;
    }

    final raceId = _character.info.race;
    final backgroundId = _character.info.backgroundId;

    final result = await _roll(
      const DiceRoll(type: DiceRollType.simple2d6roll, diceCount: 2),
    );

    if (result == null || !mounted) return;

    final entry = findCharacterRollBackgroundBonusEntry(
      raceId: raceId,
      backgroundId: backgroundId,
      diceSum: result.total,
    );

    if (entry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noBackgroundBonusForRoll)),
      );
      return;
    }

    final bonus = entry.createBonus(result.diceResults);

    if (CharacterBackgroundService.isDuplicateRollBonus(_character, bonus)) {
      // The background step tells the player to roll again.
      setState(() {
        _isDuplicateBackgroundBonus = true;
      });
      return;
    }

    _isDuplicateBackgroundBonus = false;

    _updateCharacter(
      CharacterBackgroundService.addRollBonus(_character, bonus),
    );
  }

  Future<void> _rollAttribute(int index) async {
    if (_isBusy) return;

    if (_character.attributes[index].baseValue != null) return;

    setState(() {
      _rollingAttributeIndex = index;
    });

    try {
      final result = await _roll(
        const DiceRoll(type: DiceRollType.attributeGeneration, diceCount: 3),
      );

      if (result == null) return;

      final updatedAttributes = List<CharacterAttribute>.of(
        _character.attributes,
      );

      updatedAttributes[index] = updatedAttributes[index].copyWith(
        baseValue: result.attributeValue!,
      );

      final updatedCharacter = _character.copyWith(
        attributes: updatedAttributes,
      );

      _notifyAttributeChanges(_character.attributes, updatedAttributes);

      setState(() {
        _character = updatedCharacter;
      });

      widget.onCharacterChanged(updatedCharacter);
    } finally {
      if (mounted) {
        setState(() {
          _rollingAttributeIndex = null;
        });
      }
    }
  }

  Future<void> _openSkinSelection() async {
    if (_isBusy) return;

    final skin = await SkinSelectionScreen.pick(context, _dice.skin);

    if (skin != null) _dice.changeSkin(skin);
  }

  Widget _buildCurrentStep(CharacterCreationStep step) {
    switch (step) {
      case CharacterCreationStep.attributes:
        return AttributesStep(
          character: _character,
          isRolling: _isBusy,
          rollingAttributeIndex: _rollingAttributeIndex,
          onRollAttribute: _rollAttribute,
        );

      case CharacterCreationStep.race:
        return RaceStep(
          selectedRace: _character.info.race,
          onSelectRace: _selectRace,
        );

      case CharacterCreationStep.gender:
        return GenderStep(
          selectedGender: _character.info.gender,
          onSelectGender: _selectGender,
        );

      case CharacterCreationStep.background:
        return BackgroundStep(
          selectedRace: _character.info.race,
          selectedGender: _character.info.gender,
          selectedBackgroundId: _character.info.backgroundId,
          selectedFocus: _character.info.backgroundBonusFocus,
          rollBackgroundBonuses: _character.rollBackgroundBonuses,
          isRollingBackgroundBonus: _isBusy,
          isDuplicateBackgroundBonus: _isDuplicateBackgroundBonus,
          onRollBackgroundBonus: _rollBackgroundBonus,
          onSelectBackground: _selectBackground,
          onSelectFocus: _selectFocus,
          selectedCaste: _character.info.backgroundCaste,
          onSelectCaste: _selectCaste,
          selectedHomeCounty: _character.info.homeCounty,
          onSelectHomeCounty: _selectHomeCounty,
        );

      case CharacterCreationStep.characterClass:
        return ClassStep(
          availableClasses: CharacterClassService.availableClassesFor(
            _character,
          ),
          selectedClass: _character.info.characterClassId,
          classSelection: _character.classSelection,
          availableOptionsOf: (power) =>
              CharacterClassService.availableOptions(_character, power),
          requiredOptionCountOf: (power) =>
              CharacterClassService.requiredOptionCount(_character, power),
          onSelectClass: _selectClass,
          onClassSelectionChanged: _updateClassSelection,
          health: _character.health,
          isRolling: _isBusy,
          onRollStartingHealth: _rollStartingHealth,
          mana: _character.mana,
          onRollStartingMana: _rollStartingMana,
        );

      case CharacterCreationStep.grimoire:
        return GrimoireStep(
          character: _character,
          onAddSpell: _addSpell,
          onRemoveSpell: _removeSpell,
        );

      case CharacterCreationStep.nameAndAppearances:
        return NameAndAppearanceStep(
          info: _character.info,
          onChanged: (info) {
            _updateCharacter(_character.copyWith(info: info));
          },
        );

      case CharacterCreationStep.equipment:
        return EquipmentStep(
          character: _character,
          onChanged: _updateCharacter,
          onRollStartingMoney: _rollStartingMoney,
          isRolling: _isBusy,
        );

      case CharacterCreationStep.goalsAndRelationships:
        return GoalsAndRelationshipsStep(
          info: _character.info,
          onChanged: (info) {
            _updateCharacter(_character.copyWith(info: info));
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _navigation.getCurrentStep(_character.creationStep);
    final canGoBack = _navigation.canGoPrevious(currentStep);
    final areRequiredFieldsCompleted = _areRequiredFieldsCompleted(currentStep);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CharacterCreationStepper(
          steps: _navigation.steps,
          currentStep: currentStep,
          isStepCompleted: _completedSteps.contains,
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
                            child: Text(context.l10n.back),
                          ),
                        const Spacer(),
                        if (widget.onSaveDraft != null) ...[
                          SaveDraftButton(
                            isSaved: widget.isDraftSaved,
                            onPressed: _isBusy ? null : widget.onSaveDraft,
                          ),
                          const SizedBox(width: 12),
                        ],
                        ElevatedButton(
                          onPressed: _isBusy || !areRequiredFieldsCompleted
                              ? null
                              : _goNext,
                          child: Text(context.l10n.next),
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
        DicePanel(controller: _dice, onOpenSkinSelection: _openSkinSelection),
      ],
    );
  }
}

// Save as Draft button. After a save it turns into a Saved label with a
// check mark until the next change.
class SaveDraftButton extends StatelessWidget {
  static const _savedColor = AppColors.success;
  static const _duration = Duration(milliseconds: 350);

  final bool isSaved;
  final VoidCallback? onPressed;

  const SaveDraftButton({super.key, required this.isSaved, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return OutlinedButton(
      // Nothing to save until the next change.
      onPressed: isSaved ? null : onPressed,
      style: isSaved
          ? OutlinedButton.styleFrom(
              disabledForegroundColor: _savedColor,
              side: const BorderSide(color: _savedColor),
            )
          : null,
      child: AnimatedSize(
        duration: _duration,
        curve: Curves.easeOutCubic,
        child: AnimatedSwitcher(
          duration: _duration,
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: isSaved
              ? Row(
                  key: const ValueKey('saved'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check, size: 18),
                    const SizedBox(width: 6),
                    Text(l10n.draftSaved),
                  ],
                )
              : Text(l10n.saveAsDraft, key: const ValueKey('save')),
        ),
      ),
    );
  }
}
