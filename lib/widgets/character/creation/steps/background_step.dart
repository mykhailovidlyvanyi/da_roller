//lib/widgets/character/creation/steps/background_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/background/background_descriptions.dart';
import 'package:da_roller/data/background/background_names.dart';
import 'package:da_roller/data/focuses.dart';

import 'package:da_roller/models/character/character_background.dart';
import 'package:da_roller/models/character/character_focus.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/character/home_county.dart';
import 'package:da_roller/data/l10n/home_county_translations/home_county_translations.dart';

import 'package:da_roller/data/l10n/language/language_name_translations.dart';
import 'package:da_roller/data/l10n/character_focus/character_focus_name_translations.dart';
import 'package:da_roller/data/l10n/weapon_group/weapon_group_name_translations.dart';
import 'package:da_roller/data/weapon_groups.dart';

class BackgroundStep extends StatelessWidget {
  final String selectedRace;
  final String selectedGender;
  final String selectedBackgroundId;
  final HomeCounty? selectedHomeCounty;
  final String selectedFocus;

  final List<CharacterRollBackgroundBonus> rollBackgroundBonuses;
  final bool isRollingBackgroundBonus;
  final bool isDuplicateBackgroundBonus;

  final VoidCallback onRollBackgroundBonus;

  final ValueChanged<String> onSelectBackground;
  final ValueChanged<HomeCounty?> onSelectHomeCounty;
  final ValueChanged<String> onSelectFocus;

  const BackgroundStep({
    super.key,
    required this.selectedRace,
    required this.selectedGender,
    required this.selectedBackgroundId,
    required this.selectedFocus,
    required this.rollBackgroundBonuses,
    required this.isRollingBackgroundBonus,
    required this.isDuplicateBackgroundBonus,
    required this.onRollBackgroundBonus,
    required this.onSelectBackground,
    required this.onSelectFocus,
    required this.selectedHomeCounty,
    required this.onSelectHomeCounty,
  });

  List<CharacterBackground> get _availableBackgrounds {
    return backgrounds.where((background) {
      return background.isAvailableForRace(selectedRace) &&
          background.isAvailableForGender(selectedGender);
    }).toList();
  }

  CharacterBackground? get _currentBackground {
    for (final background in _availableBackgrounds) {
      if (background.id == selectedBackgroundId) {
        return background;
      }
    }

    return null;
  }

  String _getBackgroundName(String id) {
    return backgroundNames[id] ?? id;
  }

  String _getBackgroundDescription(String id) {
    return backgroundDescriptions[id] ?? '';
  }

