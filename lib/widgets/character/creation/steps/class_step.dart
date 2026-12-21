//lib/widgets/character/creation/steps/class_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/class_power.dart';

import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_description_translations.dart';

import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/services/character_class_service.dart';
import 'package:da_roller/services/talents/talent_language_service.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_blocks.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_option_list.dart';
import 'package:da_roller/widgets/character/common/talent_chips.dart';
import 'package:da_roller/widgets/character/common/talent_language_picker.dart';
import 'package:da_roller/widgets/character/common/weapon_group_chips.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';
import 'package:da_roller/widgets/dice/dice_roll_button.dart';

class ClassStep extends StatelessWidget {
  final List<String> availableClasses;
  final String selectedClass;
  final CharacterClassSelection classSelection;

  // The character the requirements of the talents are checked for.
  final Character character;

  // The options of a power the character may take, the others are shown
  // disabled, and how many of them have to be taken.
  final List<String> Function(ClassPower power) availableOptionsOf;
  final int Function(ClassPower power) requiredOptionCountOf;

  // How many languages the chosen talent gives, 0 without such a talent,
  // and the languages the character knows without it.
  final int requiredLanguageCount;
  final Set<String> knownLanguages;

  final ValueChanged<String> onSelectClass;
  final ValueChanged<CharacterClassSelection> onClassSelectionChanged;

  // Starting Health with its parts, or null before the roll.
  final CharacterHealth? health;
  // True while any roll is in progress; the roll button is disabled.
  final bool isRolling;
  final VoidCallback onRollStartingHealth;

  // Starting Mana with its parts, or null before the roll and for classes
  // without Mana.
  final CharacterMana? mana;
  final VoidCallback onRollStartingMana;

  const ClassStep({
    super.key,
    required this.availableClasses,
    required this.selectedClass,
    required this.classSelection,
    required this.character,
    required this.availableOptionsOf,
    required this.requiredOptionCountOf,
    this.requiredLanguageCount = 0,
    this.knownLanguages = const {},
    required this.onSelectClass,
    required this.onClassSelectionChanged,
    required this.health,
    required this.isRolling,
    required this.onRollStartingHealth,
    required this.mana,
    required this.onRollStartingMana,
  });

  CharacterClass? get _currentClass {
    for (final characterClass in characterClassData) {
      if (characterClass.id == selectedClass &&
          availableClasses.contains(characterClass.id)) {
        return characterClass;
      }
    }

    return null;
  }

  void _toggleWeaponGroup(CharacterClass characterClass, WeaponGroup group) {
    final selection = characterClass.additionalWeaponGroupSelection;

    if (selection == null || !selection.options.contains(group)) return;

    final updatedGroups = List<WeaponGroup>.of(
      classSelection.additionalWeaponGroups,
    );

    if (updatedGroups.contains(group)) {
      updatedGroups.remove(group);
    } else {
      if (updatedGroups.length >= selection.selectionCount) {
        updatedGroups.removeAt(0);
      }

      updatedGroups.add(group);
    }

    onClassSelectionChanged(
      classSelection.copyWith(additionalWeaponGroups: updatedGroups),
    );
  }

  void _togglePowerOption(ClassPower power, String option) {
    final requiredCount = requiredOptionCountOf(power);

    if (!availableOptionsOf(power).contains(option) || requiredCount <= 0) {
      return;
    }

    final selectedOptions = List<String>.of(
      classSelection.selectionsFor(power.id),
    );

    if (selectedOptions.contains(option)) {
      selectedOptions.remove(option);
    } else {
      if (selectedOptions.length >= requiredCount) {
        selectedOptions.removeAt(0);
      }

      selectedOptions.add(option);
    }

    final updatedSelections = Map<String, List<String>>.of(
      classSelection.powerSelections,
    );

    if (selectedOptions.isEmpty) {
      updatedSelections.remove(power.id);
    } else {
      updatedSelections[power.id] = selectedOptions;
    }

    onClassSelectionChanged(
      classSelection.copyWith(powerSelections: updatedSelections),
    );
  }

