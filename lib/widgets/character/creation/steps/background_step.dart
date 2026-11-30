//lib/widgets/character/creation/steps/background_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/backgrounds.dart';
import 'package:da_roller/data/focuses.dart';

import 'package:da_roller/models/character/character_background.dart';
import 'package:da_roller/models/character/character_focus.dart';

class BackgroundStep extends StatelessWidget {
  final String selectedRace;
  final String selectedGender;
  final String selectedBackground;

  final String selectedAttribute;
  final String selectedFocus;
  final String selectedClass;
  final List<String> selectedLanguages;

  final ValueChanged<String> onSelectBackground;
  final ValueChanged<String> onSelectAttribute;
  final ValueChanged<String> onSelectFocus;
  final ValueChanged<String> onSelectClass;
  final ValueChanged<List<String>> onSelectLanguages;

  const BackgroundStep({
    super.key,
    required this.selectedRace,
    required this.selectedGender,
    required this.selectedBackground,
    required this.selectedAttribute,
    required this.selectedFocus,
    required this.selectedClass,
    required this.selectedLanguages,
    required this.onSelectBackground,
    required this.onSelectAttribute,
    required this.onSelectFocus,
    required this.onSelectClass,
    required this.onSelectLanguages,
  });

  List<CharacterBackground> get _availableBackgrounds {
    return backgrounds.where((background) {
      return background.isAvailableForRace(selectedRace) &&
          background.isAvailableForGender(selectedGender);
    }).toList();
  }

  CharacterBackground? get _currentBackground {
    for (final background in _availableBackgrounds) {
      if (background.name == selectedBackground) {
        return background;
      }
    }

    return null;
  }

  CharacterFocus _getFocusById(String id) {
    return focuses.firstWhere(
      (focus) => focus.id == id,
      orElse: () => throw StateError('Unknown Focus ID: $id'),
    );
  }

  List<CharacterFocus> _getAvailableFocuses(List<String> focusIds) {
    return focusIds
        .map(_getFocusById)
        .where(
          (focus) => focus.isAvailableFor(
            race: selectedRace,
            isGreyWarden: false,
            isTranquil: false,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final availableBackgrounds = _availableBackgrounds;
    final currentBackground = _currentBackground;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 700;

        final backgroundList = _buildBackgroundList(availableBackgrounds);

        final details = currentBackground == null
            ? _buildPlaceholder()
            : _buildBackgroundDetails(currentBackground);

        if (isNarrow) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [backgroundList, const Divider(), details],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: SingleChildScrollView(child: backgroundList),
            ),
            const SizedBox(width: 16),
            Expanded(flex: 7, child: SingleChildScrollView(child: details)),
          ],
        );
      },
    );
  }

  Widget _buildBackgroundList(List<CharacterBackground> availableBackgrounds) {
    if (availableBackgrounds.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No backgrounds available for this race and gender.'),
        ),
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: availableBackgrounds.map((background) {
        final isSelected = selectedBackground == background.name;

        return ListTile(
          title: Text(background.name),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelectBackground(background.name),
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
            Text('Choose a background', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text(
              'Select a background from the list to see '
              'its description and benefits.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundDetails(CharacterBackground background) {
    final attributeOptions = background
        .getBackgroundBonusAttributeChooseOneForRace(selectedRace);

    final focusOptions = _getAvailableFocuses(
      background.getBackgroundBonusFocusChooseOneForRace(selectedRace),
    );

    final languageOptions = background
        .getBackgroundBonusLanguageChooseAllForRace(selectedRace);

    final classOptions = background.getBackgroundClassChooseOneForRace(
      selectedRace,
    );

    final hasBenefits =
        attributeOptions.isNotEmpty ||
        focusOptions.isNotEmpty ||
        languageOptions.isNotEmpty ||
        classOptions.isNotEmpty;

    final hasAllLanguagesSelected =
        languageOptions.isNotEmpty &&
        languageOptions.every(selectedLanguages.contains);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          background.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        const Text(
          'Description',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(background.description),

        if (hasBenefits) ...[
          const SizedBox(height: 24),
          const Text(
            'Optional benefits',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          _buildChooseOneSection(
            title: 'Attribute',
            options: attributeOptions,
            selectedValue: selectedAttribute,
            onSelected: onSelectAttribute,
          ),

          _buildFocusSection(
            options: focusOptions,
            selectedValue: selectedFocus,
          ),

          _buildLanguageSection(
            languages: languageOptions,
            isSelected: hasAllLanguagesSelected,
          ),

          _buildChooseOneSection(
            title: 'Class',
            options: classOptions,
            selectedValue: selectedClass,
            onSelected: onSelectClass,
          ),
        ],
      ],
    );
  }

  Widget _buildFocusSection({
    required List<CharacterFocus> options,
    required String selectedValue,
  }) {
    if (options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Focus', style: TextStyle(fontWeight: FontWeight.w600)),
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              'Optional. Choose one or none.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          ...options.map((focus) {
            final isSelected = selectedValue == focus.id;

            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(focus.displayName),
              selected: isSelected,
              onTap: () => onSelectFocus(isSelected ? '' : focus.id),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChooseOneSection({
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    if (options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              'Optional. Choose one or none.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          ...options.map((option) {
            final isSelected = selectedValue == option;

            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(option),
              selected: isSelected,
              onTap: () => onSelected(isSelected ? '' : option),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLanguageSection({
    required List<String> languages,
    required bool isSelected,
  }) {
    if (languages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Languages',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              'Optional. Receive all listed languages.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: isSelected,
            title: Text(languages.join(', ')),
            onChanged: (value) {
              onSelectLanguages(value == true ? languages : []);
            },
          ),
        ],
      ),
    );
  }
}