  String _getHomeCountyName(HomeCounty homeCounty, String languageCode) {
    return homeCountyTranslations[languageCode]?[homeCounty.translationKey] ??
        homeCountyTranslations['en']?[homeCounty.translationKey] ??
        homeCounty.id;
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

  String _getRandomBonusDescription(
    CharacterRollBackgroundBonus bonus,
    String languageCode,
  ) {
    switch (bonus.type) {
      case CharacterRollBackgroundBonusType.attribute:
        return '${bonus.attribute} ${bonus.attributeBonus! >= 0 ? '+' : ''}${bonus.attributeBonus}';

      case CharacterRollBackgroundBonusType.focus:
        final focus = _getFocusById(bonus.focusId!);

        return '${focus.attribute} '
            '(${getCharacterFocusName(focus.id, languageCode)})';

      case CharacterRollBackgroundBonusType.language:
        return 'Language: ${getLanguageName(bonus.language!, languageCode)}';

      case CharacterRollBackgroundBonusType.weaponProficiency:
        return 'Weapon Proficiency: '
            '${_getWeaponGroupName(bonus.weaponGroup!, languageCode)}';
    }
  }

  String _getWeaponGroupName(WeaponGroup group, String languageCode) {
    final translations =
        weaponGroupNameTranslations[languageCode] ??
        weaponGroupNameTranslations['en']!;

    return translations[group] ?? group.name;
  }

  String _getFallbackFocusNote(
    CharacterRollBackgroundBonus bonus,
    String languageCode,
  ) {
    final focus = _getFocusById(bonus.fallbackFocusId!);

    final weaponGroupName = _getWeaponGroupName(
      bonus.weaponGroup!,
      languageCode,
    );

    return 'If your class already grants $weaponGroupName, '
        'you gain the ${focus.attribute} '
        '(${getCharacterFocusName(focus.id, languageCode)}) Focus instead.';
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final availableBackgrounds = _availableBackgrounds;
    final currentBackground = _currentBackground;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 700;

        final backgroundList = _buildBackgroundList(availableBackgrounds);
        final details = currentBackground == null
            ? _buildPlaceholder()
            : _buildBackgroundDetails(
                currentBackground,
                languageCode: languageCode,
              );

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
        final isSelected = selectedBackgroundId == background.id;

        return ListTile(
          title: Text(_getBackgroundName(background.id)),
          selected: isSelected,
          trailing: isSelected ? const Icon(Icons.check) : null,
          onTap: () => onSelectBackground(background.id),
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

  Widget _buildBackgroundDetails(
    CharacterBackground background, {
    required String languageCode,
  }) {
    final backgroundName = _getBackgroundName(background.id);
    final backgroundDescription = _getBackgroundDescription(background.id);
    final homeCountyOptions = background.getAvailableHomeCountiesForRace(
      selectedRace,
    );
    final attributeOptions = background
        .getBackgroundBonusAttributeChooseOneForRace(selectedRace);

    final focusOptions = _getAvailableFocuses(
      background.getBackgroundBonusFocusChooseOneForRace(selectedRace),
    );

    final languageOptions = background
        .getBackgroundBonusLanguageChooseAllForRace(selectedRace);

    final hasBenefits =
        attributeOptions.isNotEmpty ||
        focusOptions.isNotEmpty ||
        languageOptions.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          backgroundName,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        _buildSectionTitle('Description'),
        const SizedBox(height: 8),
        Text(backgroundDescription),

        if (homeCountyOptions.length == 1) ...[
          // A single Home County is selected automatically.
          const SizedBox(height: 24),
          _buildGrantedSection(
            title: 'Home County',
            values: [
              _getHomeCountyName(homeCountyOptions.single, languageCode),
            ],
          ),
        ] else if (homeCountyOptions.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildHomeCountySection(
            options: homeCountyOptions,
            languageCode: languageCode,
          ),
        ],

        if (hasBenefits) ...[
          const SizedBox(height: 24),
          _buildSectionTitle('Background Benefits'),
          const SizedBox(height: 12),

          _buildGrantedSection(title: 'Attribute', values: attributeOptions),

          _buildFocusSection(
            options: focusOptions,
            selectedValue: selectedFocus,
            languageCode: languageCode,
          ),

          _buildGrantedSection(
            title: 'Languages',
            values: languageOptions
                .map(
                  (language) =>
                      getLanguageName(language.languageId, languageCode),
                )
                .toList(),
          ),
        ],

        const SizedBox(height: 24),

        _buildRandomBackgroundBonusesSection(languageCode),
      ],
    );
  }

  Widget _buildRandomBackgroundBonusesSection(String languageCode) {
    final isComplete = rollBackgroundBonuses.length == 2;
    final nextRollNumber = rollBackgroundBonuses.length + 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Random Background Bonuses',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Roll 2d6 twice to receive two different bonuses '
              'from your Race and Background combination.',
            ),
            const SizedBox(height: 16),

            if (rollBackgroundBonuses.isEmpty)
              const Text('No random bonuses rolled yet.'),

            ...List.generate(rollBackgroundBonuses.length, (index) {
              final bonus = rollBackgroundBonuses[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildRolledBonus(
                  title: 'Roll ${index + 1}',
                  bonus: bonus,
                  languageCode: languageCode,
                ),
              );
            }),

            if (isDuplicateBackgroundBonus) ...[
              const SizedBox(height: 4),
              const Text(
                'This bonus duplicates an existing one. '
                'Roll again to receive a different bonus.',
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (!isComplete) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isRollingBackgroundBonus
                      ? null
                      : onRollBackgroundBonus,
                  icon: const Icon(Icons.casino),
                  label: Text(
                    isRollingBackgroundBonus
                        ? 'ROLLING...'
                        : isDuplicateBackgroundBonus
                        ? 'REROLL BONUS $nextRollNumber'
                        : 'ROLL BONUS $nextRollNumber (2d6)',
                  ),
                ),
              ),
            ] else ...[
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Both random bonuses have been received.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),
            Text(
              '${rollBackgroundBonuses.length}/2 bonuses received',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRolledBonus({
    required String title,
    required CharacterRollBackgroundBonus bonus,
    required String languageCode,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Dice: ${bonus.diceResults.join(' + ')} = ${bonus.diceSum}'),
          const SizedBox(height: 4),
          Text(
            _getRandomBonusDescription(bonus, languageCode),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (bonus.fallbackFocusId != null) ...[
            const SizedBox(height: 4),
            Text(
              _getFallbackFocusNote(bonus, languageCode),
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.bold));
  }

  // Benefits that are granted automatically and cannot be changed.
  Widget _buildGrantedSection({
    required String title,
    required List<String> values,
  }) {
    if (values.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text(
              'Granted automatically:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: values.map((value) {
                return Chip(
                  avatar: const Icon(Icons.check, size: 18),
                  label: Text(value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Shown under a required choice until a value is selected.
  Widget _buildRequiredHint(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.orange,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFocusSection({
    required List<CharacterFocus> options,
    required String selectedValue,
    required String languageCode,
  }) {
    if (options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Focus',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose one, required '
              '(${selectedValue.isNotEmpty ? 1 : 0}/1 selected):',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((focus) {
                final isSelected = selectedValue == focus.id;

                return FilterChip(
                  label: Text(
                    '${focus.attribute} '
                    '(${getCharacterFocusName(focus.id, languageCode)})',
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    onSelectFocus(isSelected ? '' : focus.id);
                  },
                );
              }).toList(),
            ),
            if (selectedValue.isEmpty)
              _buildRequiredHint('Select a Focus to continue.'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeCountySection({
    required List<HomeCounty> options,
    required String languageCode,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Home County',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<HomeCounty>(
              initialValue: selectedHomeCounty,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              hint: const Text('Select Home County'),
              items: options.map((homeCounty) {
                return DropdownMenuItem<HomeCounty>(
                  value: homeCounty,
                  child: Text(_getHomeCountyName(homeCounty, languageCode)),
                );
              }).toList(),
              onChanged: onSelectHomeCounty,
            ),
            if (selectedHomeCounty == null)
              _buildRequiredHint('Select a Home County to continue.'),
          ],
        ),
      ),
    );
  }
}
