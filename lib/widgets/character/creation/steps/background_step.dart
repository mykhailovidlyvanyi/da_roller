//lib/widgets/character/creation/steps/background_step.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/background/backgrounds.dart';
import 'package:da_roller/data/l10n/attribute/attribute_name_translations.dart';
import 'package:da_roller/data/l10n/caste/caste_name_translations.dart';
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
import 'package:da_roller/widgets/character/creation/steps/creation_blocks.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_list_details_layout.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_status.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_titles.dart';
import 'package:da_roller/widgets/character/creation/steps/creation_option_list.dart';

class BackgroundStep extends StatelessWidget {
  final String selectedRace;
  final String selectedGender;
  final String selectedBackgroundId;
  final HomeCounty? selectedHomeCounty;
  final String selectedFocus;
  final String selectedCaste;

  final List<CharacterRollBackgroundBonus> rollBackgroundBonuses;
  final bool isRollingBackgroundBonus;
  final bool isDuplicateBackgroundBonus;

  final VoidCallback onRollBackgroundBonus;

  final ValueChanged<String> onSelectBackground;
  final ValueChanged<HomeCounty?> onSelectHomeCounty;
  final ValueChanged<String> onSelectFocus;
  final ValueChanged<String> onSelectCaste;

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
    required this.selectedCaste,
    required this.onSelectCaste,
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

    final casteOptions = background.getBackgroundBonusCasteChooseOneForRace(
      selectedRace,
    );

    final homeCountyBlock = homeCountyOptions.length == 1
        // A single Home County is selected automatically.
        ? _buildGrantedSection(
            l10n,
            title: l10n.homeCounty,
            values: [
              _getHomeCountyName(homeCountyOptions.single, languageCode),
            ],
          )
        : homeCountyOptions.isNotEmpty
        ? _buildHomeCountySection(
            options: homeCountyOptions,
            languageCode: languageCode,
            l10n: l10n,
          )
        : null;

    final attributeBlock = _buildGrantedSection(
      l10n,
      title: l10n.attribute,
      values: attributeOptions
          .map((bonus) => getAttributeBonusText(bonus, languageCode))
          .toList(),
    );

    final focusBlock = _buildFocusSection(
      options: focusOptions,
      selectedValue: selectedFocus,
      languageCode: languageCode,
      l10n: l10n,
    );

    final languagesBlock = _buildGrantedSection(
      l10n,
      title: l10n.languages,
      values: languageOptions
          .map((language) => getLanguageName(language.languageId, languageCode))
          .toList(),
    );

    final casteBlock = _buildCasteSection(
      options: casteOptions,
      languageCode: languageCode,
      l10n: l10n,
    );

    // Origin row: Home County, caste (when the Background has castes)
    // and languages. Bonus row: attribute and Focus.
    final originBlocks = [homeCountyBlock, casteBlock, languagesBlock];
    final bonusBlocks = [attributeBlock, focusBlock];

    final hasFirstRow = originBlocks.nonNulls.isNotEmpty;
    final hasSecondRow = bonusBlocks.nonNulls.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CreationDetailsTitle(backgroundName),
        const SizedBox(height: 16),

        CreationSectionTitle(l10n.sectionDescription),
        const SizedBox(height: 8),
        Text(backgroundDescription),

        if (hasFirstRow || hasSecondRow) ...[
          const SizedBox(height: 16),
          CreationSectionTitle(l10n.backgroundBenefits),
          const SizedBox(height: 12),
          if (hasFirstRow) CreationBlockRow(blocks: originBlocks),
          if (hasFirstRow && hasSecondRow)
            const SizedBox(height: CreationBlockRow.spacing),
          if (hasSecondRow) CreationBlockRow(blocks: bonusBlocks),
        ],

        const SizedBox(height: CreationBlockPair.spacing),

