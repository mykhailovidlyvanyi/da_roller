//lib/widgets/character/character_info/character_info_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';
import 'package:da_roller/data/l10n/character_gender/character_gender_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/data/l10n/character_race/character_race_translations.dart';
import 'package:da_roller/data/l10n/caste/caste_name_translations.dart';
import 'package:da_roller/data/l10n/home_county_translations/home_county_translations.dart';
import 'package:da_roller/data/races.dart';
import 'package:da_roller/models/character/character_info.dart';

import 'package:da_roller/widgets/character/character_info/character_avatar.dart';
import 'package:da_roller/widgets/character/character_info/character_toggle_field.dart';
import 'package:da_roller/widgets/character/character_info/character_field.dart';
import 'package:da_roller/widgets/character/character_info/expandable_character_field.dart';

class CharacterInfoSection extends StatefulWidget {
  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onChanged;

  // Shown read-only; empty while the character has no level.
  final int? level;

  // Opens the level up screen. Null disables the button, for example at
  // the highest level.
  final VoidCallback? onLevelUp;

  const CharacterInfoSection({
    super.key,
    required this.info,
    required this.onChanged,
    this.level,
    this.onLevelUp,
  });

  @override
  State<CharacterInfoSection> createState() => _CharacterInfoSectionState();
}

class _CharacterInfoSectionState extends State<CharacterInfoSection> {
  final _nameController = TextEditingController();
  final _backgroundController = TextEditingController();
  final _classController = TextEditingController();
  final _ageController = TextEditingController();
  final _genderController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _appearanceController = TextEditingController();
  final _experienceController = TextEditingController();
  final _levelController = TextEditingController();
  final _raceController = TextEditingController();
  final _homeCountyController = TextEditingController();
  final _casteController = TextEditingController();
  final _goalsController = TextEditingController();
  final _relationshipsController = TextEditingController();

  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final languageCode = Localizations.localeOf(context).languageCode;

