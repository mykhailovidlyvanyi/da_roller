// lib/widgets/character/creation/character_creation_wizard.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/focuses.dart';

import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_background.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_focus.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_set_skin.dart';

import 'package:da_roller/screens/skin_selection_screen.dart';

import 'package:da_roller/services/character_creation_navigation.dart';
import 'package:da_roller/services/character_equipment_service.dart';
import 'package:da_roller/services/dice_roll_service.dart';

import 'package:da_roller/data/weapon_groups.dart';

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

import 'package:da_roller/models/character/character_roll_background_bonus.dart';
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
  static const String _backgroundBonusKey = 'background';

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
        return _isBackgroundSelectionComplete();

      case 'class':
        return _getAvailableClasses(
              race: _character.info.race,
              gender: _character.info.gender,
              backgroundId: _character.info.backgroundId,
            ).contains(_character.info.characterClassId) &&
            _isClassSelectionComplete();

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

  // Collects weapon proficiencies granted by all character creation sources.
  List<WeaponGroup> _getWeaponProficiencies(Character character) {
    final proficiencies = <WeaponGroup>{};

    final selectedClassId = character.info.characterClassId;

    final availableClasses = _getAvailableClasses(
      race: character.info.race,
      gender: character.info.gender,
      backgroundId: character.info.backgroundId,
    );

    if (availableClasses.contains(selectedClassId)) {
      for (final characterClass in characterClassData) {
        if (characterClass.id != selectedClassId) continue;

        // Weapon proficiencies granted automatically by the class.
        proficiencies.addAll(characterClass.weaponGroups);

        // Additional weapon groups selected for the class.
        final selection = characterClass.additionalWeaponGroupSelection;

        if (selection != null) {
          proficiencies.addAll(
            character.classSelection.additionalWeaponGroups.where(
              selection.options.contains,
            ),
          );
        }

        break;
      }
    }

    // Weapon proficiencies granted by Background rolls.
    for (final bonus in character.rollBackgroundBonuses) {
      if (bonus.type == CharacterRollBackgroundBonusType.weaponProficiency) {
        proficiencies.add(bonus.weaponGroup!);
      }
    }

    // TODO: Add weapon proficiencies granted by other sources:
    // race, background, talents, abilities, etc.

    return proficiencies.toList();
  }

  // Recalculates the final weapon proficiency list.
  Character _withUpdatedWeaponProficiencies(Character character) {
    return character.copyWith(
      weaponProficiencies: _getWeaponProficiencies(character),
    );
  }

  // Removes effects granted by Background roll bonuses.
  List<CharacterAttribute> _removeRollBackgroundBonusEffects(
    List<CharacterAttribute> attributes,
  ) {
    return attributes.map((attribute) {
      final bonuses = Map<String, int>.of(attribute.bonuses)
        ..remove('background_roll_1')
        ..remove('background_roll_2');

      final focuses = attribute.focuses.where((focus) {
        return focus.source.type != CharacterFocusSourceType.background ||
            !focus.source.id.startsWith('background_roll_');
      }).toList();

      return attribute.copyWith(bonuses: bonuses, focuses: focuses);
    }).toList();
  }

  // Applies one accepted Background roll bonus.
  List<CharacterAttribute> _applyRollBackgroundBonus(
    List<CharacterAttribute> attributes,
    CharacterRollBackgroundBonus bonus, {
    required int bonusIndex,
  }) {
    final bonusKey = 'background_roll_$bonusIndex';

    switch (bonus.type) {
      case CharacterRollBackgroundBonusType.attribute:
        return attributes.map((attribute) {
          if (attribute.name.toUpperCase() != bonus.attribute!.toUpperCase()) {
            return attribute;
          }

          return attribute.copyWith(
            bonuses: {...attribute.bonuses, bonusKey: bonus.attributeBonus!},
          );
        }).toList();

      case CharacterRollBackgroundBonusType.focus:
        final selectedFocus = _findFocusById(bonus.focusId!);

        final alreadyAssigned = attributes.any(
          (attribute) => attribute.focuses.any(
            (assignment) => assignment.focusId == bonus.focusId,
          ),
        );

        if (alreadyAssigned) return attributes;

        return attributes.map((attribute) {
          if (attribute.name.toLowerCase() !=
              selectedFocus.attribute.toLowerCase()) {
            return attribute;
          }

          return attribute.copyWith(
            focuses: [
              ...attribute.focuses,
              CharacterFocusAssignment(
                focusId: bonus.focusId!,
                source: CharacterFocusSource(
                  type: CharacterFocusSourceType.background,
                  id: bonusKey,
                ),
              ),
            ],
          );
        }).toList();

      case CharacterRollBackgroundBonusType.language:
        // Language is stored in CharacterRollBackgroundBonus.
        // Language integration will be handled separately.
        return attributes;

      case CharacterRollBackgroundBonusType.weaponProficiency:
        return attributes;
    }
  }

  // Finds a Background using its stable ID.
  CharacterBackground? _findBackgroundById(String id) {
    if (id.isEmpty) return null;

    for (final background in backgrounds) {
      if (background.id == id) {
        return background;
      }
    }

    return null;
  }

  CharacterBackground? _getSelectedBackground() {
    final background = _findBackgroundById(_character.info.backgroundId);

    if (background == null ||
        !background.isAvailableForRace(_character.info.race) ||
        !background.isAvailableForGender(_character.info.gender)) {
      return null;
    }

    return background;
  }

  List<HomeCounty> _getAvailableHomeCounties(CharacterBackground background) {
    return background.getAvailableHomeCountiesForRace(_character.info.race);
  }

  // Checks whether the selected Background benefits are complete.
  bool _isBackgroundSelectionComplete() {
    final background = _getSelectedBackground();

    if (background == null) return false;

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(_character.info.race);

    final availableHomeCounties = _getAvailableHomeCounties(background);
    final selectedHomeCounty = _character.info.homeCounty;

    final isHomeCountyValid = availableHomeCounties.isEmpty
        ? selectedHomeCounty == null
        : availableHomeCounties.contains(selectedHomeCounty);

    final availableFocuses = _getAvailableFocusIds(
      focusIds: background.getBackgroundBonusFocusChooseOneForRace(
        _character.info.race,
      ),
      race: _character.info.race,
    );

    final availableLanguages = background
        .getBackgroundBonusLanguageChooseAllForRace(_character.info.race);

    final backgroundBonusAttribute = _character.info.backgroundBonusAttribute;
    final backgroundBonusFocus = _character.info.backgroundBonusFocus;
    final backgroundBonusLanguages = _character.info.backgroundBonusLanguages;

    final isAttributeValid = availableAttributes.isEmpty
        ? backgroundBonusAttribute.isEmpty
        : availableAttributes.contains(backgroundBonusAttribute);

    final isFocusValid = availableFocuses.isEmpty
        ? backgroundBonusFocus.isEmpty
        : availableFocuses.contains(backgroundBonusFocus);

    final availableLanguageIds = availableLanguages
        .map((language) => language.languageId)
        .toSet();

    final isLanguagesValid =
        backgroundBonusLanguages.length == availableLanguageIds.length &&
        backgroundBonusLanguages.toSet().containsAll(availableLanguageIds);

    return isHomeCountyValid &&
        isAttributeValid &&
        isFocusValid &&
        isLanguagesValid &&
        _character.rollBackgroundBonuses.length == 2;
  }

  // Checks whether all required class selections have been completed.
  bool _isClassSelectionComplete() {
    final selectedClassId = _character.info.characterClassId;

    if (selectedClassId.isEmpty) return false;

    CharacterClass? classData;

    for (final characterClass in characterClassData) {
      if (characterClass.id == selectedClassId) {
        classData = characterClass;
        break;
      }
    }

    if (classData == null) return false;

    final weaponSelection = classData.additionalWeaponGroupSelection;

    if (weaponSelection != null) {
      final selectedGroups = _character.classSelection.additionalWeaponGroups;

      if (selectedGroups.length != weaponSelection.selectionCount ||
          selectedGroups.toSet().length != selectedGroups.length ||
          !selectedGroups.every(weaponSelection.options.contains)) {
        return false;
      }
    }

    for (final power in classData.powers) {
      if (power.selectionOptions.isEmpty) continue;

      final selectedOptions = _character.classSelection.selectionsFor(
        power.name,
      );

      if (selectedOptions.length != power.selectionCount ||
          selectedOptions.toSet().length != selectedOptions.length ||
          !selectedOptions.every(power.selectionOptions.contains)) {
        return false;
      }
    }

    return true;
  }

  // Returns classes available for the selected race, gender, and background.
  List<String> _getAvailableClasses({
    required String race,
    required String gender,
    required String backgroundId,
  }) {
    final background = _findBackgroundById(backgroundId);

    if (background == null ||
        !background.isAvailableForRace(race) ||
        !background.isAvailableForGender(gender)) {
      return characterClasses;
    }

    final backgroundClasses = background.getBackgroundClassChooseOneForRace(
      race,
    );

    return backgroundClasses.isEmpty ? characterClasses : backgroundClasses;
  }

  CharacterFocus _findFocusById(String id) {
    return focuses.firstWhere(
      (focus) => focus.id == id,
      orElse: () => throw StateError('Unknown Focus ID: $id'),
    );
  }

  // Removes the Background bonus without affecting other bonuses.
  List<CharacterAttribute> _removeBackgroundAttributeBonus(
    List<CharacterAttribute> attributes,
  ) {
    return attributes.map((attribute) {
      final bonuses = Map<String, int>.of(attribute.bonuses);
      bonuses.remove(_backgroundBonusKey);

      return attribute.copyWith(bonuses: bonuses);
    }).toList();
  }

  // Removes Focus assignments granted by a Background.
  List<CharacterAttribute> _removeBackgroundFocusAssignments(
    List<CharacterAttribute> attributes,
  ) {
    final backgroundIds = backgrounds
        .map((background) => background.id)
        .toSet();

    return attributes.map((attribute) {
      return attribute.copyWith(
        focuses: attribute.focuses.where((focus) {
          return focus.source.type != CharacterFocusSourceType.background ||
              !backgroundIds.contains(focus.source.id);
        }).toList(),
      );
    }).toList();
  }

  // Applies the selected Background Focus to its corresponding attribute.
  List<CharacterAttribute> _applyBackgroundFocus(
    List<CharacterAttribute> attributes, {
    required String focusId,
    required String backgroundId,
  }) {
    final updatedAttributes = _removeBackgroundFocusAssignments(attributes);

    if (focusId.isEmpty) return updatedAttributes;

    final selectedFocus = _findFocusById(focusId);

    // Do not create a duplicate if the Focus is already assigned
    // through another source.
    final alreadyAssigned = updatedAttributes.any(
      (attribute) =>
          attribute.focuses.any((assignment) => assignment.focusId == focusId),
    );

    if (alreadyAssigned) return updatedAttributes;

    return updatedAttributes.map((attribute) {
      if (attribute.name.toLowerCase() !=
          selectedFocus.attribute.toLowerCase()) {
        return attribute;
      }

      return attribute.copyWith(
        focuses: [
          ...attribute.focuses,
          CharacterFocusAssignment(
            focusId: selectedFocus.id,
            source: CharacterFocusSource(
              type: CharacterFocusSourceType.background,
              id: backgroundId,
            ),
          ),
        ],
      );
    }).toList();
  }

  // Parses an attribute benefit, e.g. "Constitution +1".
  ({String attributeName, int bonus})? _parseBackgroundAttributeBonus(
    String benefit,
  ) {
    final match = RegExp(r'^(.+?)\s*([+-]\d+)$').firstMatch(benefit.trim());

    if (match == null) return null;

    final attributeName = match.group(1)?.trim();
    final bonus = int.tryParse(match.group(2) ?? '');

    if (attributeName == null ||
        attributeName.isEmpty ||
        bonus == null ||
        bonus == 0) {
      return null;
    }

    return (attributeName: attributeName.toUpperCase(), bonus: bonus);
  }

  // Applies the selected Background bonus to the corresponding attribute.
  List<CharacterAttribute> _applyBackgroundAttributeBonus(
    List<CharacterAttribute> attributes,
    String benefit,
  ) {
    final updatedAttributes = _removeBackgroundAttributeBonus(attributes);
    final parsedBonus = _parseBackgroundAttributeBonus(benefit);

    if (parsedBonus == null) return updatedAttributes;

    return updatedAttributes.map((attribute) {
      if (attribute.name.toUpperCase() != parsedBonus.attributeName) {
        return attribute;
      }

      return attribute.copyWith(
        bonuses: {...attribute.bonuses, _backgroundBonusKey: parsedBonus.bonus},
      );
    }).toList();
  }

  // Returns Focus IDs available during character creation.
  List<String> _getAvailableFocusIds({
    required List<String> focusIds,
    required String race,
  }) {
    return focusIds.where((id) {
      final focus = _findFocusById(id);

      return focus.isAvailableFor(
        race: race,
        isGreyWarden: false,
        isTranquil: false,
      );
    }).toList();
  }

  // Updates race or gender and validates the selected background and class.
  void _updateRaceOrGender({String? race, String? gender}) {
    final updatedRace = race ?? _character.info.race;
    final updatedGender = gender ?? _character.info.gender;

    final raceChanged = updatedRace != _character.info.race;

    final currentBackground = _findBackgroundById(_character.info.backgroundId);

    final isBackgroundAvailable =
        currentBackground != null &&
        currentBackground.isAvailableForRace(updatedRace) &&
        currentBackground.isAvailableForGender(updatedGender);

    if (!isBackgroundAvailable) {
      final validClass =
          characterClasses.contains(_character.info.characterClassId)
          ? _character.info.characterClassId
          : '';

      final attributesWithoutBackgroundBenefits =
          _removeRollBackgroundBonusEffects(
            _removeBackgroundFocusAssignments(
              _removeBackgroundAttributeBonus(_character.attributes),
            ),
          );

      var updatedCharacter = _character.copyWith(
        attributes: attributesWithoutBackgroundBenefits,
        rollBackgroundBonuses: [],
        info: _character.info.copyWith(
          race: updatedRace,
          gender: updatedGender,
          backgroundId: '',
          additionalBenefit: '',
          characterClassId: validClass,
          backgroundBonusAttribute: '',
          backgroundBonusFocus: '',
          backgroundBonusLanguages: [],
          clearHomeCounty: true,
        ),
        classSelection: validClass.isEmpty
            ? CharacterClassSelection()
            : _character.classSelection,
      );

      updatedCharacter = _withUpdatedWeaponProficiencies(updatedCharacter);

      _isDuplicateBackgroundBonus = false;
      _updateCharacter(updatedCharacter);
      return;
    }

    final background = currentBackground;

    final availableHomeCounties = background.getAvailableHomeCountiesForRace(
      updatedRace,
    );

    final currentHomeCounty = _character.info.homeCounty;

    final homeCounty = availableHomeCounties.contains(currentHomeCounty)
        ? currentHomeCounty
        : availableHomeCounties.length == 1
        ? availableHomeCounties.first
        : null;

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(updatedRace);

    final availableFocuses = _getAvailableFocusIds(
      focusIds: background.getBackgroundBonusFocusChooseOneForRace(updatedRace),
      race: updatedRace,
    );

    final availableClasses = _getAvailableClasses(
      race: updatedRace,
      gender: updatedGender,
      backgroundId: background.id,
    );

    final availableLanguages = background
        .getBackgroundBonusLanguageChooseAllForRace(updatedRace);

    final selectedAttribute = _character.info.backgroundBonusAttribute;
    final selectedFocus = _character.info.backgroundBonusFocus;
    final selectedClass = _character.info.characterClassId;

    final backgroundBonusAttribute =
        availableAttributes.contains(selectedAttribute)
        ? selectedAttribute
        : availableAttributes.isEmpty
        ? ''
        : availableAttributes.first;

    final validFocus = availableFocuses.contains(selectedFocus)
        ? selectedFocus
        : '';

    final validClass = availableClasses.contains(selectedClass)
        ? selectedClass
        : '';

    final backgroundBonusLanguages = availableLanguages
        .map((language) => language.languageId)
        .toList();

    final attributesWithoutOldBonus = _removeBackgroundFocusAssignments(
      _removeBackgroundAttributeBonus(_character.attributes),
    );

    final attributesWithBonus = backgroundBonusAttribute.isEmpty
        ? attributesWithoutOldBonus
        : _applyBackgroundAttributeBonus(
            attributesWithoutOldBonus,
            backgroundBonusAttribute,
          );

    final attributesWithBackgroundBenefits = _applyBackgroundFocus(
      attributesWithBonus,
      focusId: validFocus,
      backgroundId: background.id,
    );

    // Random bonuses depend on both Race and Background.
    // A Race change invalidates both previous rolls.
    final updatedAttributes = raceChanged
        ? _removeRollBackgroundBonusEffects(attributesWithBackgroundBenefits)
        : attributesWithBackgroundBenefits;

    var updatedCharacter = _character.copyWith(
      attributes: updatedAttributes,
      rollBackgroundBonuses: raceChanged
          ? []
          : _character.rollBackgroundBonuses,
      info: _character.info.copyWith(
        race: updatedRace,
        gender: updatedGender,
        backgroundId: background.id,
        homeCounty: homeCounty,
        clearHomeCounty: homeCounty == null,
        backgroundBonusAttribute: backgroundBonusAttribute,
        backgroundBonusFocus: validFocus,
        characterClassId: validClass,
        backgroundBonusLanguages: backgroundBonusLanguages,
      ),
      classSelection: validClass.isEmpty
          ? CharacterClassSelection()
          : _character.classSelection,
    );

    updatedCharacter = _withUpdatedWeaponProficiencies(updatedCharacter);

    if (raceChanged) {
      _isDuplicateBackgroundBonus = false;
    }

    _updateCharacter(updatedCharacter);
  }

  // Handles race selection and validates the current background.
  void _selectRace(String race) {
    if (race == _character.info.race) return;

    _updateRaceOrGender(race: race);
  }

  // Handles gender selection and validates the current background.
  void _selectGender(String gender) {
    if (gender == _character.info.gender) return;

    _updateRaceOrGender(gender: gender);
  }

  // Handles Background selection using its stable ID.
  void _selectBackground(String backgroundId) {
    if (backgroundId == _character.info.backgroundId) return;

    final background = _findBackgroundById(backgroundId);

    if (background == null ||
        !background.isAvailableForRace(_character.info.race) ||
        !background.isAvailableForGender(_character.info.gender)) {
      return;
    }

    final availableHomeCounties = background.getAvailableHomeCountiesForRace(
      _character.info.race,
    );

    final homeCounty = availableHomeCounties.length == 1
        ? availableHomeCounties.first
        : null;

    final availableClasses = _getAvailableClasses(
      race: _character.info.race,
      gender: _character.info.gender,
      backgroundId: background.id,
    );

    final selectedClass =
        availableClasses.contains(_character.info.characterClassId)
        ? _character.info.characterClassId
        : '';

    final classSelection = selectedClass == _character.info.characterClassId
        ? _character.classSelection
        : CharacterClassSelection();

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(_character.info.race);

    final backgroundBonusAttribute = availableAttributes.isEmpty
        ? ''
        : availableAttributes.first;

    final availableFocuses = _getAvailableFocusIds(
      focusIds: background.getBackgroundBonusFocusChooseOneForRace(
        _character.info.race,
      ),
      race: _character.info.race,
    );

    final backgroundBonusFocus =
        availableFocuses.contains(_character.info.backgroundBonusFocus)
        ? _character.info.backgroundBonusFocus
        : '';

    final backgroundBonusLanguages = background
        .getBackgroundBonusLanguageChooseAllForRace(_character.info.race);

    // Remove benefits belonging to the previously selected Background.
    // This also clears all previous random Background roll effects.
    final attributesWithoutOldBenefits = _removeRollBackgroundBonusEffects(
      _removeBackgroundFocusAssignments(
        _removeBackgroundAttributeBonus(_character.attributes),
      ),
    );

    final attributesWithBonus = backgroundBonusAttribute.isEmpty
        ? attributesWithoutOldBenefits
        : _applyBackgroundAttributeBonus(
            attributesWithoutOldBenefits,
            backgroundBonusAttribute,
          );

    final updatedAttributes = _applyBackgroundFocus(
      attributesWithBonus,
      focusId: backgroundBonusFocus,
      backgroundId: background.id,
    );

    var updatedCharacter = _character.copyWith(
      attributes: updatedAttributes,
      rollBackgroundBonuses: [],
      info: _character.info.copyWith(
        backgroundId: background.id,
        homeCounty: homeCounty,
        clearHomeCounty: homeCounty == null,
        additionalBenefit: '',
        backgroundBonusAttribute: backgroundBonusAttribute,
        backgroundBonusFocus: backgroundBonusFocus,
        characterClassId: selectedClass,
        backgroundBonusLanguages: backgroundBonusLanguages
            .map((language) => language.languageId)
            .toList(),
      ),
      classSelection: classSelection,
    );

    updatedCharacter = _withUpdatedWeaponProficiencies(updatedCharacter);

    _isDuplicateBackgroundBonus = false;
    _updateCharacter(updatedCharacter);
  }

  // Handles Home County selection.
  void _selectHomeCounty(HomeCounty? homeCounty) {
    final background = _getSelectedBackground();

    if (background == null) return;

    final availableHomeCounties = _getAvailableHomeCounties(background);

    if (homeCounty != null && !availableHomeCounties.contains(homeCounty)) {
      return;
    }

    _updateCharacter(
      _character.copyWith(
        info: _character.info.copyWith(
          homeCounty: homeCounty,
          clearHomeCounty: homeCounty == null,
        ),
      ),
    );
  }

  // Keeps the Background Attribute automatically selected.
  void _selectAttribute(String attribute) {
    final background = _getSelectedBackground();

    if (background == null) return;

    final availableAttributes = background
        .getBackgroundBonusAttributeChooseOneForRace(_character.info.race);

    final backgroundBonusAttribute = availableAttributes.isEmpty
        ? ''
        : availableAttributes.first;

    final updatedAttributes = backgroundBonusAttribute.isEmpty
        ? _removeBackgroundAttributeBonus(_character.attributes)
        : _applyBackgroundAttributeBonus(
            _character.attributes,
            backgroundBonusAttribute,
          );

    _updateCharacter(
      _character.copyWith(
        attributes: updatedAttributes,
        info: _character.info.copyWith(
          backgroundBonusAttribute: backgroundBonusAttribute,
        ),
      ),
    );
  }

  // Handles Background Focus selection.
  void _selectFocus(String focus) {
    final background = _getSelectedBackground();

    if (background == null) return;

    final availableFocuses = _getAvailableFocusIds(
      focusIds: background.getBackgroundBonusFocusChooseOneForRace(
        _character.info.race,
      ),
      race: _character.info.race,
    );

    if (focus.isNotEmpty && !availableFocuses.contains(focus)) return;

    final updatedAttributes = _applyBackgroundFocus(
      _character.attributes,
      focusId: focus,
      backgroundId: background.id,
    );

    _updateCharacter(
      _character.copyWith(
        attributes: updatedAttributes,
        info: _character.info.copyWith(backgroundBonusFocus: focus),
      ),
    );
  }

  // Handles Class selection.
  // Handles Class selection.
  void _selectClass(String classId) {
    final availableClasses = _getAvailableClasses(
      race: _character.info.race,
      gender: _character.info.gender,
      backgroundId: _character.info.backgroundId,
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

    _updateCharacter(_withUpdatedWeaponProficiencies(updatedCharacter));
  }

  // Handles class weapon group and power selections.
  void _updateClassSelection(CharacterClassSelection selection) {
    final currentClassId = _character.info.characterClassId;

    if (currentClassId.isNotEmpty) {
      _classSelections[currentClassId] = selection;
    }

    final updatedCharacter = _character.copyWith(classSelection: selection);

    _updateCharacter(_withUpdatedWeaponProficiencies(updatedCharacter));
  }

  // Keeps all Background Languages automatically selected.
  void _selectLanguages(List<String> languages) {
    final background = _getSelectedBackground();

    if (background == null) return;

    final backgroundBonusLanguages = background
        .getBackgroundBonusLanguageChooseAllForRace(_character.info.race)
        .map((language) => language.languageId)
        .toList();

    _updateCharacter(
      _character.copyWith(
        info: _character.info.copyWith(
          backgroundBonusLanguages: backgroundBonusLanguages,
        ),
      ),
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
        return _withUpdatedWeaponProficiencies(
          character.copyWith(
            attributes: _removeRollBackgroundBonusEffects(
              _removeBackgroundFocusAssignments(
                _removeBackgroundAttributeBonus(character.attributes),
              ),
            ),
            rollBackgroundBonuses: [],
            info: character.info.copyWith(
              backgroundId: '',
              clearHomeCounty: true,
              additionalBenefit: '',
              backgroundBonusAttribute: '',
              backgroundBonusFocus: '',
              backgroundBonusLanguages: [],
            ),
          ),
        );

      case 'class':
        return _withUpdatedWeaponProficiencies(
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

      final background = _getSelectedBackground();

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
    if (_isBusy || _character.rollBackgroundBonuses.length >= 2) return;

    final raceId = _character.info.race;
    final backgroundId = _character.info.backgroundId;

    if (raceId.isEmpty || backgroundId.isEmpty) return;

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
        final currentBonuses = _character.rollBackgroundBonuses;

        final isDuplicate = currentBonuses.any(
          (existing) => existing.hasSameBonusAs(bonus),
        );

        if (isDuplicate) {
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

        final bonusIndex = currentBonuses.length + 1;

        final updatedAttributes = _applyRollBackgroundBonus(
          _character.attributes,
          bonus,
          bonusIndex: bonusIndex,
        );

        final updatedBonuses = [...currentBonuses, bonus];

        var updatedCharacter = _character.copyWith(
          attributes: updatedAttributes,
          rollBackgroundBonuses: updatedBonuses,
        );

        updatedCharacter = _withUpdatedWeaponProficiencies(updatedCharacter);

        setState(() {
          _isDuplicateBackgroundBonus = false;
        });

        _updateCharacter(updatedCharacter);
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
          availableClasses: _getAvailableClasses(
            race: _character.info.race,
            gender: _character.info.gender,
            backgroundId: _character.info.backgroundId,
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