        _buildRandomBackgroundBonusesSection(l10n),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildRandomBackgroundBonusesSection(AppLocalizations l10n) {
    final isComplete = rollBackgroundBonuses.length == 2;
    final nextRollNumber = rollBackgroundBonuses.length + 1;

    Widget buildSlot(int index) {
      final title = l10n.rollNumber(index + 1);

      if (index >= rollBackgroundBonuses.length) {
        return _RollSlot(title: title, note: l10n.notRolledYet);
      }

      final bonus = rollBackgroundBonuses[index];

      return _RollSlot(
        title: title,
        bonus: _getRandomBonusDescription(bonus, l10n),
        note: bonus.fallbackFocusId != null
            ? _getFallbackFocusNote(bonus, l10n)
            : null,
      );
    }

    return CreationBlockCard(
      title: l10n.randomBackgroundBonuses,
      children: [
        CreationStatusStack(
          lines: [
            CreationPendingStatus(l10n.randomBonusesHint),
            CreationPendingStatus(l10n.duplicateBonusHint),
            CreationDoneStatus(l10n.bothBonusesReceived),
          ],
          shownIndex: isComplete
              ? 2
              : isDuplicateBackgroundBonus
              ? 1
              : 0,
        ),
        const SizedBox(height: 12),

        CreationBlockPair(first: buildSlot(0), second: buildSlot(1)),

        const SizedBox(height: 12),

        // Once both bonuses are rolled the button stays disabled,
        // so the card keeps its height.
        Center(
          child: DiceRollButton(
            diceCount: 2,
            subject: l10n.bonusRollSubject(
              isComplete ? rollBackgroundBonuses.length : nextRollNumber,
            ),
            isReroll: isDuplicateBackgroundBonus,
            isRolling: isRollingBackgroundBonus,
            isRolled: isComplete,
            onPressed: onRollBackgroundBonus,
          ),
        ),
      ],
    );
  }

  // Benefits that are granted automatically and cannot be changed.
  // Returns null when there is nothing to grant.
  Widget? _buildGrantedSection(
    AppLocalizations l10n, {
    required String title,
    required List<String> values,
  }) {
    if (values.isEmpty) {
      return null;
    }

    return CreationBlockCard(
      title: title,
      children: [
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
    );
  }

  Widget? _buildFocusSection({
    required List<CharacterFocus> options,
    required String selectedValue,
    required String languageCode,
    required AppLocalizations l10n,
  }) {
    if (options.isEmpty) {
      return null;
    }

    return CreationBlockCard(
      title: l10n.focus,
      children: [
        CreationChoiceStatus(
          isSelected: selectedValue.isNotEmpty,
          pendingMessage: l10n.chooseFocusOfCount(options.length),
          selectedMessage: l10n.focusSelected,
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
      ],
    );
  }

  Widget? _buildCasteSection({
    required List<String> options,
    required String languageCode,
    required AppLocalizations l10n,
  }) {
    if (options.isEmpty) {
      return null;
    }

    return CreationBlockCard(
      title: l10n.caste,
      children: [
        CreationChoiceStatus(
          isSelected: selectedCaste.isNotEmpty,
          pendingMessage: l10n.chooseCasteOfCount(options.length),
          selectedMessage: l10n.casteSelected,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((casteId) {
            final isSelected = selectedCaste == casteId;

            return FilterChip(
              label: Text(getCasteName(casteId, languageCode)),
              selected: isSelected,
              onSelected: (_) {
                onSelectCaste(isSelected ? '' : casteId);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildHomeCountySection({
    required List<HomeCounty> options,
    required String languageCode,
    required AppLocalizations l10n,
  }) {
    return CreationBlockCard(
      title: l10n.homeCounty,
      children: [
        CreationChoiceStatus(
          isSelected: selectedHomeCounty != null,
          pendingMessage: l10n.selectHomeCountyToContinue,
          selectedMessage: l10n.homeCountySelected,
        ),
        const SizedBox(height: 8),
        // The status above already asks to choose, so the field only
        // shows a dash until a Home County is selected.
        DropdownButtonFormField<HomeCounty>(
          initialValue: selectedHomeCounty,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          hint: const Text('-'),
          items: options.map((homeCounty) {
            return DropdownMenuItem<HomeCounty>(
              value: homeCounty,
              child: Text(_getHomeCountyName(homeCounty, languageCode)),
            );
          }).toList(),
          onChanged: onSelectHomeCounty,
        ),
      ],
    );
  }
}

// Slot of one random bonus roll: its title, the rolled bonus and a
// secondary note ('not rolled yet' or the fallback Focus).
class _RollSlot extends StatelessWidget {
  final String title;
  final String? bonus;
  final String? note;

  const _RollSlot({required this.title, this.bonus, this.note});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (bonus != null)
            Text(bonus!, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (note != null)
            Text(
              note!,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: bonus != null ? 13 : null,
              ),
            ),
        ],
      ),
    );
  }
}
