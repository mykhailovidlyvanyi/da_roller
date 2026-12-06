//lib/widgets/character/creation/steps/background_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/character_background/background_description_translations.dart';
import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';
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
import 'package:da_roller/widgets/dice/dice_roll_button.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_option_list.dart';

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

  String _getBackgroundName(String id, String languageCode) {
    return getBackgroundName(id, languageCode, gender: selectedGender);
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
    AppLocalizations l10n,
  ) {
    final languageCode = l10n.localeName;

    switch (bonus.type) {
      case CharacterRollBackgroundBonusType.attribute:
        final sign = bonus.attributeBonus! >= 0 ? '+' : '';

        return '${getAttributeName(bonus.attribute!, languageCode)} '
            '$sign${bonus.attributeBonus}';

      case CharacterRollBackgroundBonusType.focus:
        final focus = _getFocusById(bonus.focusId!);

        return '${getAttributeName(focus.attribute, languageCode)} '
            '(${getCharacterFocusName(focus.id, languageCode)})';

      case CharacterRollBackgroundBonusType.language:
        return l10n.languageBonus(
          getLanguageName(bonus.language!, languageCode),
        );

      case CharacterRollBackgroundBonusType.weaponProficiency:
        return l10n.weaponProficiencyBonus(
          _getWeaponGroupName(bonus.weaponGroup!, languageCode),
        );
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
    AppLocalizations l10n,
  ) {
    final languageCode = l10n.localeName;

    final focus = _getFocusById(bonus.fallbackFocusId!);

    final weaponGroupName = _getWeaponGroupName(
      bonus.weaponGroup!,
      languageCode,
    );

    return l10n.fallbackFocusNote(
      weaponGroupName,
      '${getAttributeName(focus.attribute, languageCode)} '
      '(${getCharacterFocusName(focus.id, languageCode)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final availableBackgrounds = _availableBackgrounds;
    final currentBackground = _currentBackground;

    return CreationListDetailsLayout(
      list: CreationOptionList(
        options: availableBackgrounds
            .map(
              (background) => CreationOption(
                id: background.id,
                label: _getBackgroundName(background.id, languageCode),
              ),
            )
            .toList(),
        selectedId: selectedBackgroundId,
        onSelect: onSelectBackground,
        emptyMessage: l10n.noBackgroundsAvailable,
      ),
      details: currentBackground == null
          ? CreationSelectionPlaceholder(
              icon: Icons.menu_book_outlined,
              title: l10n.chooseBackground,
              message: l10n.chooseBackgroundMessage,
            )
          : _buildBackgroundDetails(
              currentBackground,
              languageCode: languageCode,
              l10n: l10n,
            ),
    );
  }

  Widget _buildBackgroundDetails(
    CharacterBackground background, {
    required String languageCode,
    required AppLocalizations l10n,
  }) {
    final backgroundName = _getBackgroundName(background.id, languageCode);
    final backgroundDescription = getBackgroundDescription(
      background.id,
      languageCode,
    );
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
        CreationDetailsTitle(backgroundName),
        const SizedBox(height: 16),

        CreationSectionTitle(l10n.sectionDescription),
        const SizedBox(height: 8),
        Text(backgroundDescription),

        if (homeCountyOptions.length == 1) ...[
          // A single Home County is selected automatically.
          const SizedBox(height: 24),
          _buildGrantedSection(
            l10n,
            title: l10n.homeCounty,
            values: [
              _getHomeCountyName(homeCountyOptions.single, languageCode),
            ],
          ),
        ] else if (homeCountyOptions.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildHomeCountySection(
            options: homeCountyOptions,
            languageCode: languageCode,
            l10n: l10n,
          ),
        ],

        if (hasBenefits) ...[
          const SizedBox(height: 24),
          CreationSectionTitle(l10n.backgroundBenefits),
          const SizedBox(height: 12),

          _buildGrantedSection(
            l10n,
            title: l10n.attribute,
            values: attributeOptions
                .map((bonus) => getAttributeBonusText(bonus, languageCode))
                .toList(),
          ),

          _buildFocusSection(
            options: focusOptions,
            selectedValue: selectedFocus,
            languageCode: languageCode,
            l10n: l10n,
          ),

          _buildGrantedSection(
            l10n,
            title: l10n.languages,
            values: languageOptions
                .map(
                  (language) =>
                      getLanguageName(language.languageId, languageCode),
                )
                .toList(),
          ),
        ],

        const SizedBox(height: 24),

        _buildRandomBackgroundBonusesSection(l10n),
      ],
    );
  }

  Widget _buildRandomBackgroundBonusesSection(AppLocalizations l10n) {
    final isComplete = rollBackgroundBonuses.length == 2;
    final nextRollNumber = rollBackgroundBonuses.length + 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CreationSectionTitle(l10n.randomBackgroundBonuses),
            const SizedBox(height: 8),
            Text(l10n.randomBonusesHint),
            const SizedBox(height: 16),

            if (rollBackgroundBonuses.isEmpty) Text(l10n.noRandomBonusesYet),

            ...List.generate(rollBackgroundBonuses.length, (index) {
              final bonus = rollBackgroundBonuses[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildRolledBonus(
                  title: l10n.rollNumber(index + 1),
                  bonus: bonus,
                  l10n: l10n,
                ),
              );
            }),

            if (isDuplicateBackgroundBonus) ...[
              const SizedBox(height: 4),
              Text(
                l10n.duplicateBonusHint,
                style: const TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (!isComplete) ...[
              SizedBox(
                width: double.infinity,
                child: DiceRollButton(
                  diceCount: 2,
                  subject: l10n.bonusRollSubject(nextRollNumber),
                  isReroll: isDuplicateBackgroundBonus,
                  isRolling: isRollingBackgroundBonus,
                  onPressed: onRollBackgroundBonus,
                ),
              ),
            ] else ...[
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.bothBonusesReceived,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),
            Text(
              l10n.bonusesReceived(rollBackgroundBonuses.length),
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
    required AppLocalizations l10n,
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
          Text(l10n.diceSum(bonus.diceResults.join(' + '), bonus.diceSum)),
          const SizedBox(height: 4),
          Text(
            _getRandomBonusDescription(bonus, l10n),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (bonus.fallbackFocusId != null) ...[
            const SizedBox(height: 4),
            Text(
              _getFallbackFocusNote(bonus, l10n),
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  // Benefits that are granted automatically and cannot be changed.
  Widget _buildGrantedSection(
    AppLocalizations l10n, {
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
            Text(
              l10n.grantedAutomatically,
              style: const TextStyle(fontWeight: FontWeight.w600),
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
    required AppLocalizations l10n,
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
            Text(
              l10n.focus,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.chooseOneRequired(selectedValue.isNotEmpty ? 1 : 0),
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
                    '${getAttributeName(focus.attribute, languageCode)} '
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
              _buildRequiredHint(l10n.selectFocusToContinue),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeCountySection({
    required List<HomeCounty> options,
    required String languageCode,
    required AppLocalizations l10n,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.homeCounty,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
              hint: Text(l10n.selectHomeCounty),
              items: options.map((homeCounty) {
                return DropdownMenuItem<HomeCounty>(
                  value: homeCounty,
                  child: Text(_getHomeCountyName(homeCounty, languageCode)),
                );
              }).toList(),
              onChanged: onSelectHomeCounty,
            ),
            if (selectedHomeCounty == null)
              _buildRequiredHint(l10n.selectHomeCountyToContinue),
          ],
        ),
      ),
    );
  }
}
