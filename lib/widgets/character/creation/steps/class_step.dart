//lib/widgets/character/creation/steps/class_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/classes.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character_class.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/class_power.dart';
import 'package:da_roller/models/character/starting_resource.dart';

import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_description_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';

import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/models/talents/talent_level.dart';

class ClassStep extends StatelessWidget {
  final List<String> availableClasses;
  final String selectedClass;
  final CharacterClassSelection classSelection;
  final ValueChanged<String> onSelectClass;
  final ValueChanged<CharacterClassSelection> onClassSelectionChanged;
  final ValueChanged<List<WeaponGroup>> onWeaponProficienciesChanged;

  const ClassStep({
    super.key,
    required this.availableClasses,
    required this.selectedClass,
    required this.classSelection,
    required this.onSelectClass,
    required this.onClassSelectionChanged,
    required this.onWeaponProficienciesChanged,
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

  String _getTalentName(String talentId) {
    return talentNameTranslations['talent.$talentId.name'] ??
        _formatAttribute(talentId);
  }

  String _getTalentLevelName(TalentLevel level) {
    final name = level.name;
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  void _updateWeaponProficiencies(CharacterClass characterClass) {
    final proficiencies = {
      ...characterClass.weaponGroups,
      ...classSelection.additionalWeaponGroups,
    }.toList();

    onWeaponProficienciesChanged(proficiencies);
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

    final proficiencies = {
      ...characterClass.weaponGroups,
      ...updatedGroups,
    }.toList();

    onWeaponProficienciesChanged(proficiencies);
  }

  void _togglePowerOption(ClassPower power, String option) {
    if (!power.selectionOptions.contains(option) || power.selectionCount <= 0) {
      return;
    }

    final selectedOptions = List<String>.of(
      classSelection.selectionsFor(power.name),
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
      updatedSelections.remove(power.name);
    } else {
      updatedSelections[power.name] = selectedOptions;
    }

    onClassSelectionChanged(
      classSelection.copyWith(powerSelections: updatedSelections),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentClass = _currentClass;
    final languageCode = Localizations.localeOf(context).languageCode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 700;

        final classList = _buildClassList(languageCode);
        final details = currentClass == null
            ? _buildPlaceholder()
            : _buildClassDetails(currentClass, languageCode);

        if (isNarrow) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [classList, const Divider(), details],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 2, child: SingleChildScrollView(child: classList)),
            const SizedBox(width: 16),
            Expanded(flex: 7, child: SingleChildScrollView(child: details)),
          ],
        );
      },
    );
  }

  Widget _buildClassList(String languageCode) {
    if (availableClasses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No classes available.'),
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: availableClasses.map((classId) {
        final isSelected = selectedClass == classId;

        return ListTile(
          title: Text(getCharacterClassName(classId, languageCode)),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () {
            onSelectClass(classId);

            final characterClass = characterClassData.firstWhere(
              (characterClass) =>
                  characterClass.id == classId &&
                  availableClasses.contains(characterClass.id),
            );

            _updateWeaponProficiencies(characterClass);
          },
        );
      }).toList(),
    );
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 48),
            SizedBox(height: 16),
            Text('Choose a class', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text(
              'Select a class from the list to see its description, '
              'attributes, weapon groups, and class powers.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassDetails(
    CharacterClass characterClass,
    String languageCode,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getCharacterClassName(characterClass.id, languageCode),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        _buildSectionTitle('Description'),
        const SizedBox(height: 8),
        Text(getCharacterClassDescription(characterClass.id, languageCode)),

        const SizedBox(height: 24),
        _buildSectionTitle('Attributes'),
        const SizedBox(height: 12),
        _buildAttributeSection(
          title: 'Primary Attributes',
          attributes: characterClass.primaryAttributes,
        ),
        _buildAttributeSection(
          title: 'Secondary Attributes',
          attributes: characterClass.secondaryAttributes,
        ),

        const SizedBox(height: 8),
        _buildSectionTitle('Starting Resources'),
        const SizedBox(height: 12),
        _buildResourceRow(
          title: 'Health',
          resource: characterClass.startingHealth,
        ),
        if (characterClass.startingMana != null)
          _buildResourceRow(
            title: 'Mana',
            resource: characterClass.startingMana!,
          ),

        const SizedBox(height: 24),
        _buildSectionTitle('Weapon Groups'),
        const SizedBox(height: 8),
        _buildWeaponGroups(characterClass, languageCode),

        const SizedBox(height: 24),
        _buildSectionTitle('Class Powers - Level 1'),
        const SizedBox(height: 12),
        ...characterClass.powers.map((power) => _buildPowerCard(power)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.bold));
  }

  Widget _buildAttributeSection({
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
              return Chip(label: Text(_formatAttribute(attribute)));
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _formatAttribute(String attribute) {
    return attribute
        .split('_')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0]}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  Widget _buildResourceRow({
    required String title,
    required StartingResource resource,
  }) {
    final parts = <String>[
      resource.baseValue.toString(),
      if (resource.attributeName != null) resource.attributeName!,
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
          Text(
            'Additionally, choose ${selection.selectionCount} '
            'of the following groups '
            '(${classSelection.additionalWeaponGroups.length}/'
            '${selection.selectionCount} selected):',
            style: const TextStyle(fontWeight: FontWeight.w600),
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

  Widget _buildPowerCard(ClassPower power) {
    final selectedOptions = classSelection.selectionsFor(power.name);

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
                    power.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (power.rank != null)
                  Chip(label: Text(_getTalentLevelName(power.rank!))),
              ],
            ),
            const SizedBox(height: 8),
            Text(power.description),
            if (power.selectionOptions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Choose ${power.selectionCount} '
                '${power.selectionCount == 1 ? 'option' : 'options'} '
                '(${selectedOptions.length}/${power.selectionCount} selected):',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: power.selectionOptions.map((option) {
                  final isSelected = selectedOptions.contains(option);

                  return FilterChip(
                    label: Text(_getTalentName(option)),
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
