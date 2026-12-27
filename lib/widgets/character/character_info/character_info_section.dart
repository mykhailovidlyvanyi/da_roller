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
import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/widgets/character/character_info/character_avatar.dart';
import 'package:da_roller/widgets/character/character_info/character_info_block.dart';
import 'package:da_roller/widgets/character/character_info/character_name_title.dart';

// The top of the hero's sheet: the name with the class, experience and level
// in one line, the origin of the character under it, and the portrait.
class CharacterInfoSection extends StatefulWidget {
  final CharacterInfo info;
  final ValueChanged<CharacterInfo> onChanged;

  // Shown read-only; a dash while the character has no level.
  final int? level;

  // Opens the level up screen. Null disables the button: in a fight, and at the
  // highest level.
  final VoidCallback? onLevelUp;
  final bool isInFight;

  const CharacterInfoSection({
    super.key,
    required this.info,
    required this.onChanged,
    this.level,
    this.onLevelUp,
    this.isInFight = false,
  });

  @override
  State<CharacterInfoSection> createState() => _CharacterInfoSectionState();
}

class _CharacterInfoSectionState extends State<CharacterInfoSection> {
  late final _experienceController = TextEditingController(
    text: widget.info.experience,
  );

  @override
  void didUpdateWidget(covariant CharacterInfoSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_experienceController.text != widget.info.experience) {
      _experienceController.text = widget.info.experience;
    }
  }

  @override
  void dispose() {
    _experienceController.dispose();

    super.dispose();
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

  // What the character comes from, as labels and values. All of it is set at
  // character creation, and only some Backgrounds have a caste.
  List<({String label, String value})> _origin(BuildContext context) {
    final info = widget.info;
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final homeCounty = info.homeCounty;

    return [
      if (info.race.isNotEmpty)
        (label: l10n.race, value: _raceName(info.race, languageCode)),
      if (info.backgroundId.isNotEmpty)
        (
          label: l10n.background,
          value: getBackgroundName(
            info.backgroundId,
            languageCode,
            gender: info.gender,
          ),
        ),
      // A caste name alone reads like a class.
      if (info.backgroundCaste.isNotEmpty)
        (
          label: l10n.caste,
          value:
              '${l10n.caste}: '
              '${getCasteName(info.backgroundCaste, languageCode)}',
        ),
      if (homeCounty != null)
        (
          label: l10n.homeCounty,
          value: getHomeCountyName(homeCounty, languageCode),
        ),
      if (info.gender.isNotEmpty)
        (
          label: l10n.genderLabel,
          value: getCharacterGenderName(info.gender, languageCode),
        ),
    ];
  }

  Widget _originLine(BuildContext context) {
    final origin = _origin(context);

    return Wrap(
      key: const ValueKey('character-origin'),
      children: [
        // The dot stays with the value before it when the line wraps.
        for (final (index, (:label, :value)) in origin.indexed)
          Tooltip(
            message: label,
            child: Text(
              index < origin.length - 1 ? '$value • ' : value,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _titleLine(BuildContext context) {
    final info = widget.info;
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CharacterNameTitle(
          name: info.name,
          onChanged: (name) => widget.onChanged(info.copyWith(name: name)),
        ),
        CharacterInfoBlock(
          key: const ValueKey('character-class'),
          label: l10n.characterClass,
          value: info.characterClassId.isEmpty
              ? '-'
              : getCharacterClassName(info.characterClassId, languageCode),
        ),
        if (info.isGreyWarden)
          CharacterInfoBlock(
            key: const ValueKey('character-grey-warden-mark'),
            value: l10n.greyWarden,
          ),
        if (info.isTranquil)
          CharacterInfoBlock(
            key: const ValueKey('character-tranquil-mark'),
            value: l10n.tranquil,
          ),
        CharacterInfoBlock.field(
          key: const ValueKey('character-experience'),
          label: l10n.experience,
          controller: _experienceController,
          onChanged: (value) =>
              widget.onChanged(info.copyWith(experience: value)),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The level changes only on the level up screen.
            CharacterInfoBlock(
              key: const ValueKey('character-level'),
              label: l10n.level,
              value: widget.level?.toString() ?? '-',
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const ValueKey('level-up-button'),
              onPressed: widget.onLevelUp,
              tooltip: widget.isInFight
                  ? l10n.levelUpInFightTooltip
                  : widget.onLevelUp == null
                  ? l10n.levelUpMaxLevelTooltip
                  : l10n.levelUp,
              icon: const Icon(Icons.keyboard_double_arrow_up),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titleLine(context),
              const SizedBox(height: 8),
              _originLine(context),
            ],
          ),
        ),
        const SizedBox(width: 12),
        CharacterAvatar(
          avatarBytes: info.avatarBytes,
          onChanged: (bytes) => widget.onChanged(
            bytes == null
                ? info.copyWith(clearAvatar: true)
                : info.copyWith(avatarBytes: bytes),
          ),
        ),
      ],
    );
  }
}