  void _selectLanguages(List<String> languageIds) {
    onClassSelectionChanged(
      classSelection.copyWith(
        powerSelections: {
          ...classSelection.powerSelections,
          CharacterClassService.talentLanguagesKey: languageIds,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentClass = _currentClass;
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;

    return CreationListDetailsLayout(
      list: CreationOptionList(
        options: availableClasses
            .map(
              (classId) => CreationOption(
                id: classId,
                label: getCharacterClassName(classId, languageCode),
              ),
            )
            .toList(),
        selectedId: selectedClass,
        onSelect: onSelectClass,
        emptyMessage: l10n.noClassesAvailable,
      ),
      details: currentClass == null
          ? CreationSelectionPlaceholder(
              icon: Icons.shield_outlined,
              title: l10n.chooseClass,
              message: l10n.chooseClassMessage,
            )
          : _buildClassDetails(currentClass, languageCode, l10n),
    );
  }

  Widget _buildClassDetails(
    CharacterClass characterClass,
    String languageCode,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CreationDetailsTitle(
          getCharacterClassName(characterClass.id, languageCode),
        ),
        const SizedBox(height: 16),

        CreationSectionTitle(l10n.sectionDescription),
        const SizedBox(height: 8),
        Text(getCharacterClassDescription(characterClass.id, languageCode)),

        const SizedBox(height: 24),
        CreationSectionTitle(l10n.attributes),
        const SizedBox(height: 12),
        _buildAttributeSection(
          languageCode: languageCode,
          title: l10n.primaryAttributes,
          attributes: characterClass.primaryAttributes,
        ),
        _buildAttributeSection(
          languageCode: languageCode,
          title: l10n.secondaryAttributes,
          attributes: characterClass.secondaryAttributes,
        ),

        const SizedBox(height: 8),
        CreationSectionTitle(l10n.startingResources),
        const SizedBox(height: 12),
        _buildStartingResources(characterClass, languageCode, l10n),

        const SizedBox(height: 24),
        CreationSectionTitle(l10n.weaponGroups),
        const SizedBox(height: 8),
        _buildWeaponGroups(characterClass, l10n),

        const SizedBox(height: 24),
        CreationSectionTitle(l10n.classPowersLevel1),
        const SizedBox(height: 12),
        ...characterClass
            .powersAt(1)
            .map((power) => _buildPowerCard(power, languageCode, l10n)),
      ],
    );
  }

  Widget _buildAttributeSection({
    required String languageCode,
    required String title,
    required List<String> attributes,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: attributes.map((attribute) {
              return Chip(
                label: Text(getAttributeName(attribute, languageCode)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  static const String _healthDiceLabel =
      '${CharacterHealth.diceCount}d${CharacterHealth.diceSides}';

  static const String _manaDiceLabel =
      '${CharacterMana.diceCount}d${CharacterMana.diceSides}';

  // The starting Health formula, for example '25 + Constitution + 1d6'.
  // Once rolled, it shows the kept parts: '25 + Constitution (2) + 1d6 (4)'.
  String _startingHealthFormula(
    int baseHealth,
    CharacterHealth? health,
    String languageCode,
  ) {
    final attribute = getAttributeName(
      CharacterHealth.attributeName,
      languageCode,
    );

    if (health == null) {
      return '$baseHealth + $attribute + $_healthDiceLabel';
    }

    final level = health.startingLevel;

    return '${health.baseHealth} + $attribute (${level.constitution}) + '
        '$_healthDiceLabel (${level.roll})';
  }

  // The starting Mana formula, for example '10 + Magic + 1d6'.
  // Once rolled, it shows the kept parts: '10 + Magic (3) + 1d6 (5)'.
  String _startingManaFormula(
    int baseMana,
    CharacterMana? mana,
    String languageCode,
  ) {
    final attribute = getAttributeName(
      CharacterMana.attributeName,
      languageCode,
    );

    if (mana == null) {
      return '$baseMana + $attribute + $_manaDiceLabel';
    }

    final level = mana.startingLevel;

    return '${mana.baseMana} + $attribute (${level.magic}) + '
        '$_manaDiceLabel (${level.roll})';
  }

  // Health and Mana blocks side by side. Without Mana, Health takes the
  // whole row. On narrow screens Mana goes below Health.
  Widget _buildStartingResources(
    CharacterClass characterClass,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final baseMana = characterClass.baseMana;

    return CreationBlockPair(
      first: _buildHealthRow(characterClass.baseHealth, languageCode, l10n),
      second: baseMana == null
          ? null
          : _buildManaRow(baseMana, languageCode, l10n),
    );
  }

  Widget _buildHealthRow(
    int baseHealth,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final health = this.health;

    return _buildRolledResourceRow(
      title: l10n.health,
      formula: _startingHealthFormula(baseHealth, health, languageCode),
      diceCount: CharacterHealth.diceCount,
      subject: l10n.startingHealthSubject,
      isRolled: health != null,
      onRoll: onRollStartingHealth,
      pendingMessage: l10n.rollStartingHealthToContinue(_healthDiceLabel),
      selectedMessage: l10n.startingHealthRolled(health?.maxHealth ?? 0),
    );
  }

  Widget _buildManaRow(
    int baseMana,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final mana = this.mana;

    return _buildRolledResourceRow(
      title: l10n.mana,
      formula: _startingManaFormula(baseMana, mana, languageCode),
      diceCount: CharacterMana.diceCount,
      subject: l10n.startingManaSubject,
      isRolled: mana != null,
      onRoll: onRollStartingMana,
      pendingMessage: l10n.rollStartingManaToContinue(_manaDiceLabel),
      selectedMessage: l10n.startingManaRolled(mana?.maxMana ?? 0),
    );
  }

  // Resource block with its roll, laid out like the random background
  // bonuses block: the formula, the status line and a button that rolls
  // the dice once.
  Widget _buildRolledResourceRow({
    required String title,
    required String formula,
    required int diceCount,
    required String subject,
    required bool isRolled,
    required VoidCallback onRoll,
    required String pendingMessage,
    required String selectedMessage,
  }) {
    return CreationBlockCard(
      title: title,
      children: [
        // The formula goes first, so in side by side blocks the formulas
        // stay level even when one status line wraps.
        _FormulaSlot(formula),
        const SizedBox(height: 12),
        CreationChoiceStatus(
          isSelected: isRolled,
          pendingMessage: pendingMessage,
          selectedMessage: selectedMessage,
        ),
        const SizedBox(height: 12),

        // Once rolled the button stays disabled, so the card keeps its
        // height.
        Center(
          child: DiceRollButton(
            diceCount: diceCount,
            subject: subject,
            isRolling: isRolling,
            isRolled: isRolled,
            onPressed: onRoll,
          ),
        ),
      ],
    );
  }

  Widget _buildWeaponGroups(
    CharacterClass characterClass,
    AppLocalizations l10n,
  ) {
    final selection = characterClass.additionalWeaponGroupSelection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selection != null) ...[
          CreationChoiceStatus(
            isSelected:
                classSelection.additionalWeaponGroups.length >=
                selection.selectionCount,
            pendingMessage: l10n.chooseWeaponGroupsToContinue(
              selection.selectionCount,
              classSelection.additionalWeaponGroups.length,
            ),
            selectedMessage: l10n.weaponGroupsSelected(
              selection.selectionCount,
            ),
          ),
          const SizedBox(height: 12),
        ],
        // Groups the class grants are known: checked and disabled.
        WeaponGroupChips(
          groups: [...characterClass.weaponGroups, ...?selection?.options],
          knownGroups: characterClass.weaponGroups.toSet(),
          selectedGroups: classSelection.additionalWeaponGroups.toSet(),
          onToggle: (group) => _toggleWeaponGroup(characterClass, group),
        ),
      ],
    );
  }

  Widget _buildPowerCard(
    ClassPower power,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final selectedOptions = classSelection.selectionsFor(power.id);
    final availableOptions = availableOptionsOf(power);
    final requiredCount = requiredOptionCountOf(power);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    getClassPowerName(power.textId, languageCode),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                // The chips of the options show the rank themselves.
                if (power.rank != null && power.selectionOptions.isEmpty)
                  Chip(
                    label: Text(getTalentLevelName(power.rank!, languageCode)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(getClassPowerDescription(power.textId, languageCode)),
            if (power.selectionOptions.isNotEmpty) ...[
              const SizedBox(height: 12),
              CreationChoiceStatus(
                isSelected: selectedOptions.length >= requiredCount,
                pendingMessage: l10n.choosePowerOptionsToContinue(
                  requiredCount,
                  selectedOptions.length,
                ),
                selectedMessage: requiredCount == 0
                    ? l10n.noTalentMeetsRequirements
                    : l10n.powerOptionsSelected(requiredCount),
              ),
              const SizedBox(height: 8),
              TalentChips(
                character: character,
                talents: const [],
                talentIds: power.selectionOptions,
                gainableLevels: {
                  for (final option in power.selectionOptions)
                    option: ?power.rank,
                },
                unavailableIds: power.selectionOptions
                    .where((option) => !availableOptions.contains(option))
                    .toSet(),
                selectedIds: selectedOptions.toSet(),
                onSelected: (option) => _togglePowerOption(power, option),
              ),
              if (requiredLanguageCount > 0 &&
                  selectedOptions.contains(
                    TalentLanguageService.linguisticsId,
                  )) ...[
                const SizedBox(height: 16),
                TalentLanguagePicker(
                  count: requiredLanguageCount,
                  knownLanguages: knownLanguages,
                  selectedLanguages: classSelection.selectionsFor(
                    CharacterClassService.talentLanguagesKey,
                  ),
                  onChanged: _selectLanguages,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

// Bordered slot with the resource formula, like a roll slot of the random
// background bonuses block.
class _FormulaSlot extends StatelessWidget {
  final String formula;

  const _FormulaSlot(this.formula);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      // The text keeps its own width inside the full-width slot.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          formula,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
