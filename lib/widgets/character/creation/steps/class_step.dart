//lib/widgets/character/creation/steps/class_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/character/starting_resource.dart';

import 'package:da_roller/data/l10n/class_power/class_power_translations.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_description_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';

import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_option_list.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';

class ClassStep extends StatelessWidget {
  final List<String> availableClasses;
  final String selectedClass;
  final CharacterClassSelection classSelection;
  final ValueChanged<String> onSelectClass;
  final ValueChanged<CharacterClassSelection> onClassSelectionChanged;

  const ClassStep({
    super.key,
    required this.availableClasses,
    required this.selectedClass,
    required this.classSelection,
    required this.onSelectClass,
    required this.onClassSelectionChanged,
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

  String _getWeaponGroupName(WeaponGroup group, String languageCode) {
    return weaponGroupNameTranslations[languageCode]?[group] ??
        weaponGroupNameTranslations['en']![group]!;
  }

  String _getTalentName(String talentId, String languageCode) {
    return getTalentName('talent.$talentId.name', languageCode);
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
    if (!power.selectionOptions.contains(option) || power.selectionCount <= 0) {
      return;
    }

    final selectedOptions = List<String>.of(
      classSelection.selectionsFor(power.id),
    );

    if (selectedOptions.contains(option)) {
      selectedOptions.remove(option);
    } else {
      if (selectedOptions.length >= power.selectionCount) {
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
        _buildResourceRow(
          languageCode: languageCode,
          title: l10n.health,
          resource: characterClass.startingHealth,
        ),
        if (characterClass.startingMana != null)
          _buildResourceRow(
            languageCode: languageCode,
            title: l10n.mana,
            resource: characterClass.startingMana!,
          ),

        const SizedBox(height: 24),
        CreationSectionTitle(l10n.weaponGroups),
        const SizedBox(height: 8),
        _buildWeaponGroups(characterClass, languageCode, l10n),

        const SizedBox(height: 24),
        CreationSectionTitle(l10n.classPowersLevel1),
        const SizedBox(height: 12),
        ...characterClass.powers.map(
          (power) => _buildPowerCard(power, languageCode, l10n),
        ),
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

  Widget _buildResourceRow({
    required String languageCode,
    required String title,
    required StartingResource resource,
  }) {
    final parts = <String>[
      resource.baseValue.toString(),
      if (resource.attributeName != null)
        getAttributeName(resource.attributeName!, languageCode),
      if (resource.diceCount > 0) '${resource.diceCount}d${resource.diceSides}',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(parts.join(' + '))),
        ],
      ),
    );
  }

  Widget _buildWeaponGroups(
    CharacterClass characterClass,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final selection = characterClass.additionalWeaponGroupSelection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: characterClass.weaponGroups.map((group) {
            return Chip(label: Text(_getWeaponGroupName(group, languageCode)));
          }).toList(),
        ),
        if (selection != null) ...[
          const SizedBox(height: 12),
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
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selection.options.map((group) {
              final isSelected = classSelection.additionalWeaponGroups.contains(
                group,
              );

              return FilterChip(
                label: Text(_getWeaponGroupName(group, languageCode)),
                selected: isSelected,
                onSelected: (_) => _toggleWeaponGroup(characterClass, group),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildPowerCard(
    ClassPower power,
    String languageCode,
    AppLocalizations l10n,
  ) {
    final selectedOptions = classSelection.selectionsFor(power.id);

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
                    getClassPowerName(power.id, languageCode),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (power.rank != null)
                  Chip(
                    label: Text(getTalentLevelName(power.rank!, languageCode)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(getClassPowerDescription(power.id, languageCode)),
            if (power.selectionOptions.isNotEmpty) ...[
              const SizedBox(height: 12),
              CreationChoiceStatus(
                isSelected: selectedOptions.length >= power.selectionCount,
                pendingMessage: l10n.choosePowerOptionsToContinue(
                  power.selectionCount,
                  selectedOptions.length,
                ),
                selectedMessage: l10n.powerOptionsSelected(
                  power.selectionCount,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: power.selectionOptions.map((option) {
                  final isSelected = selectedOptions.contains(option);

                  return FilterChip(
                    label: Text(_getTalentName(option, languageCode)),
                    selected: isSelected,
                    onSelected: (_) => _togglePowerOption(power, option),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