    if (_languageCode != languageCode) {
      _languageCode = languageCode;
      _syncControllers(widget.info, languageCode);
    }
  }

  @override
  void didUpdateWidget(covariant CharacterInfoSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.info != widget.info || oldWidget.level != widget.level) {
      _syncControllers(widget.info, _languageCode ?? 'en');
    }
  }

  void _syncControllers(CharacterInfo info, String languageCode) {
    _setControllerText(_nameController, info.name);

    final backgroundName = info.backgroundId.isEmpty
        ? ''
        : getBackgroundName(
            info.backgroundId,
            languageCode,
            gender: info.gender,
          );
    _setControllerText(_backgroundController, backgroundName);

    final className = info.characterClassId.isEmpty
        ? ''
        : getCharacterClassName(info.characterClassId, languageCode);
    _setControllerText(_classController, className);

    _setControllerText(_ageController, info.age);
    // Gender is an id after character creation; free text typed on the
    // sheet is shown as it is.
    _setControllerText(
      _genderController,
      getCharacterGenderName(info.gender, languageCode),
    );
    _setControllerText(_weightController, info.weight);
    _setControllerText(_heightController, info.height);
    _setControllerText(_appearanceController, info.appearance);
    _setControllerText(_experienceController, info.experience);
    _setControllerText(_levelController, widget.level?.toString() ?? '');
    _setControllerText(_raceController, _raceName(info.race, languageCode));

    final homeCounty = info.homeCounty;
    _setControllerText(
      _homeCountyController,
      homeCounty == null ? '' : getHomeCountyName(homeCounty, languageCode),
    );

    _setControllerText(
      _casteController,
      info.backgroundCaste.isEmpty
          ? ''
          : getCasteName(info.backgroundCaste, languageCode),
    );
    _setControllerText(_goalsController, info.goals);
    _setControllerText(_relationshipsController, info.relationships);
  }

  // The race is an id after character creation.
  String _raceName(String race, String languageCode) {
    for (final candidate in races) {
      if (candidate.id == race) {
        return getCharacterRaceName(candidate.nameId, languageCode);
      }
    }

    return race;
  }

  void _setControllerText(TextEditingController controller, String value) {
    if (controller.text == value) return;

    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _updateInfo(CharacterInfo updatedInfo) {
    widget.onChanged(updatedInfo);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _backgroundController.dispose();
    _classController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _appearanceController.dispose();
    _experienceController.dispose();
    _levelController.dispose();
    _raceController.dispose();
    _homeCountyController.dispose();
    _casteController.dispose();
    _goalsController.dispose();
    _relationshipsController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  CharacterField(
                    label: l10n.name.toUpperCase(),
                    controller: _nameController,
                    hint: l10n.nameHint,
                    horizontal: true,
                    onChanged: (value) =>
                        _updateInfo(info.copyWith(name: value)),
                  ),
                  const SizedBox(height: 12),
                  CharacterField(
                    label: l10n.background.toUpperCase(),
                    controller: _backgroundController,
                    hint: l10n.backgroundHint,
                    horizontal: true,
                    readOnly: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CharacterAvatar(
              avatarBytes: info.avatarBytes,
              onChanged: (bytes) => _updateInfo(
                bytes == null
                    ? info.copyWith(clearAvatar: true)
                    : info.copyWith(avatarBytes: bytes),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: CharacterField(
                label: l10n.characterClass.toUpperCase(),
                controller: _classController,
                hint: l10n.characterClass,
                horizontal: true,
                readOnly: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: l10n.experience.toUpperCase(),
                controller: _experienceController,
                hint: l10n.experienceHint,
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) =>
                    _updateInfo(info.copyWith(experience: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: CharacterField(
                      label: l10n.level.toUpperCase(),
                      controller: _levelController,
                      hint: '-',
                      horizontal: true,
                      // The level changes only on the level up screen.
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const ValueKey('level-up-button'),
                    onPressed: widget.onLevelUp,
                    tooltip: widget.onLevelUp == null
                        ? l10n.levelUpMaxLevelTooltip
                        : l10n.levelUp,
                    icon: const Icon(Icons.keyboard_double_arrow_up),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Race, Home County and caste are set at character creation and
        // read-only here. Only some Backgrounds have a caste. Grey Warden
        // and Tranquil happen in play, so the player switches them. A narrow
        // field puts its label above the box, so the boxes line up at the
        // bottom.
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: CharacterField(
                key: const ValueKey('character-race'),
                label: l10n.race.toUpperCase(),
                controller: _raceController,
                hint: '-',
                horizontal: true,
                readOnly: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                key: const ValueKey('character-home-county'),
                label: l10n.homeCounty.toUpperCase(),
                controller: _homeCountyController,
                hint: '-',
                horizontal: true,
                readOnly: true,
              ),
            ),
            if (info.backgroundCaste.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                child: CharacterField(
                  key: const ValueKey('character-caste'),
                  label: l10n.caste.toUpperCase(),
                  controller: _casteController,
                  hint: '-',
                  horizontal: true,
                  readOnly: true,
                ),
              ),
            ],
            const SizedBox(width: 8),
            CharacterToggleField(
              key: const ValueKey('character-grey-warden'),
              label: l10n.greyWarden.toUpperCase(),
              value: info.isGreyWarden,
              onChanged: (value) =>
                  _updateInfo(info.copyWith(isGreyWarden: value)),
            ),
            const SizedBox(width: 8),
            CharacterToggleField(
              key: const ValueKey('character-tranquil'),
              label: l10n.tranquil.toUpperCase(),
              value: info.isTranquil,
              onChanged: (value) =>
                  _updateInfo(info.copyWith(isTranquil: value)),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: CharacterField(
                label: l10n.ageLabel.toUpperCase(),
                controller: _ageController,
                hint: l10n.ageLabel,
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(age: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: l10n.genderLabel.toUpperCase(),
                controller: _genderController,
                hint: l10n.genderLabel,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(gender: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: l10n.weightLabel.toUpperCase(),
                controller: _weightController,
                hint: l10n.weightLabel,
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(weight: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: l10n.heightLabel.toUpperCase(),
                controller: _heightController,
                hint: l10n.heightLabel,
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(height: value)),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        ExpandableCharacterField(
          label: l10n.appearanceLabel.toUpperCase(),
          controller: _appearanceController,
          hint: l10n.characterAppearanceHint,
          onChanged: (value) => _updateInfo(info.copyWith(appearance: value)),
        ),

        const SizedBox(height: 16),

        ExpandableCharacterField(
          key: const ValueKey('character-goals'),
          label: l10n.goalsLabel.toUpperCase(),
          controller: _goalsController,
          hint: l10n.goalsHint,
          onChanged: (value) => _updateInfo(info.copyWith(goals: value)),
        ),

        const SizedBox(height: 16),

        ExpandableCharacterField(
          key: const ValueKey('character-relationships'),
          label: l10n.relationshipsLabel.toUpperCase(),
          controller: _relationshipsController,
          hint: l10n.relationshipsHint,
          onChanged: (value) =>
              _updateInfo(info.copyWith(relationships: value)),
        ),
      ],
    );
  }
}
