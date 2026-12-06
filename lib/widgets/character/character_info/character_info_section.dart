//lib/widgets/character/character_info/character_info_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/character_background/background_name_translations.dart';
import 'package:da_roller/data/l10n/character_gender/character_gender_translations.dart';
import 'package:da_roller/data/l10n/character_class/character_class_name_translations.dart';
import 'package:da_roller/models/character/character_info.dart';

import 'package:da_roller/widgets/character/character_info/character_avatar.dart';
import 'package:da_roller/widgets/character/character_info/character_field.dart';
import 'package:da_roller/widgets/character/character_info/expandable_character_field.dart';

class CharacterInfoSection extends StatefulWidget {
  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onChanged;

  const CharacterInfoSection({
    super.key,
    required this.info,
    required this.onChanged,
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

    if (oldWidget.info != widget.info) {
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
    _setControllerText(_levelController, info.level);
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

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  CharacterField(
                    label: 'NAME',
                    controller: _nameController,
                    hint: 'Enter character name',
                    horizontal: true,
                    onChanged: (value) =>
                        _updateInfo(info.copyWith(name: value)),
                  ),
                  const SizedBox(height: 12),
                  CharacterField(
                    label: 'BACKGROUND',
                    controller: _backgroundController,
                    hint: 'Character background',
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
                label: 'CLASS',
                controller: _classController,
                hint: 'Class',
                horizontal: true,
                readOnly: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: 'EXPERIENCE',
                controller: _experienceController,
                hint: 'XP',
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) =>
                    _updateInfo(info.copyWith(experience: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: 'LEVEL',
                controller: _levelController,
                hint: '1',
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(level: value)),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: CharacterField(
                label: 'AGE',
                controller: _ageController,
                hint: 'Age',
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(age: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: 'GENDER',
                controller: _genderController,
                hint: 'Gender',
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(gender: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: 'WEIGHT',
                controller: _weightController,
                hint: 'Weight',
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(weight: value)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CharacterField(
                label: 'HEIGHT',
                controller: _heightController,
                hint: 'Height',
                keyboardType: TextInputType.number,
                horizontal: true,
                onChanged: (value) => _updateInfo(info.copyWith(height: value)),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        ExpandableCharacterField(
          label: 'APPEARANCE',
          controller: _appearanceController,
          hint: 'Describe character appearance',
          onChanged: (value) => _updateInfo(info.copyWith(appearance: value)),
        ),
      ],
    );
  }
}
